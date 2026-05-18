const express = require('express');
const cors = require('cors');
const config = require('./config');
const {
  ensureDemoUser,
  registerLocalUser,
  loginLocalUser,
  updateLocalUserProfileById,
  completeLocalUserOnboardingById,
  updateLocalUserPasswordById,
  issueToken,
  resolveUserFromToken
} = require('./lib/users');
const { userStateStore } = require('./lib/user-state');
const { chatWithAi } = require('./services/ai-provider');
const { buildWeeklyReportMessages } = require('./services/weekly-report');
const { analyzeFoodImage } = require('./services/doubao');
const { searchFoods } = require('./services/boohee');

function requireAuth(req, res, next) {
  try {
    const authorization = String(req.headers.authorization || '');
    if (!authorization.startsWith('Bearer ')) {
      throw new Error('\u8bf7\u5148\u767b\u5f55\u540e\u518d\u540c\u6b65\u6570\u636e');
    }
    const token = authorization.slice(7).trim();
    req.authUser = resolveUserFromToken(token);
    next();
  } catch (error) {
    res.status(401).json({
      message: error instanceof Error ? error.message : '\u767b\u5f55\u72b6\u6001\u5df2\u5931\u6548\uff0c\u8bf7\u91cd\u65b0\u767b\u5f55'
    });
  }
}

function resolveOptionalAuthUser(req) {
  try {
    const authorization = String(req.headers.authorization || '');
    if (!authorization.startsWith('Bearer ')) {
      return null;
    }
    const token = authorization.slice(7).trim();
    if (token.length === 0) {
      return null;
    }
    return resolveUserFromToken(token);
  } catch (error) {
    return null;
  }
}

function classifyAiRouteError(error) {
  if (!(error instanceof Error)) {
    return 500;
  }

  if (error instanceof SyntaxError) {
    return 502;
  }

  const code = String(error.code || '').toUpperCase();
  if ([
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
  ].includes(code)) {
    return 503;
  }

  const message = String(error.message || '');
  if (/\bHTTP\s+5\d{2}\b/i.test(message)) {
    return 502;
  }

  if (/deepseek|provider|upstream|unexpected token|empty response|invalid response/i.test(message)) {
    return 502;
  }

  return 500;
}

function createApp() {
  ensureDemoUser();
  const app = express();

  app.use(cors({
    origin: config.clientOrigin === '*' ? true : config.clientOrigin.split(','),
    credentials: true
  }));
  app.use(express.json({ limit: '10mb' }));

  app.get('/api/health', (req, res) => {
    res.json({
      ok: true
    });
  });

  app.post('/api/auth/register', (req, res, next) => {
    try {
      const { name, email, password } = req.body || {};
      const user = registerLocalUser(String(name || ''), String(email || ''), String(password || ''));
      res.json({
        message: '\u6ce8\u518c\u6210\u529f',
        user
      });
    } catch (error) {
      next(error);
    }
  });

  app.post('/api/auth/login', (req, res, next) => {
    try {
      const { email, password } = req.body || {};
      const user = loginLocalUser(String(email || ''), String(password || ''));
      res.json({
        token: issueToken(user),
        user
      });
    } catch (error) {
      next(error);
    }
  });

  app.get('/api/auth/me', requireAuth, (req, res) => {
    res.json({
      user: req.authUser
    });
  });

  app.post('/api/auth/profile', requireAuth, (req, res, next) => {
    try {
      const { name, goalText, signature } = req.body || {};
      const user = updateLocalUserProfileById(req.authUser.id, {
        name: String(name || ''),
        goalText: String(goalText || ''),
        signature: String(signature || '')
      });
      res.json({
        message: '\u4e2a\u4eba\u4fe1\u606f\u5df2\u66f4\u65b0',
        user
      });
    } catch (error) {
      next(error);
    }
  });

  app.post('/api/auth/onboarding', requireAuth, (req, res, next) => {
    try {
      const { name, gender, age, heightCm, currentWeightKg, targetWeightKg, weeklyTargetKg } = req.body || {};
      const user = completeLocalUserOnboardingById(req.authUser.id, {
        name: String(name || ''),
        gender: String(gender || ''),
        age: Number(age || 0),
        heightCm: Number(heightCm || 0),
        currentWeightKg: Number(currentWeightKg || 0),
        targetWeightKg: Number(targetWeightKg || 0),
        weeklyTargetKg: Number(weeklyTargetKg || 0)
      });
      res.json({
        message: '\u57fa\u7840\u4fe1\u606f\u5df2\u521d\u59cb\u5316',
        user
      });
    } catch (error) {
      next(error);
    }
  });

  app.post('/api/auth/password', requireAuth, (req, res, next) => {
    try {
      const { currentPassword, nextPassword } = req.body || {};
      updateLocalUserPasswordById(req.authUser.id, String(currentPassword || ''), String(nextPassword || ''));
      res.json({
        message: '\u5bc6\u7801\u4fee\u6539\u6210\u529f'
      });
    } catch (error) {
      next(error);
    }
  });

  app.get('/api/user/state', requireAuth, (req, res, next) => {
    try {
      const state = userStateStore.load(req.authUser.id);
      res.json({ state });
    } catch (error) {
      next(error);
    }
  });

  app.put('/api/user/state', requireAuth, (req, res, next) => {
    try {
      const state = userStateStore.save(req.authUser.id, req.body?.state);
      res.json({
        message: '\u7528\u6237\u72b6\u6001\u5df2\u540c\u6b65',
        state
      });
    } catch (error) {
      next(error);
    }
  });

  app.post('/api/ai/chat', async (req, res, next) => {
    try {
      const messages = Array.isArray(req.body?.messages) ? req.body.messages : [];
      console.log(`[ai/chat] received ${messages.length} messages`);
      const reply = await chatWithAi(messages);
      console.log('[ai/chat] reply generated');
      res.json({ reply });
    } catch (error) {
      console.error('[ai/chat] failed:', error instanceof Error ? error.message : error);
      error.status = classifyAiRouteError(error);
      next(error);
    }
  });

  app.post('/api/ai/weekly-report', async (req, res, next) => {
    try {
      const authUser = resolveOptionalAuthUser(req);
      const messages = buildWeeklyReportMessages(authUser, req.body?.week);
      console.log(`[ai/weekly-report] user=${authUser?.email || authUser?.id || 'anonymous'} messages=${messages.length}`);
      const reply = await chatWithAi(messages);
      console.log('[ai/weekly-report] reply generated');
      res.json({ reply });
    } catch (error) {
      console.error('[ai/weekly-report] failed:', error instanceof Error ? error.message : error);
      error.status = classifyAiRouteError(error);
      next(error);
    }
  });

  app.post('/api/ai/vision/food', async (req, res, next) => {
    try {
      const base64Image = String(req.body?.base64Image || '');
      const mimeType = String(req.body?.mimeType || '');
      const result = await analyzeFoodImage(base64Image, mimeType);
      res.json(result);
    } catch (error) {
      next(error);
    }
  });

  app.get('/api/foods/search', async (req, res, next) => {
    try {
      const keyword = String(req.query.q || '');
      const page = Number(req.query.page || 1);
      const foods = await searchFoods(keyword, page);
      res.json({ foods });
    } catch (error) {
      next(error);
    }
  });

  app.use((error, req, res, next) => {
    const message = error instanceof Error ? error.message : 'Server error';
    const status = Number.isInteger(error?.status)
      ? error.status
      : (message.includes('\u5c1a\u672a\u914d\u7f6e') ? 501 : 400);
    res.status(status).json({
      message
    });
  });

  return app;
}

async function startServer() {
  const app = createApp();
  return new Promise((resolve, reject) => {
    const server = app.listen(config.port, config.host, () => {
      console.log(`Backend server listening on http://${config.host}:${config.port}`);
      resolve(server);
    });
    server.on('error', reject);
  });
}

if (require.main === module) {
  startServer().catch((error) => {
    console.error(error);
    process.exit(1);
  });
}

module.exports = {
  createApp,
  startServer
};
