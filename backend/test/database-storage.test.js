const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const os = require('os');
const path = require('path');
const Database = require('better-sqlite3');

function createTempDir() {
  return fs.mkdtempSync(path.join(os.tmpdir(), 'health-app-db-'));
}

function reloadUsersWithDataDir(dataDir) {
  const configPath = require.resolve('../src/config');
  const usersPath = require.resolve('../src/lib/users');
  delete require.cache[usersPath];
  delete require.cache[configPath];

  const config = require('../src/config');
  config.dataDir = dataDir;
  delete require.cache[usersPath];
  return require('../src/lib/users');
}

function reloadStateStore() {
  const userStatePath = require.resolve('../src/lib/user-state');
  delete require.cache[userStatePath];
  return require('../src/lib/user-state');
}

test('users are migrated from users.json into sqlite storage', () => {
  const dataDir = createTempDir();
  const legacyUser = {
    id: 'legacy-user-id',
    name: 'Legacy User',
    email: 'legacy@example.com',
    provider: 'local',
    passwordSalt: 'salt',
    passwordHash: 'hash',
    createdAt: '2026-01-01T00:00:00.000Z'
  };
  fs.writeFileSync(path.join(dataDir, 'users.json'), JSON.stringify([legacyUser]), 'utf8');

  const users = reloadUsersWithDataDir(dataDir);
  const found = users.findUserById('legacy-user-id');

  const dbPath = path.join(dataDir, 'app.db');
  assert.equal(found.email, 'legacy@example.com');
  assert.equal(fs.existsSync(dbPath), true);

  const db = new Database(dbPath, { readonly: true });
  try {
    const row = db.prepare('SELECT email, data FROM users WHERE id = ?').get('legacy-user-id');
    assert.equal(row.email, 'legacy@example.com');
    assert.equal(JSON.parse(row.data).name, 'Legacy User');
  } finally {
    db.close();
  }
});

test('user states are stored in sqlite storage', () => {
  const dataDir = createTempDir();
  const dbPath = path.join(dataDir, 'app.db');
  const { createUserStateStore } = reloadStateStore();
  const store = createUserStateStore(dbPath);

  store.save('user-a', {
    version: 1,
    profile: {
      profileName: 'Alice'
    },
    health: {
      calories: 520
    }
  });

  const db = new Database(dbPath, { readonly: true });
  try {
    const row = db.prepare('SELECT state_json FROM user_states WHERE user_id = ?').get('user-a');
    assert.equal(JSON.parse(row.state_json).profile.profileName, 'Alice');
  } finally {
    db.close();
  }
});
