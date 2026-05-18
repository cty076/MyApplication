# Health Coach Roadmap Design

## Goal

Upgrade the current HarmonyOS health record app from a capable tracker into a full personal health coach system that delivers all four target experiences together:

1. Daily guidance: open the app and immediately know what to do today.
2. Weekly planning: receive an increasingly accurate weekly health plan.
3. Fast capture: make food and exercise logging dramatically easier.
4. Trust and continuity: keep login state and data stable across restart, reinstall, and device changes.

This design intentionally treats A, B, C, and D as one connected roadmap instead of four separate feature requests.

## Product Direction

The right product is not "more screens" or "more AI prompts". It is a closed loop:

`capture -> understand -> plan -> remind -> act -> review -> adapt`

The app already has fragments of this loop:

- capture: meals, water, weight, exercise
- understand: trend summaries, smart reminders, weekly report prompt
- act: quick record sheets, AI suggestions
- review: weekly report entry, trend calendar

What is missing is orchestration. The user still has to mentally connect the pieces. This roadmap makes the system connect them on the user's behalf.

## Assumptions

Because the user explicitly asked to proceed without back-and-forth confirmation, this design makes the following assumptions:

- Primary target user: someone trying to lose fat or improve daily health consistency, not a clinical patient workflow.
- Devices: HarmonyOS phone first, with backend-backed continuity as the long-term source of truth.
- AI remains backend-mediated. The ArkTS client should not receive third-party API keys.
- The project should keep incremental refactoring discipline and avoid a single rewrite of `Index.ets`.
- Existing features should continue working during the rollout.

## Three Approaches

### Approach 1: Coach-First Leap

Build daily missions, weekly plans, reminders, and AI coaching first. Use existing data plumbing as-is and patch infrastructure later.

Pros:

- Fastest visible product upgrade
- Strongest short-term wow factor

Cons:

- Risky because reminders, session restore, and sync are not solid enough yet
- More likely to create user frustration if plans feel smart but data continuity feels fragile

### Approach 2: Platform-First Foundation

Fix login persistence, backup/import/export, sync, and backend abstraction first. Add coaching features only after the platform is stable.

Pros:

- Lowest infrastructure risk
- Best long-term maintainability

Cons:

- Slower visible product progress
- Feels like internal work for too long

### Approach 3: Layered Closed-Loop Rollout (Recommended)

Build the four target experiences as one staged program:

1. Trust foundation
2. Fast capture
3. Daily coach
4. Weekly adaptive planner

Pros:

- Balances user-visible progress with infrastructure safety
- Keeps each phase independently shippable
- Matches the current codebase, which already has partial building blocks in all four areas

Cons:

- Requires disciplined sequencing
- Slightly more planning overhead up front

## Recommendation

Use Approach 3.

This project already has enough product surface that a pure infrastructure-first strategy would underuse momentum, while a coach-first leap would build on shaky continuity. The layered rollout gives the app a coherent destination and still keeps each phase reasonably scoped.

## North-Star Experience

The finished experience should feel like this:

- In the morning, the user sees today's priorities, not just yesterday's numbers.
- Logging meals, exercise, and water is mostly one-tap or AI-assisted.
- The app notices gaps, nudges appropriately, and suppresses reminders when the user is already on track.
- At the end of the week, the plan updates based on real trend data rather than static thresholds.
- If the app restarts, the user is still logged in, their state is intact, and their plan continues seamlessly.

## Scope Structure

This roadmap is split into four epics, each mapped to the user goals A-D.

### Epic D: Trusted State and Continuity

This must land first because every later coaching feature depends on it.

Core outcomes:

- Secure token storage outside `AppPersistentState`
- Login state restoration on app launch
- Backend `/api/auth/me`
- More robust remote state sync and version migration
- Explicit export/import and recovery surfaces

Functional requirements:

- Store auth token in a secure HarmonyOS storage mechanism, not plain preferences state.
- On startup, read token, validate it, and restore authenticated session without forcing re-login.
- If token is expired, preserve local health data while gracefully downgrading auth state.
- Add JSON backup export/import in addition to current CSV-oriented output.
- Add schema version handling for `/api/user/state`.
- Surface backend connectivity diagnostics in settings.

Why it matters:

- The user cannot trust a coach if the coach forgets them every restart.
- Weekly plans and reminders need stable identity and history.

### Epic C: Frictionless Capture

This phase upgrades the act of logging from "manual form entry" to "guided fast input".

Core outcomes:

- Better meal capture from search, scan, and favorites
- Better exercise capture from presets and recent patterns
- One-tap reuse of frequent items
- Smarter post-scan correction flow

Functional requirements:

- Favorites gain metadata: default meal type, recent use count, last used day.
- Search results can be added and optionally saved to favorites in one flow.
- AI food recognition corrections can become favorites immediately.
- Favorite cards support direct add to breakfast/lunch/dinner/snack.
- Exercise presets support default duration, last-used duration, and recent presets.
- Add "repeat yesterday's breakfast/lunch/dinner" where appropriate.

Why it matters:

- Daily coaching only works if data entry remains lightweight.
- Most users stop logging when friction is higher than motivation.

### Epic A: Daily Coach

This is the first major visible product leap.

Core outcomes:

- Daily mission card
- Prioritized reminders with type-aware logic
- AI quick actions that are grounded in today's actual state
- End-of-day completion summary that drives tomorrow's plan

Functional requirements:

- Replace generic reminders with typed reminder models:
  - water
  - missing meal
  - missing weight
  - weekly report
  - recovery
- Build a daily agenda model:
  - today's calorie budget guidance
  - hydration target progress
  - suggested exercise block
  - key missing record
- Add do-not-disturb behavior after a configurable time, defaulting to 22:00.
- Suppress reminders when relevant goals are already met.
- Profile center gains user controls for reminder categories.
- AI suggestion chips should become action-oriented, such as:
  - "先补一杯 300ml 水"
  - "今晚补一条 20 分钟快走"
  - "先把晚餐记上，我再给你算今天余额"

Why it matters:

- This is the first point where the app feels like a coach instead of a logbook.

### Epic B: Weekly Adaptive Planner

This is the strategic layer that turns accumulated history into a living plan.

Core outcomes:

- Structured weekly report generated from real seven-day data
- Backend-built weekly context instead of fragile client-only prompt assembly
- Dynamic goal adjustment from multi-day trends
- Confidence-aware plan changes

Functional requirements:

- Weekly report should include fixed sections:
  - what went well
  - risk signals
  - next-week goals
  - food suggestions
  - exercise suggestions
  - hydration suggestions
- Build `/api/ai/weekly-report` so the backend assembles context and provider behavior stays centralized.
- Weekly planning should use:
  - 7-day weight trend
  - consistency of meal logging
  - exercise frequency
  - hydration adherence
  - days since last weight entry
- Add confidence scoring:
  - high confidence when data is continuous
  - lower confidence when key inputs are missing
- Persist weekly reports locally and expose recent history in profile.

Why it matters:

- This is what makes the system improve over time instead of repeating static advice.

## Unified User Flow

### Morning

- App restores session and last known state.
- Daily coach card shows:
  - today's priorities
  - target gaps
  - recommended first action

### During the Day

- User logs meals and exercise through fast capture surfaces.
- Scan correction and favorites reduce repeated effort.
- Typed reminders trigger only when they matter.

### Evening

- Completion summary explains what is still missing.
- AI assistant can answer in the context of today's actual log quality.

### End of Week

- Backend assembles weekly context.
- AI weekly report is generated in a fixed structure.
- Goal adjustment updates next week's plan, reminder posture, and confidence.

## Architecture Changes

### Frontend Structure

Keep the current direction: progressively thin `Index.ets` by extracting controller-style pure logic first.

Target controller/model layout:

- `WaterRecordController.ets`
- `WeightRecordController.ets`
- `MealRecordController.ets`
- `ExerciseRecordController.ets`
- `ProfileController.ets`
- future:
  - `DailyCoachController.ets`
  - `WeeklyPlannerController.ets`
  - `SessionRecoveryController.ets`

Target UI/module layout after controller extraction stabilizes:

- `WaterRecordSheet.ets`
- `MealRecordSheet.ets`
- `ExerciseRecordSheet.ets`
- `ProfileDetailSheet.ets`
- `DailyCoachSection.ets`
- `WeeklyPlanSection.ets`

### Backend Structure

Add backend endpoints and service boundaries in this order:

- `/api/auth/me`
- `/api/ai/weekly-report`
- provider abstraction for AI
- rate limiting for auth, AI chat, and vision
- schema-aware remote user state migration

Longer-term route split:

- `routes/auth.js`
- `routes/user-state.js`
- `routes/ai.js`
- `routes/foods.js`

### Data Model Additions

Frontend and remote state will need added fields.

Suggested additions:

- `favoriteFoods[*].defaultMealType`
- `favoriteFoods[*].recentUseCount`
- `favoriteFoods[*].lastUsedDayKey`
- `profile.reminderSettings`
- `profile.reminderQuietHours`
- `health.dailyCoachState`
- `health.weeklyReports`
- `health.planConfidence`
- `health.recoverySuggestion`
- `health.lastWeeklyReportAt`

## Notification Model

Add a typed reminder model rather than relying on title text.

Suggested shape:

- `id`
- `type`
- `title`
- `message`
- `priority`
- `scheduledAt`
- `quietHoursAware`
- `suppressionCondition`

Reminder categories:

- water deficit
- dinner missing
- weight stale
- weekly report ready
- recovery suggestion
- streak rescue

## Security and Continuity Design

Minimum required rules:

- Never reintroduce raw third-party API keys into ArkTS config.
- Never persist auth token in `AppPersistentState`.
- Restore auth state from secure token storage only.
- If auth validation fails, preserve local health state and mark the session unauthenticated.
- Version remote state changes so future migrations are deterministic.

## Analytics and Product Signals

To know whether the roadmap works, track:

- daily logging completion rate
- reminder interaction rate
- favorite reuse rate
- scan-to-record success rate
- weekly report open rate
- weekly plan follow-through rate
- session restoration success rate
- remote sync success/failure rate

These can begin as lightweight counters in local logs or backend metrics and become more formal later.

## Rollout Plan

### Phase 1: Trusted State

Deliver:

- secure token store
- `/api/auth/me`
- startup auth restoration
- clearer backend connection diagnostics

Exit criteria:

- user stays signed in after restart
- invalid token downgrades gracefully without wiping health data

### Phase 2: Frictionless Capture

Deliver:

- upgraded favorite food model
- scan correction -> favorite flow
- one-tap add from favorites into meal types
- recent exercise shortcuts

Exit criteria:

- repeated logging paths require fewer taps than current flow
- corrected scan can be reused later without re-entry

### Phase 3: Daily Coach

Deliver:

- typed reminder engine
- daily mission card
- profile reminder switches
- quiet hours handling

Exit criteria:

- user sees one prioritized daily agenda
- reminders are suppressed when goals are already satisfied

### Phase 4: Weekly Planner

Deliver:

- backend weekly report endpoint
- seven-day structured context
- fixed weekly report sections
- adaptive next-week goal output

Exit criteria:

- weekly report can be regenerated from real history
- next-week goal changes are explainable from the data

## Testing Strategy

Scale tests with the rollout.

### Frontend ArkTS Unit Tests

Continue the current controller-first pattern:

- controller logic gets Hypium tests
- new `.test.ets` files are registered in `entry/src/test/List.test.ets`
- `test-app.bat` and `run-hvigor.bat test` remain the standard commands

Critical test targets:

- session restore decisions
- reminder suppression rules
- plan confidence calculation
- favorite metadata updates
- weekly report request assembly

### Backend Tests

Add targeted Node tests for:

- `/api/auth/me`
- AI provider abstraction
- `/api/ai/weekly-report`
- schema migration behavior
- rate limit response mapping

## Risks

### Risk 1: Too Much AI, Not Enough Determinism

Mitigation:

- keep rule-based prechecks and typed reminder logic outside the model
- use AI for interpretation and suggestion, not basic state truth

### Risk 2: Overloading `Index.ets` During Feature Growth

Mitigation:

- continue controller extraction before major UI rebuilds
- only split builders after logic has stabilized

### Risk 3: User Trust Breaks if Session Restore Fails

Mitigation:

- deliver continuity before ambitious coaching behavior
- preserve local health data even when auth fails

### Risk 4: Notification Spam

Mitigation:

- typed reminder suppression
- quiet hours
- "goal already met" gating

## What Not To Do

- Do not rewrite the app around a new architecture in one pass.
- Do not move provider keys into the client.
- Do not make daily/weekly planning depend entirely on AI output without deterministic fallbacks.
- Do not ship notification-heavy coaching before quiet hours and suppression rules exist.
- Do not couple session restore to destructive state clearing.

## Recommended Next Planning Step

The implementation plan should follow the same phase order as the rollout:

1. secure session continuity
2. frictionless capture upgrades
3. daily coach
4. weekly adaptive planner

Within each phase, keep the current working method:

- extract pure logic first
- add ArkTS tests
- wire page state to controllers
- verify with `run-hvigor.bat test` and `build-app.bat`

