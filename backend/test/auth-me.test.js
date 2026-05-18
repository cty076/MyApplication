const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { spawn } = require('child_process');

const backendRoot = path.join(__dirname, '..');

function createTempDir(prefix) {
  return fs.mkdtempSync(path.join(os.tmpdir(), prefix));
}

function waitForServer(child) {
  return new Promise((resolve, reject) => {
    let settled = false;
    const timer = setTimeout(() => {
      if (!settled) {
        settled = true;
        reject(new Error('server did not start in time'));
      }
    }, 5000);

    child.stdout.on('data', (chunk) => {
      if (settled) {
        return;
      }
      if (String(chunk).includes('Backend server listening')) {
        settled = true;
        clearTimeout(timer);
        resolve();
      }
    });

    child.stderr.on('data', (chunk) => {
      if (!settled && String(chunk).includes('EADDRINUSE')) {
        settled = true;
        clearTimeout(timer);
        reject(new Error(String(chunk)));
      }
    });

    child.on('exit', (code) => {
      if (!settled) {
        settled = true;
        clearTimeout(timer);
        reject(new Error(`server exited before ready: ${code}`));
      }
    });
  });
}

async function startServer(t) {
  const dataDir = createTempDir('health-app-auth-me-');
  const port = 19000 + Math.floor(Math.random() * 1000);
  const child = spawn(process.execPath, ['src/index.js'], {
    cwd: backendRoot,
    env: {
      ...process.env,
      PORT: String(port),
      DATA_DIR: dataDir,
      AUTH_TOKEN_SECRET: 'test-route-token-secret'
    },
    stdio: ['ignore', 'pipe', 'pipe']
  });

  t.after(() => {
    child.kill();
    fs.rmSync(dataDir, { recursive: true, force: true });
  });

  await waitForServer(child);
  return {
    baseUrl: `http://127.0.0.1:${port}`
  };
}

async function postJson(baseUrl, pathName, body) {
  const response = await fetch(`${baseUrl}${pathName}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json'
    },
    body: JSON.stringify(body)
  });
  const text = await response.text();
  return {
    status: response.status,
    body: text.length > 0 ? JSON.parse(text) : {}
  };
}

async function getJson(baseUrl, pathName, token = '') {
  const headers = {};
  if (token.length > 0) {
    headers.Authorization = `Bearer ${token}`;
  }
  const response = await fetch(`${baseUrl}${pathName}`, {
    method: 'GET',
    headers
  });
  const text = await response.text();
  return {
    status: response.status,
    body: text.length > 0 ? JSON.parse(text) : {}
  };
}

test('auth me returns the authenticated user from a bearer token', async (t) => {
  const server = await startServer(t);
  const suffix = `${Date.now()}-${Math.floor(Math.random() * 10000)}`;
  const email = `auth-me-${suffix}@example.com`;

  await postJson(server.baseUrl, '/api/auth/register', {
    name: 'Auth Me',
    email,
    password: '12345678'
  });
  const login = await postJson(server.baseUrl, '/api/auth/login', {
    email,
    password: '12345678'
  });

  const response = await getJson(server.baseUrl, '/api/auth/me', login.body.token);

  assert.equal(response.status, 200);
  assert.equal(response.body.user.email, email);
  assert.equal(response.body.user.name, 'Auth Me');
  assert.equal('passwordHash' in response.body.user, false);
  assert.equal('passwordSalt' in response.body.user, false);
});
