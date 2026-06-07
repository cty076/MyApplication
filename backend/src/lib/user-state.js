const path = require('path');
const config = require('../config');
const { defaultDatabasePath, migrateLegacyStates, withDatabase } = require('./database');

function normalizeUserState(state) {
  if (!state || typeof state !== 'object' || Array.isArray(state)) {
    return null;
  }

  const version = typeof state.version === 'number' ? state.version : 1;
  const profile = state.profile && typeof state.profile === 'object' && !Array.isArray(state.profile)
    ? state.profile
    : {};
  const health = state.health && typeof state.health === 'object' && !Array.isArray(state.health)
    ? state.health
    : {};

  return {
    version,
    profile,
    health
  };
}

function resolveStorePaths(filePath = defaultDatabasePath()) {
  if (path.extname(filePath).toLowerCase() === '.json') {
    return {
      dbPath: path.join(path.dirname(filePath), 'app.db'),
      legacyStatePath: filePath
    };
  }
  return {
    dbPath: filePath,
    legacyStatePath: path.join(path.dirname(filePath), 'user-states.json')
  };
}

function createUserStateStore(filePath = defaultDatabasePath()) {
  const { dbPath, legacyStatePath } = resolveStorePaths(filePath);
  return {
    load(userId) {
      return withDatabase((db) => {
        migrateLegacyStates(db, legacyStatePath);
        const row = db.prepare('SELECT state_json FROM user_states WHERE user_id = ?').get(String(userId || ''));
        if (!row) {
          return null;
        }
        try {
          return normalizeUserState(JSON.parse(row.state_json));
        } catch (error) {
          return null;
        }
      }, dbPath);
    },
    save(userId, state) {
      const normalizedUserId = String(userId || '').trim();
      if (normalizedUserId.length === 0) {
        throw new Error('缺少用户标识，无法保存状态');
      }

      const normalizedState = normalizeUserState(state);
      if (normalizedState === null) {
        throw new Error('用户状态格式不正确');
      }

      withDatabase((db) => {
        migrateLegacyStates(db, legacyStatePath);
        db.prepare(`
          INSERT INTO user_states (user_id, state_json, updated_at)
          VALUES (?, ?, ?)
          ON CONFLICT(user_id) DO UPDATE SET
            state_json = excluded.state_json,
            updated_at = excluded.updated_at
        `).run(normalizedUserId, JSON.stringify(normalizedState), new Date().toISOString());
      }, dbPath);
      return normalizedState;
    },
    clear(userId) {
      const normalizedUserId = String(userId || '').trim();
      if (normalizedUserId.length === 0) {
        return;
      }

      withDatabase((db) => {
        db.prepare('DELETE FROM user_states WHERE user_id = ?').run(normalizedUserId);
      }, dbPath);
    }
  };
}

const userStateStore = createUserStateStore();

module.exports = {
  createUserStateStore,
  userStateStore
};
