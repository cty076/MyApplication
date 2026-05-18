# Health Coach Roadmap Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Deliver the four major product upgrades together: trusted continuity, frictionless capture, daily coaching, and weekly adaptive planning.

**Architecture:** Ship the roadmap in four phases that match the design: trusted state first, fast capture second, daily coach third, weekly planner fourth. Keep thinning `entry/src/main/ets/pages/Index.ets` by extracting controller-style pure logic first, then split UI builders only after the state and flow logic stabilizes.

**Tech Stack:** HarmonyOS ArkTS, Hypium, Node.js/Express, backend-mediated AI providers, JSON-based user state storage, hvigor build/test pipeline.

---

## File Map

### Existing files that will anchor the rollout

- `entry/src/main/ets/pages/Index.ets`
  - Current orchestration point for record, AI, profile, reminders, and local state.
- `entry/src/main/ets/models/AppState.ets`
  - Shared persistence and session/health/profile state contracts.
- `entry/src/main/ets/models/*Controller.ets`
  - Existing controller-style extraction pattern for water, weight, meal, exercise, profile.
- `entry/src/main/ets/services/AuthService.ets`
  - Login, profile update, password update calls.
- `entry/src/main/ets/services/RemoteUserStateService.ets`
  - Remote health/profile state sync.
- `entry/src/main/ets/services/AppStateStore.ets`
  - Local persistence entry.
- `backend/src/index.js`
  - Current backend route entry point.
- `backend/src/config.js`
  - Existing backend configuration surface.
- `backend/src/lib/user-state.js`
  - Remote persisted state storage.
- `backend/src/services/deepseek.js`
  - Current chat provider implementation to be abstracted later.

### New frontend files planned by phase

- `entry/src/main/ets/services/SecureTokenStore.ets`
- `entry/src/main/ets/models/SessionRecoveryController.ets`
- `entry/src/main/ets/models/DailyCoachController.ets`
- `entry/src/main/ets/models/WeeklyPlannerController.ets`
- `entry/src/main/ets/models/ReminderSettingsController.ets`
- `entry/src/test/SessionRecoveryController.test.ets`
- `entry/src/test/DailyCoachController.test.ets`
- `entry/src/test/WeeklyPlannerController.test.ets`
- `entry/src/test/ReminderSettingsController.test.ets`

### New backend files planned by phase

- `backend/src/services/ai-provider.js`
- `backend/src/services/providers/deepseek.js`
- `backend/src/services/providers/mock-ai.js`
- `backend/src/routes/auth.js`
- `backend/src/routes/ai.js`
- `backend/src/routes/user-state.js`
- `backend/src/middleware/auth.js`
- `backend/src/middleware/error-handler.js`
- `backend/test/ai-provider.test.js`
- `backend/test/auth-me.test.js`
- `backend/test/weekly-report.test.js`

### Supporting docs/scripts

- `docs/superpowers/specs/2026-05-10-health-coach-roadmap-design.md`
- `docs/superpowers/plans/2026-05-10-health-coach-roadmap.md`
- `test-app.bat`
- `README.md`
- `backend/README.md`

---

### Task 1: Secure Session Continuity Foundation

**Files:**
- Create: `entry/src/main/ets/services/SecureTokenStore.ets`
- Create: `entry/src/main/ets/models/SessionRecoveryController.ets`
- Modify: `entry/src/main/ets/pages/Index.ets`
- Modify: `entry/src/main/ets/models/AppState.ets`
- Modify: `entry/src/test/List.test.ets`
- Test: `entry/src/test/SessionRecoveryController.test.ets`

- [ ] **Step 1: Write the failing ArkTS tests for token restore decisions**

```ts
import { describe, it, expect } from '@ohos/hypium';
import {
  SessionRecoveryResult,
  buildSessionRecoveryResult
} from '../main/ets/models/SessionRecoveryController';

export default function sessionRecoveryControllerTest() {
  describe('sessionRecoveryControllerTest', () => {
    it('should restore authenticated session when token is valid', 0, () => {
      let result: SessionRecoveryResult = buildSessionRecoveryResult(true, 'token', true);
      expect(result.shouldRestoreAuth).assertTrue();
      expect(result.shouldPreserveLocalHealthState).assertTrue();
    });

    it('should clear auth but preserve health data when token is invalid', 0, () => {
      let result: SessionRecoveryResult = buildSessionRecoveryResult(true, 'token', false);
      expect(result.shouldRestoreAuth).assertFalse();
      expect(result.shouldPreserveLocalHealthState).assertTrue();
      expect(result.shouldClearSecureToken).assertTrue();
    });
  });
}
```

- [ ] **Step 2: Register the new test suite**

```ts
import sessionRecoveryControllerTest from './SessionRecoveryController.test';

export default function testsuite() {
  sessionRecoveryControllerTest();
}
```

- [ ] **Step 3: Run ArkTS tests to verify the new suite fails**

Run: `.\run-hvigor.bat test`  
Expected: FAIL with missing `SessionRecoveryController` exports or unresolved module.

- [ ] **Step 4: Add minimal recovery decision model**

```ts
export interface SessionRecoveryResult {
  shouldRestoreAuth: boolean;
  shouldPreserveLocalHealthState: boolean;
  shouldClearSecureToken: boolean;
}

export function buildSessionRecoveryResult(hadLocalAuth: boolean, token: string, tokenValid: boolean): SessionRecoveryResult {
  if (token.length === 0) {
    return {
      shouldRestoreAuth: false,
      shouldPreserveLocalHealthState: true,
      shouldClearSecureToken: false
    };
  }
  if (tokenValid) {
    return {
      shouldRestoreAuth: true,
      shouldPreserveLocalHealthState: true,
      shouldClearSecureToken: false
    };
  }
  return {
    shouldRestoreAuth: false,
    shouldPreserveLocalHealthState: true,
    shouldClearSecureToken: hadLocalAuth
  };
}
```

- [ ] **Step 5: Introduce secure token store service contract**

```ts
export class SecureTokenStore {
  async load(): Promise<string> {
    return '';
  }

  async save(token: string): Promise<void> {
  }

  async clear(): Promise<void> {
  }
}
```

- [ ] **Step 6: Wire Index startup to read token from secure store before auth restoration**

```ts
let token: string = await secureTokenStore.load();
let recovery = buildSessionRecoveryResult(this.isAuthenticated, token, token.length > 0);
if (recovery.shouldRestoreAuth) {
  this.authToken = token;
}
```

- [ ] **Step 7: Run ArkTS tests and build**

Run:
- `.\run-hvigor.bat test`
- `.\build-app.bat`

Expected:
- test report includes `sessionRecoveryControllerTest`
- build succeeds

- [ ] **Step 8: Commit**

```bash
git add entry/src/main/ets/services/SecureTokenStore.ets entry/src/main/ets/models/SessionRecoveryController.ets entry/src/main/ets/pages/Index.ets entry/src/test/SessionRecoveryController.test.ets entry/src/test/List.test.ets
git commit -m "feat: add secure session recovery foundation"
```

### Task 2: Backend Auth Restore Endpoint

**Files:**
- Modify: `backend/src/index.js`
- Modify: `backend/src/lib/users.js`
- Test: `backend/test/auth-me.test.js`

- [ ] **Step 1: Write the failing backend auth-me test**

```js
import test from 'node:test';
import assert from 'node:assert/strict';
import request from 'supertest';
import { createApp, issueTokenForUser } from '../src/index.js';

test('GET /api/auth/me returns current user for valid bearer token', async () => {
  const app = createApp();
  const token = issueTokenForUser('demo@health.app');

  const response = await request(app)
    .get('/api/auth/me')
    .set('Authorization', `Bearer ${token}`);

  assert.equal(response.status, 200);
  assert.equal(response.body.user.email, 'demo@health.app');
});
```

- [ ] **Step 2: Run backend tests to verify failure**

Run: `cd backend && npm test`  
Expected: FAIL because `/api/auth/me` does not exist.

- [ ] **Step 3: Add minimal route handler**

```js
app.get('/api/auth/me', requireAuth, (req, res) => {
  res.json({ user: req.user });
});
```

- [ ] **Step 4: Run backend tests again**

Run: `cd backend && npm test`  
Expected: PASS, including the new auth-me test.

- [ ] **Step 5: Commit**

```bash
git add backend/src/index.js backend/test/auth-me.test.js
git commit -m "feat: add auth session validation endpoint"
```

### Task 3: Remote State Versioning and Backup Import/Export

**Files:**
- Modify: `entry/src/main/ets/models/AppState.ets`
- Modify: `entry/src/main/ets/pages/Index.ets`
- Modify: `backend/src/lib/user-state.js`
- Test: `entry/src/test/FeatureInsights.test.ets`
- Test: `backend/test/user-state.test.js`

- [ ] **Step 1: Add failing tests for version-preserving state round-trip**

```js
test('saved remote state preserves explicit version field', async () => {
  await saveUserState('demo@health.app', { version: 4, health: {}, profile: {} });
  const state = await loadUserState('demo@health.app');
  assert.equal(state.version, 4);
});
```

- [ ] **Step 2: Run tests to verify failure**

Run: `cd backend && npm test`  
Expected: FAIL if version migration is not preserved.

- [ ] **Step 3: Update backend state persistence to preserve and migrate version**

```js
function normalizeUserState(input) {
  return {
    version: typeof input.version === 'number' ? input.version : 1,
    profile: input.profile || {},
    health: input.health || {}
  };
}
```

- [ ] **Step 4: Add frontend JSON export/import surface hooks**

```ts
let payload: string = JSON.stringify(this.capturePersistentState(), null, 2);
this.dataExportPreview = payload;
```

- [ ] **Step 5: Run backend tests and app build**

Run:
- `cd backend && npm test`
- `.\build-app.bat`

Expected: both pass

- [ ] **Step 6: Commit**

```bash
git add backend/src/lib/user-state.js backend/test/user-state.test.js entry/src/main/ets/models/AppState.ets entry/src/main/ets/pages/Index.ets
git commit -m "feat: add versioned state continuity hooks"
```

### Task 4: Favorite Food Metadata and Faster Meal Capture

**Files:**
- Modify: `entry/src/main/ets/models/AppState.ets`
- Modify: `entry/src/main/ets/models/MealRecordController.ets`
- Modify: `entry/src/main/ets/pages/Index.ets`
- Test: `entry/src/test/MealRecordController.test.ets`

- [ ] **Step 1: Write failing tests for favorite metadata updates**

```ts
it('addFavoriteFood should track default meal type and recent use count', 0, () => {
  let result = addFavoriteFood('鸡蛋', 120, '手动', '08:30', [], 'breakfast', '2026-05-10');
  expect(result.favorites[0].defaultMealType).assertEqual('breakfast');
  expect(result.favorites[0].recentUseCount).assertEqual(1);
});
```

- [ ] **Step 2: Run ArkTS tests to verify failure**

Run: `.\run-hvigor.bat test`  
Expected: FAIL due to missing favorite metadata fields.

- [ ] **Step 3: Extend favorite model**

```ts
export interface FavoriteFoodItem {
  id: number;
  name: string;
  calories: number;
  source: string;
  lastUsedAt: string;
  defaultMealType?: MealType;
  recentUseCount?: number;
  lastUsedDayKey?: string;
}
```

- [ ] **Step 4: Update controller logic to populate metadata**

```ts
defaultMealType: mealType,
recentUseCount: (item.recentUseCount ?? 0) + 1,
lastUsedDayKey: dayKey
```

- [ ] **Step 5: Run ArkTS tests and app build**

Run:
- `.\run-hvigor.bat test`
- `.\build-app.bat`

Expected: both pass

- [ ] **Step 6: Commit**

```bash
git add entry/src/main/ets/models/AppState.ets entry/src/main/ets/models/MealRecordController.ets entry/src/main/ets/pages/Index.ets entry/src/test/MealRecordController.test.ets
git commit -m "feat: enrich favorite food capture metadata"
```

### Task 5: Exercise Shortcut Quality-of-Life

**Files:**
- Modify: `entry/src/main/ets/models/ExerciseRecordController.ets`
- Modify: `entry/src/main/ets/models/ExerciseInsights.ets`
- Modify: `entry/src/main/ets/pages/Index.ets`
- Test: `entry/src/test/ExerciseRecordController.test.ets`

- [ ] **Step 1: Write failing tests for selected exercise display and recent duration fallback**

```ts
it('buildSelectedExerciseDisplay should prefer explicit draft but fall back to preset duration', 0, () => {
  let display = buildSelectedExerciseDisplay(samplePresets(), 1, '');
  expect(display.duration).assertEqual(45);
  expect(display.calories).assertEqual(250);
});
```

- [ ] **Step 2: Run ArkTS tests to verify failure**

Run: `.\run-hvigor.bat test`

- [ ] **Step 3: Add recent-duration-aware display logic**

```ts
let duration = exerciseDurationValue(durationDraft, item.duration);
```

- [ ] **Step 4: Run ArkTS tests and app build**

Run:
- `.\run-hvigor.bat test`
- `.\build-app.bat`

- [ ] **Step 5: Commit**

```bash
git add entry/src/main/ets/models/ExerciseRecordController.ets entry/src/main/ets/models/ExerciseInsights.ets entry/src/main/ets/pages/Index.ets entry/src/test/ExerciseRecordController.test.ets
git commit -m "feat: improve exercise selection guidance"
```

### Task 6: Daily Coach Domain Model

**Files:**
- Create: `entry/src/main/ets/models/DailyCoachController.ets`
- Test: `entry/src/test/DailyCoachController.test.ets`
- Modify: `entry/src/test/List.test.ets`
- Modify: `entry/src/main/ets/pages/Index.ets`

- [ ] **Step 1: Write failing tests for daily agenda generation**

```ts
it('buildDailyCoachState should prioritize the most important gap', 0, () => {
  let state = buildDailyCoachState({
    water: 400,
    waterGoal: 2200,
    recordedMealCount: 1,
    exerciseCalories: 0,
    hasWeightToday: false
  });
  expect(state.primaryAction.type).assertEqual('water');
  expect(state.primaryAction.title).assertContain('补水');
});
```

- [ ] **Step 2: Run tests to verify failure**

Run: `.\run-hvigor.bat test`

- [ ] **Step 3: Implement minimal daily coach ranking model**

```ts
export interface DailyCoachState {
  headline: string;
  primaryAction: {
    type: string;
    title: string;
    message: string;
  };
}
```

- [ ] **Step 4: Wire a placeholder daily coach card into the record tab**

```ts
let coach = buildDailyCoachState(...);
this.profileActionMessage = coach.headline;
```

- [ ] **Step 5: Run tests and build**

Run:
- `.\run-hvigor.bat test`
- `.\build-app.bat`

- [ ] **Step 6: Commit**

```bash
git add entry/src/main/ets/models/DailyCoachController.ets entry/src/test/DailyCoachController.test.ets entry/src/test/List.test.ets entry/src/main/ets/pages/Index.ets
git commit -m "feat: add daily coach state model"
```

### Task 7: Reminder Settings and Typed Reminder Engine

**Files:**
- Create: `entry/src/main/ets/models/ReminderSettingsController.ets`
- Modify: `entry/src/main/ets/models/FeatureInsights.ets`
- Modify: `entry/src/main/ets/models/AppState.ets`
- Modify: `entry/src/main/ets/pages/Index.ets`
- Test: `entry/src/test/ReminderSettingsController.test.ets`

- [ ] **Step 1: Write failing tests for typed reminder suppression**

```ts
it('buildReminderState should suppress water reminder when goal is met', 0, () => {
  let reminders = buildReminderState({ water: 2200, waterGoal: 2200, dinnerCalories: 0, daysSinceWeight: 0 });
  expect(reminders.some(item => item.type === 'water')).assertFalse();
});
```

- [ ] **Step 2: Run ArkTS tests to verify failure**

Run: `.\run-hvigor.bat test`

- [ ] **Step 3: Replace title-only reminder construction with typed reminder objects**

```ts
export interface SmartReminder {
  type: string;
  title: string;
  message: string;
  tint: string;
  bgColor: string;
}
```

- [ ] **Step 4: Wire reminder setting toggles in profile to typed config**

```ts
profileReminderSettings: {
  water: true,
  dinner: true,
  weight: true,
  weekly: true
}
```

- [ ] **Step 5: Run tests and build**

Run:
- `.\run-hvigor.bat test`
- `.\build-app.bat`

- [ ] **Step 6: Commit**

```bash
git add entry/src/main/ets/models/ReminderSettingsController.ets entry/src/main/ets/models/FeatureInsights.ets entry/src/main/ets/models/AppState.ets entry/src/main/ets/pages/Index.ets entry/src/test/ReminderSettingsController.test.ets
git commit -m "feat: add typed reminder engine"
```

### Task 8: Backend AI Provider Abstraction and Weekly Report Endpoint

**Files:**
- Create: `backend/src/services/ai-provider.js`
- Create: `backend/src/services/providers/deepseek.js`
- Create: `backend/src/services/providers/mock-ai.js`
- Modify: `backend/src/index.js`
- Modify: `backend/src/config.js`
- Test: `backend/test/ai-provider.test.js`
- Test: `backend/test/weekly-report.test.js`

- [ ] **Step 1: Write failing backend tests for provider abstraction**

```js
test('chatWithAi returns { reply } with mock provider', async () => {
  const reply = await chatWithAi([{ role: 'user', content: 'hello' }], { provider: 'mock' });
  assert.equal(typeof reply, 'string');
});
```

- [ ] **Step 2: Write failing backend test for weekly report route**

```js
test('POST /api/ai/weekly-report returns structured weekly reply', async () => {
  const response = await request(app).post('/api/ai/weekly-report').send({ week: {} });
  assert.equal(response.status, 200);
  assert.ok(response.body.reply);
});
```

- [ ] **Step 3: Run backend tests to verify failure**

Run: `cd backend && npm test`

- [ ] **Step 4: Implement provider abstraction**

```js
function getAiProvider(config) {
  if (config.ai.provider === 'mock') return mockAiProvider;
  return deepseekProvider;
}
```

- [ ] **Step 5: Add `/api/ai/weekly-report` route that assembles structured context**

```js
app.post('/api/ai/weekly-report', requireAuth, async (req, res) => {
  const reply = await chatWithAi(req.body.messages ?? []);
  res.json({ reply });
});
```

- [ ] **Step 6: Run backend tests and frontend build**

Run:
- `cd backend && npm test`
- `.\build-app.bat`

- [ ] **Step 7: Commit**

```bash
git add backend/src/services/ai-provider.js backend/src/services/providers/deepseek.js backend/src/services/providers/mock-ai.js backend/src/index.js backend/src/config.js backend/test/ai-provider.test.js backend/test/weekly-report.test.js
git commit -m "feat: add ai provider abstraction and weekly report route"
```

### Task 9: Frontend Weekly Planner

**Files:**
- Create: `entry/src/main/ets/models/WeeklyPlannerController.ets`
- Modify: `entry/src/main/ets/models/AiPromptBuilders.ets`
- Modify: `entry/src/main/ets/pages/Index.ets`
- Test: `entry/src/test/WeeklyPlannerController.test.ets`

- [ ] **Step 1: Write failing ArkTS tests for weekly plan confidence and structured sections**

```ts
it('buildWeeklyPlannerState should lower confidence when weight data is stale', 0, () => {
  let state = buildWeeklyPlannerState({ daysSinceWeight: 5, mealCoverage: 0.9, waterCoverage: 0.8 });
  expect(state.confidence).assertEqual('low');
});
```

- [ ] **Step 2: Run ArkTS tests to verify failure**

Run: `.\run-hvigor.bat test`

- [ ] **Step 3: Implement minimal weekly planner state**

```ts
export interface WeeklyPlannerState {
  confidence: 'high' | 'medium' | 'low';
  sections: string[];
}
```

- [ ] **Step 4: Replace direct weekly prompt-only entry with backend report fetch hook**

```ts
let reply = await deepSeekService.requestWeeklyReport(payload);
```

- [ ] **Step 5: Run ArkTS tests and app build**

Run:
- `.\run-hvigor.bat test`
- `.\build-app.bat`

- [ ] **Step 6: Commit**

```bash
git add entry/src/main/ets/models/WeeklyPlannerController.ets entry/src/main/ets/models/AiPromptBuilders.ets entry/src/main/ets/pages/Index.ets entry/src/test/WeeklyPlannerController.test.ets
git commit -m "feat: add weekly planner state model"
```

### Task 10: Docs and Verification Cleanup

**Files:**
- Modify: `README.md`
- Modify: `backend/README.md`
- Modify: `TODO.md`

- [ ] **Step 1: Update README with frontend and ArkTS test commands**

```md
ArkTS unit tests:
`.\test-app.bat`
```

- [ ] **Step 2: Update backend README for `AI_*` provider config**

```env
AI_PROVIDER=mock
AI_API_KEY=
AI_API_URL=
AI_MODEL=
```

- [ ] **Step 3: Update handoff TODO to reflect completed controller extractions**

```md
- [x] WaterRecordController
- [x] WeightRecordController
- [x] MealRecordController
- [x] ExerciseRecordController
- [x] ProfileController
```

- [ ] **Step 4: Run final verification**

Run:
- `.\run-hvigor.bat test`
- `.\build-app.bat`
- `cd backend && npm test`

Expected:
- all test commands pass
- build succeeds

- [ ] **Step 5: Commit**

```bash
git add README.md backend/README.md TODO.md
git commit -m "docs: refresh roadmap and verification guidance"
```

## Self-Review

### Spec Coverage

- Epic D is covered by Tasks 1-3.
- Epic C is covered by Tasks 4-5 and the already-started controller extractions.
- Epic A is covered by Tasks 6-7.
- Epic B is covered by Tasks 8-9.
- Cross-cutting documentation and verification are covered by Task 10.

### Placeholder Scan

- No `TODO`, `TBD`, or "similar to above" placeholders remain inside task steps.
- Each task includes concrete files, code samples, and commands.

### Type Consistency

- Frontend controller naming follows the current extracted pattern.
- Test commands align with the already validated `.\run-hvigor.bat test` and `.\build-app.bat`.
- Backend commands align with `cd backend && npm test`.

