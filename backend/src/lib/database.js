const fs = require('fs');
const path = require('path');
const Database = require('better-sqlite3');
const config = require('../config');

function defaultDatabasePath() {
  return path.join(config.dataDir, 'app.db');
}

function ensureParentDir(filePath) {
  fs.mkdirSync(path.dirname(filePath), { recursive: true });
}

function openDatabase(filePath = defaultDatabasePath()) {
  ensureParentDir(filePath);
  const db = new Database(filePath);
  db.pragma('journal_mode = WAL');
  db.exec(`
    CREATE TABLE IF NOT EXISTS users (
      id TEXT PRIMARY KEY,
      email TEXT NOT NULL UNIQUE,
      provider TEXT NOT NULL,
      data TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    );
    CREATE INDEX IF NOT EXISTS idx_users_email_provider ON users(email, provider);

    CREATE TABLE IF NOT EXISTS user_states (
      user_id TEXT PRIMARY KEY,
      state_json TEXT NOT NULL,
      updated_at TEXT NOT NULL
    );
  `);
  return db;
}

function withDatabase(callback, filePath = defaultDatabasePath()) {
  const db = openDatabase(filePath);
  try {
    return callback(db);
  } finally {
    db.close();
  }
}

function readJson(filePath, fallback) {
  if (!fs.existsSync(filePath)) {
    return fallback;
  }
  try {
    return JSON.parse(fs.readFileSync(filePath, 'utf8'));
  } catch (error) {
    return fallback;
  }
}

function upsertUserStatement(db) {
  return db.prepare(`
    INSERT INTO users (id, email, provider, data, created_at, updated_at)
    VALUES (@id, @email, @provider, @data, @createdAt, @updatedAt)
    ON CONFLICT(id) DO UPDATE SET
      email = excluded.email,
      provider = excluded.provider,
      data = excluded.data,
      updated_at = excluded.updated_at
  `);
}

function userRowFromRecord(user) {
  const now = new Date().toISOString();
  return {
    id: String(user.id || ''),
    email: String(user.email || '').toLowerCase(),
    provider: String(user.provider || 'local'),
    data: JSON.stringify(user),
    createdAt: String(user.createdAt || now),
    updatedAt: now
  };
}

function migrateLegacyUsers(db, dataDir = config.dataDir) {
  const count = db.prepare('SELECT COUNT(*) AS count FROM users').get().count;
  if (count > 0) {
    return;
  }
  const legacyUsers = readJson(path.join(dataDir, 'users.json'), []);
  if (!Array.isArray(legacyUsers) || legacyUsers.length === 0) {
    return;
  }
  const insert = upsertUserStatement(db);
  const migrate = db.transaction((users) => {
    users.forEach((user) => {
      if (user && user.id && user.email) {
        insert.run(userRowFromRecord(user));
      }
    });
  });
  migrate(legacyUsers);
}

function migrateLegacyStates(db, legacyStatePath) {
  const count = db.prepare('SELECT COUNT(*) AS count FROM user_states').get().count;
  if (count > 0) {
    return;
  }
  const legacyStateMap = readJson(legacyStatePath, {});
  if (!legacyStateMap || typeof legacyStateMap !== 'object' || Array.isArray(legacyStateMap)) {
    return;
  }
  const insert = db.prepare(`
    INSERT INTO user_states (user_id, state_json, updated_at)
    VALUES (?, ?, ?)
    ON CONFLICT(user_id) DO UPDATE SET
      state_json = excluded.state_json,
      updated_at = excluded.updated_at
  `);
  const migrate = db.transaction((stateMap) => {
    Object.entries(stateMap).forEach(([userId, state]) => {
      if (String(userId).trim().length > 0) {
        insert.run(String(userId), JSON.stringify(state), new Date().toISOString());
      }
    });
  });
  migrate(legacyStateMap);
}

module.exports = {
  defaultDatabasePath,
  openDatabase,
  withDatabase,
  migrateLegacyUsers,
  migrateLegacyStates,
  upsertUserStatement,
  userRowFromRecord
};
