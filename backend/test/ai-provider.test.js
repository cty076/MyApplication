const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('path');

const configPath = path.join(__dirname, '..', 'src', 'config.js');
const aiProviderPath = path.join(__dirname, '..', 'src', 'services', 'ai-provider.js');
const deepseekProviderPath = path.join(__dirname, '..', 'src', 'services', 'providers', 'deepseek.js');

function loadAiProviderWithEnv(env) {
  const previousEnv = {
    AI_PROVIDER: process.env.AI_PROVIDER,
    DEEPSEEK_API_KEY: process.env.DEEPSEEK_API_KEY
  };

  if (env.AI_PROVIDER === undefined) {
    delete process.env.AI_PROVIDER;
  } else {
    process.env.AI_PROVIDER = env.AI_PROVIDER;
  }

  if (env.DEEPSEEK_API_KEY === undefined) {
    delete process.env.DEEPSEEK_API_KEY;
  } else {
    process.env.DEEPSEEK_API_KEY = env.DEEPSEEK_API_KEY;
  }

  delete require.cache[configPath];
  delete require.cache[aiProviderPath];

  try {
    return require(aiProviderPath);
  } finally {
    if (previousEnv.AI_PROVIDER === undefined) {
      delete process.env.AI_PROVIDER;
    } else {
      process.env.AI_PROVIDER = previousEnv.AI_PROVIDER;
    }

    if (previousEnv.DEEPSEEK_API_KEY === undefined) {
      delete process.env.DEEPSEEK_API_KEY;
    } else {
      process.env.DEEPSEEK_API_KEY = previousEnv.DEEPSEEK_API_KEY;
    }

    delete require.cache[configPath];
    delete require.cache[aiProviderPath];
  }
}

test('chatWithAi uses the configured mock provider through the generic entry point', async () => {
  const { chatWithAi } = loadAiProviderWithEnv({
    AI_PROVIDER: 'mock'
  });

  const reply = await chatWithAi([
    { role: 'user', content: 'Please summarize my week.' }
  ]);

  assert.equal(typeof reply, 'string');
  assert.match(reply, /mock/i);
});

test('chatWithAi rejects unsupported providers with a clear error', async () => {
  const { chatWithAi } = loadAiProviderWithEnv({
    AI_PROVIDER: 'unknown-provider'
  });

  await assert.rejects(
    () => chatWithAi([{ role: 'user', content: 'hello' }]),
    /AI provider/i
  );
});

test('deepseek provider does not retry non-retriable 401 failures', async () => {
  const previousFetch = global.fetch;
  const previousEnv = {
    DEEPSEEK_API_KEY: process.env.DEEPSEEK_API_KEY
  };
  let attempts = 0;

  process.env.DEEPSEEK_API_KEY = 'test-deepseek-key';
  delete require.cache[configPath];
  delete require.cache[deepseekProviderPath];

  global.fetch = async () => {
    attempts += 1;
    return {
      ok: false,
      status: 401,
      async json() {
        return {
          error: {
            message: 'invalid api key'
          }
        };
      }
    };
  };

  try {
    const deepseekProvider = require(deepseekProviderPath);

    await assert.rejects(
      () => deepseekProvider.chat([{ role: 'user', content: 'hello' }]),
      /invalid api key/i
    );
    assert.equal(attempts, 1);
  } finally {
    global.fetch = previousFetch;
    if (previousEnv.DEEPSEEK_API_KEY === undefined) {
      delete process.env.DEEPSEEK_API_KEY;
    } else {
      process.env.DEEPSEEK_API_KEY = previousEnv.DEEPSEEK_API_KEY;
    }
    delete require.cache[configPath];
    delete require.cache[deepseekProviderPath];
  }
});

test('deepseek provider retries transient transport failures before succeeding', async () => {
  const previousFetch = global.fetch;
  const previousEnv = {
    DEEPSEEK_API_KEY: process.env.DEEPSEEK_API_KEY
  };
  let attempts = 0;

  process.env.DEEPSEEK_API_KEY = 'test-deepseek-key';
  delete require.cache[configPath];
  delete require.cache[deepseekProviderPath];

  global.fetch = async () => {
    attempts += 1;
    if (attempts < 3) {
      throw new TypeError('fetch failed');
    }
    return {
      ok: true,
      status: 200,
      async json() {
        return {
          choices: [
            {
              message: {
                content: 'Recovered after retry'
              }
            }
          ]
        };
      }
    };
  };

  try {
    const deepseekProvider = require(deepseekProviderPath);
    const reply = await deepseekProvider.chat([{ role: 'user', content: 'hello' }]);

    assert.equal(reply, 'Recovered after retry');
    assert.equal(attempts, 3);
  } finally {
    global.fetch = previousFetch;
    if (previousEnv.DEEPSEEK_API_KEY === undefined) {
      delete process.env.DEEPSEEK_API_KEY;
    } else {
      process.env.DEEPSEEK_API_KEY = previousEnv.DEEPSEEK_API_KEY;
    }
    delete require.cache[configPath];
    delete require.cache[deepseekProviderPath];
  }
});

test('deepseek provider retries retriable non-json upstream errors before succeeding', async () => {
  const previousFetch = global.fetch;
  const previousEnv = {
    DEEPSEEK_API_KEY: process.env.DEEPSEEK_API_KEY
  };
  let attempts = 0;

  process.env.DEEPSEEK_API_KEY = 'test-deepseek-key';
  delete require.cache[configPath];
  delete require.cache[deepseekProviderPath];

  global.fetch = async () => {
    attempts += 1;
    if (attempts < 3) {
      return {
        ok: false,
        status: 503,
        async json() {
          throw new SyntaxError('Unexpected token < in JSON');
        }
      };
    }
    return {
      ok: true,
      status: 200,
      async json() {
        return {
          choices: [
            {
              message: {
                content: 'Recovered after html upstream error'
              }
            }
          ]
        };
      }
    };
  };

  try {
    const deepseekProvider = require(deepseekProviderPath);
    const reply = await deepseekProvider.chat([{ role: 'user', content: 'hello' }]);

    assert.equal(reply, 'Recovered after html upstream error');
    assert.equal(attempts, 3);
  } finally {
    global.fetch = previousFetch;
    if (previousEnv.DEEPSEEK_API_KEY === undefined) {
      delete process.env.DEEPSEEK_API_KEY;
    } else {
      process.env.DEEPSEEK_API_KEY = previousEnv.DEEPSEEK_API_KEY;
    }
    delete require.cache[configPath];
    delete require.cache[deepseekProviderPath];
  }
});
