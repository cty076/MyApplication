const config = require('../../config');

function wait(ms) {
  return new Promise((resolve) => {
    setTimeout(resolve, ms);
  });
}

function parseDeepSeekError(data, status) {
  const code = data?.code;
  const message = data?.message || data?.error?.message || '';
  if (code === 2300007) {
    return 'DeepSeek 服务暂时不可用，请稍后重试';
  }
  if (message) {
    return message;
  }
  return `DeepSeek HTTP ${status}`;
}

async function readResponseData(response) {
  try {
    return await response.json();
  } catch (error) {
    if (response.ok) {
      throw error;
    }
    return null;
  }
}

function isRetriableResponse(data, status) {
  return data?.code === 2300007 || status >= 500;
}

function isRetriableError(error) {
  if (error?.retriable === true) {
    return true;
  }

  if (error instanceof TypeError) {
    return true;
  }

  const code = String(error?.code || '').toUpperCase();
  return [
    'ECONNRESET',
    'ECONNREFUSED',
    'EHOSTUNREACH',
    'ENETDOWN',
    'ENETRESET',
    'ENETUNREACH',
    'ETIMEDOUT',
    'UND_ERR_CONNECT_TIMEOUT',
    'UND_ERR_HEADERS_TIMEOUT',
    'UND_ERR_SOCKET'
  ].includes(code);
}

async function chat(messages) {
  if (!config.deepseek.apiKey) {
    throw new Error('服务端尚未配置 DeepSeek API Key');
  }

  let lastError = null;

  for (let attempt = 0; attempt < 3; attempt += 1) {
    try {
      const response = await fetch(config.deepseek.apiUrl, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${config.deepseek.apiKey}`
        },
        body: JSON.stringify({
          model: config.deepseek.model,
          messages,
          stream: false
        })
      });

      const data = await readResponseData(response);
      if (!response.ok) {
        const errorMessage = parseDeepSeekError(data, response.status);
        if (isRetriableResponse(data, response.status) && attempt < 2) {
          await wait(800 * (attempt + 1));
          continue;
        }
        throw new Error(errorMessage);
      }

      const reply = data?.choices?.[0]?.message?.content?.trim() || '';
      if (!reply) {
        throw new Error('DeepSeek returned an empty response');
      }
      return reply;
    } catch (error) {
      lastError = error;
      if (attempt < 2 && isRetriableError(error)) {
        await wait(800 * (attempt + 1));
        continue;
      }
      break;
    }
  }

  if (lastError instanceof Error) {
    throw lastError;
  }
  throw new Error('DeepSeek request failed');
}

module.exports = {
  chat
};
