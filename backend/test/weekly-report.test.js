const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const os = require('os');
const path = require('path');

const configPath = path.join(__dirname, '..', 'src', 'config.js');
const indexPath = path.join(__dirname, '..', 'src', 'index.js');

async function createTestServer(t) {
  const dataDir = createTempDir('health-app-weekly-report-');
  const previousEnv = {
    DATA_DIR: process.env.DATA_DIR,
    AUTH_TOKEN_SECRET: process.env.AUTH_TOKEN_SECRET,
    AI_PROVIDER: process.env.AI_PROVIDER
  };

  process.env.DATA_DIR = dataDir;
  process.env.AUTH_TOKEN_SECRET = 'test-weekly-report-secret';
  process.env.AI_PROVIDER = 'mock';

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

test('POST /api/ai/weekly-report returns a reply for an authenticated request', async (t) => {
  const server = await createTestServer(t);
  const suffix = `${Date.now()}-${Math.floor(Math.random() * 10000)}`;
  const email = `weekly-report-${suffix}@example.com`;

  await postJson(server.baseUrl, '/api/auth/register', {
    name: 'Weekly Report',
    email,
    password: '12345678'
  });
  const login = await postJson(server.baseUrl, '/api/auth/login', {
    email,
    password: '12345678'
  });

  const response = await postJson(server.baseUrl, '/api/ai/weekly-report', {
    week: {
      startDate: '2026-05-05',
      endDate: '2026-05-11',
      summary: 'Weight held steady and meals were mostly on plan.'
    }
  }, login.body.token);

  assert.equal(response.status, 200);
  assert.equal(typeof response.body.reply, 'string');
  assert.match(response.body.reply, /mock ai reply/i);
  assert.match(response.body.reply, /weight held steady/i);
});

test('POST /api/ai/weekly-report also returns a reply when unauthenticated', async (t) => {
  const server = await createTestServer(t);

  const response = await postJson(server.baseUrl, '/api/ai/weekly-report', {
    week: {
      startDate: '2026-05-05',
      endDate: '2026-05-11',
      summary: 'Unauthenticated weekly summary still needs a generated report.'
    }
  });

  assert.equal(response.status, 200);
  assert.equal(typeof response.body.reply, 'string');
  assert.match(response.body.reply, /mock ai reply/i);
  assert.match(response.body.reply, /unauthenticated weekly summary/i);
});
