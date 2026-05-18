# Continuation Guide Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Preserve enough project state and next-step guidance that work can continue cleanly after context compression, with no need to rediscover the current roadmap, completed tasks, or validation commands.

**Architecture:** This guide is not a new product feature. It is a continuity artifact that summarizes what is already completed, what remains in priority order, which files are now key integration points, and what verification commands must be run before claiming progress. Use it as the working handoff for the next execution block.

**Tech Stack:** HarmonyOS ArkTS, Hypium, Node.js/Express, backend-mediated AI providers, AppAccount credential storage candidate, hvigor build/test pipeline.

---

## Current Delivered State

### Frontend controller/model extractions already landed

- `entry/src/main/ets/models/WaterRecordController.ets`
- `entry/src/main/ets/models/WeightRecordController.ets`
- `entry/src/main/ets/models/MealRecordController.ets`
- `entry/src/main/ets/models/ExerciseRecordController.ets`
- `entry/src/main/ets/models/ProfileController.ets`
- `entry/src/main/ets/models/SessionRecoveryController.ets`
- `entry/src/main/ets/models/SecureSessionRecovery.ets`
- `entry/src/main/ets/models/ExportPreviewController.ets`
- `entry/src/main/ets/models/DailyCoachController.ets`
- `entry/src/main/ets/models/ReminderSettingsController.ets`
- `entry/src/main/ets/models/WeeklyPlannerController.ets`

### Backend foundations already landed

- `/api/auth/me`
- `/api/ai/weekly-report`
- `backend/src/services/ai-provider.js`
- `backend/src/services/providers/deepseek.js`
- `backend/src/services/providers/mock-ai.js`
- `backend/src/services/weekly-report.js`

### Current validated commands

- Frontend ArkTS tests:
  - `.\run-hvigor.bat test`
  - `.\test-app.bat`
- Frontend build:
  - `.\build-app.bat`
- Backend tests:
  - `cd backend && npm test`

### Most recent known green state

- ArkTS tests: 90+ passing and growing as controller/model tests expand
- Backend tests: 20+ passing and growing with provider/auth/report coverage
- `.\build-app.bat`: passing

### Known tool flake

Hvigor on Windows sometimes throws transient workspace file-lock errors like:

- `EBUSY`
- `EEXIST`

for `.hvigor/dependencyMap`.

Interpretation:

- If this appears while running commands in parallel or close together, treat it as a tool/workspace contention issue first.
- Re-run the command sequentially before assuming code regression.

---

## Remaining Priority Order

Continue in this order unless a blocking regression changes priorities:

1. **Real secure token store**
2. **Typed reminder -> HarmonyOS local notification integration**
3. **Weekly report frontend chain finalization**
   - ensure frontend weekly flow fully uses `/api/ai/weekly-report`
   - persist local weekly report history
   - expose history in weekly/profile view
4. **Route and middleware cleanup on backend**
5. **Further `Index.ets` thinning / UI section extraction**

This order reflects the current product and engineering priorities:

- trust and continuity first
- then coach reminders becoming real system behavior
- then stronger weekly planner/report experience

---

## Immediate Next Task

### Task A: Real Secure Token Store

#### Why this is next

The app already has:

- `SecureTokenStore` interface/seam
- login success path calling secure token save
- logout path clearing token
- startup restore path calling `loadSecureSessionRecovery(...)`
- `/api/auth/me` backend validation endpoint

But the default implementation is still a placeholder seam. That means session continuity architecture exists, but the token persistence substrate is not yet a real production-grade implementation.

#### Recommended implementation direction

Use HarmonyOS `@ohos.account.appAccount` credential APIs as the first real token store implementation:

- `createAppAccountManager()`
- `setCredential(...)`
- `getCredential(...)`
- `deleteCredential(...)`

Why this direction:

- officially supported API surface exists in the local SDK
- much smaller than jumping directly into full HUKS-based custom crypto
- fits the existing `load/save/clear` token store seam
- lets the current session-recovery architecture become truly functional

#### Files to touch

- `entry/src/main/ets/services/SecureTokenStore.ets`
- `entry/src/test/SecureTokenStore.test.ets`
- `entry/src/test/SecureSessionRecovery.test.ets` if seam coverage needs extension
- `entry/src/main/ets/pages/Index.ets` only if the integration path needs tiny adjustments

#### Design rules

- Keep the `SecureTokenStore` interface unchanged.
- Keep `setSecureTokenStore(...)` so tests can still install in-memory/mocked stores.
- Make the default implementation real.
- Fail closed:
  - `load()` returns empty string on credential-miss / unsupported / recoverable errors
  - `save()` and `clear()` swallow operational errors unless a specific reason emerges to escalate
- Do not reintroduce token persistence into `AppPersistentState`.

#### TDD expectations

At minimum, add or extend tests that prove:

- delegating store still works with injected fake store
- default real implementation compiles with ArkTS
- secure recovery still behaves conservatively on load failure

#### Verification

Run sequentially:

```powershell
.\run-hvigor.bat test
.\build-app.bat
```

Optional follow-up if you wire `/api/auth/me` into startup validation during the same phase:

```powershell
cd backend
npm test
```

---

## After Secure Token Store

### Task B: Typed Reminder -> Local Notification

#### Why this is next

Typed reminder logic now exists in:

- `entry/src/main/ets/models/ReminderSettingsController.ets`
- `entry/src/main/ets/models/FeatureInsights.ets`

and profile toggle state is already wired into the reminder model.

What is missing is real system behavior:

- actually scheduling/publishing HarmonyOS notifications
- quiet hours
- suppression when already complete

#### Integration direction

Use HarmonyOS notification APIs plus `wantAgent` where needed for tap actions.

Start small:

- publish or schedule only the current typed reminders
- do not build full recurring background infrastructure yet
- respect:
  - notification master switch
  - water reminder switch
  - quiet hours

#### Core files likely involved

- new: `entry/src/main/ets/services/ReminderNotificationService.ets`
- `entry/src/main/ets/models/ReminderSettingsController.ets`
- `entry/src/main/ets/models/FeatureInsights.ets`
- `entry/src/main/ets/pages/Index.ets`
- tests:
  - `entry/src/test/ReminderSettingsController.test.ets`
  - possibly a new `ReminderNotificationService.test.ets`

---

## Weekly Report Frontend Chain

This line is partly done and should be completed after secure token store and reminder notifications unless there is a product need to finish it first.

### Already done

- backend `/api/ai/weekly-report` exists
- `DeepSeekService.weeklyReport(...)` exists
- `AppHealthState.weeklyReports` exists
- `WeeklyPlannerController.appendWeeklyReportRecord(...)` exists
- `openWeeklyReportInAi()` has begun shifting away from direct prompt-only flow

### Finish checklist

- Make sure `openWeeklyReportInAi()` always uses `deepSeekService.weeklyReport(...)`
- Ensure weekly report replies are appended to local `weeklyReports`
- Keep AI conversation history behavior intentional:
  - decide whether weekly report replies should also appear in normal assistant history
- Make weekly panel show:
  - latest report
  - recent report history

#### Files likely involved

- `entry/src/main/ets/services/DeepSeekService.ets`
- `entry/src/main/ets/models/WeeklyPlannerController.ets`
- `entry/src/main/ets/pages/Index.ets`
- `entry/src/test/WeeklyPlannerController.test.ets`
- if needed: a new focused weekly report flow test

---

## Backend Cleanup Still Worth Doing Later

Not immediate blockers, but next structural improvement after the above:

- split `backend/src/index.js` into route modules
- extract shared backend AI error mapping/middleware
- refine provider config docs to emphasize `AI_*` over legacy-specific env vars

---

## Verification Checklist Before Any Future “Done”

Do not claim progress without running the relevant commands in the current thread:

### Frontend-only change

```powershell
.\run-hvigor.bat test
.\build-app.bat
```

### Backend-only change

```powershell
cd backend
npm test
```

### Cross-cutting change

```powershell
.\run-hvigor.bat test
.\build-app.bat
cd backend
npm test
```

### If hvigor fails with `.hvigor` lock errors

- rerun sequentially
- do not assume code regression first

---

## Important Local Knowledge

- Current working branch: `codex/health-coach-roadmap`
- `TODO.md` may still be untracked locally even though it has useful updated content
- `Index.ets` remains large and noisy in diff, so keep edits surgical
- When adding tests, remember to register them in:
  - `entry/src/test/List.test.ets`

---

## If Context Gets Tight Again

Restart from this exact sequence:

1. read this file
2. implement real `SecureTokenStore`
3. verify `.\run-hvigor.bat test`
4. verify `.\build-app.bat`
5. continue into local notification integration
6. only then return to broader weekly planner/report polish

