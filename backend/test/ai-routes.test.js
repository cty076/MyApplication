const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const os = require('os');
const path = require('path');

const configPath = path.join(__dirname, '..', 'src', 'config.js');
const indexPath = path.join(__dirname, '..', 'src', 'index.js');
const aiProviderPath = path.join(__dirname, '..', 'src', 'services', 'ai-provider.js');

async function createTestServer(t, options = {}) {
  const dataDir = createTempDir('health-app-ai-routes-');
  const previousEnv = {
    DATA_DIR: process.env.DATA_DIR,
    AUTH_TOKEN_SECRET: process.env.AUTH_TOKEN_SECRET,
    AI_PROVIDER: process.env.AI_PROVIDER
  };
  const previousAiProviderCache = require.cache[aiProviderPath];

  process.env.DATA_DIR = dataDir;
  process.env.AUTH_TOKEN_SECRET = 'test-ai-routes-secret';
  process.env.AI_PROVIDER = 'mock';

  if (options.chatWithAi) {
    require.cache[aiProviderPath] = {
      id: aiProviderPath,
      filename: aiProviderPath,
      loaded: true,
      exports: {
        chatWithAi: options.chatWithAi
      }
    };
  }

  delete require.cache[configPath];
  delete require.cache[indexPath];

  const { createApp } = require(indexPath);
  const app = createApp();
  const server = await new Promise((resolve, reject) => {
    const listeningServer = app.listen(0, '127.0.0.1', () => {
      resolve(listeningServer);
    });
    listeningServer.on('error', reject);
  });
  const address = server.address();

  t.after(() => {
    server.close();
    fs.rmSync(dataDir, { recursive: true, force: true });

    for (const [key, value] of Object.entries(previousEnv)) {
      if (value === undefined) {
        delete process.env[key];
      } else {
        process.env[key] = value;
      }
    }

    if (previousAiProviderCache === undefined) {
      delete require.cache[aiProviderPath];
    } else {
      require.cache[aiProviderPath] = previousAiProviderCache;
    }

    delete require.cache[configPath];
    delete require.cache[indexPath];
  });

  return {
    baseUrl: `http://127.0.0.1:${address.port}`
  };
}

function createTempDir(prefix) {
  return fs.mkdtempSync(path.join(os.tmpdir(), prefix));
}

async function postJson(baseUrl, pathName, body, token = '') {
  const headers = {
    'Content-Type': 'application/json'
  };
  if (token.length > 0) {
    headers.Authorization = `Bearer ${token}`;
  }
  const response = await fetch(`${baseUrl}${pathName}`, {
    method: 'POST',
    headers,
    body: JSON.stringify(body)
  });
  const text = await response.text();
  const contentType = String(response.headers.get('content-type') || '');
  return {
    status: response.status,
    body: text.length > 0 && contentType.includes('application/json') ? JSON.parse(text) : {},
    text
  };
}

async function createAuthenticatedUser(baseUrl) {
  const suffix = `${Date.now()}-${Math.floor(Math.random() * 10000)}`;
  const email = `ai-routes-${suffix}@example.com`;

  await postJson(baseUrl, '/api/auth/register', {
    name: 'AI Routes',
    email,
    password: '12345678'
  });
  const login = await postJson(baseUrl, '/api/auth/login', {
    email,
    password: '12345678'
  });

  return login.body.token;
}

test('POST /api/ai/chat surfaces exhausted upstream 5xx failures as 502', async (t) => {
  const server = await createTestServer(t, {
    chatWithAi: async () => {
      throw new Error('DeepSeek HTTP 503');
    }
  });

  const response = await postJson(server.baseUrl, '/api/ai/chat', {
    messages: [{ role: 'user', content: 'hello' }]
  });

  assert.equal(response.status, 502);
  assert.match(String(response.body.message || ''), /deepseek http 503/i);
});

test('POST /api/ai/weekly-report surfaces malformed provider responses as 502', async (t) => {
  const server = await createTestServer(t, {
    chatWithAi: async () => {
      throw new SyntaxError('Unexpected token < in JSON');
    }
  });
  const token = await createAuthenticatedUser(server.baseUrl);

  const response = await postJson(server.baseUrl, '/api/ai/weekly-report', {
    week: {
      startDate: '2026-05-05',
      endDate: '2026-05-11'
    }
  }, token);

  assert.equal(response.status, 502);
  assert.match(String(response.body.message || ''), /unexpected token/i);
});

test('POST /api/ai/chat surfaces upstream timeouts as 503', async (t) => {
  const timeoutError = new Error('socket timed out');
  timeoutError.code = 'ETIMEDOUT';

  const server = await createTestServer(t, {
    chatWithAi: async () => {
      throw timeoutError;
    }
  });

  const response = await postJson(server.baseUrl, '/api/ai/chat', {
    messages: [{ role: 'user', content: 'hello' }]
  });

  assert.equal(response.status, 503);
  assert.match(String(response.body.message || ''), /timed out/i);
});
