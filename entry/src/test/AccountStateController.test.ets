import { describe, it, expect } from '@ohos/hypium';
import {
  AccountStateReuseContext,
  AppPersistentStateSegments,
  ExpandedPersistentState,
  buildAccountStateReset,
  buildPersistentStateFromExpandedState,
  canReuseLocalStateForUser,
  mergeRemoteStateKeepingProfile
} from '../main/ets/models/AccountStateController';
import { AppHealthState, AppProfileState, AppRemoteState, AppSessionState, ChatMessage } from '../main/ets/models/AppState';

export default function accountStateControllerTest() {
  describe('accountStateControllerTest', () => {
    it('buildPersistentStateFromExpandedState should expand session profile and health fields', 0, () => {
      let built: ExpandedPersistentState = buildPersistentStateFromExpandedState(sampleSegments(), '2026-05-14', true, undefined);

      expect(built.isAuthenticated).assertTrue();
      expect(built.authMode).assertEqual('login');
      expect(built.authToken).assertEqual('');
      expect(built.profile.profileEmail).assertEqual('demo@health.app');
      expect(built.profile.profileReminderTimeDraft).assertEqual('21:00');
      expect(built.health.activeDayKey).assertEqual('2026-05-14');
      expect(built.health.lastCheckInDayKey).assertEqual('2026-05-14');
      expect(built.health.messages.length).assertEqual(1);
    });

    it('mergeRemoteStateKeepingProfile should keep local profile while taking remote health state', 0, () => {
      let merged: AppRemoteState = mergeRemoteStateKeepingProfile(sampleProfile('local@health.app'), sampleRemoteState());

      expect(merged.profile.profileEmail).assertEqual('local@health.app');
      expect(merged.health.water).assertEqual(1200);
      expect(merged.health.weeklyReports?.length).assertEqual(1);
    });

    it('buildAccountStateReset should clear collections and preserve supplied messages', 0, () => {
      let reset = buildAccountStateReset(sampleMessages());

      expect(reset.mealRecords.length).assertEqual(0);
      expect(reset.waterRecords.length).assertEqual(0);
      expect(reset.exerciseRecords.length).assertEqual(0);
      expect(reset.weightRecords.length).assertEqual(0);
      expect(reset.foodFavorites.length).assertEqual(0);
      expect(reset.messages.length).assertEqual(1);
      expect(reset.weeklyReports.length).assertEqual(0);
    });

    it('canReuseLocalStateForUser should require matching email and existing user data', 0, () => {
      let base: AccountStateReuseContext = {
        profileEmail: 'demo@health.app',
        weightRecordsLength: 0,
        mealRecordsLength: 0,
        exerciseRecordsLength: 0,
        messagesLength: 1,
        totalCheckIns: 0
      };

      expect(canReuseLocalStateForUser(base, 'demo@health.app')).assertFalse();
      expect(canReuseLocalStateForUser({
        profileEmail: 'demo@health.app',
        weightRecordsLength: 0,
        mealRecordsLength: 0,
        exerciseRecordsLength: 0,
        messagesLength: 2,
        totalCheckIns: 0
      }, 'demo@health.app')).assertTrue();
      expect(canReuseLocalStateForUser(base, 'other@health.app')).assertFalse();
    });
  });
}

function sampleSegments(): AppPersistentStateSegments {
  return {
    session: sampleSession(),
    profile: sampleProfile('demo@health.app'),
    health: sampleHealth()
  };
}

function sampleSession(): AppSessionState {
  return {
    isAuthenticated: true,
    authMode: 'login',
    authToken: '  persisted-token  ',
    authHint: 'welcome back',
    authProvider: 'demo',
    loginEmail: 'demo@health.app',
    needsOnboarding: false,
    onboardingName: 'Test User',
    onboardingGender: 'female',
    onboardingAge: '28',
    onboardingHeight: '168',
    onboardingCurrentWeight: '61',
    onboardingTargetWeight: '58',
    onboardingWeeklyTarget: '0.3'
  };
}

function sampleProfile(email: string): AppProfileState {
  return {
    profileName: 'Local User',
    profileEmail: email,
    profileMembership: 'Gold',
    profilePoints: 10,
    profileGoalText: 'Lose 2kg',
    profileSignature: 'steady',
    profileNotificationEnabled: true,
    profileAiDigestEnabled: true,
    profileStepSyncEnabled: true,
    profileWaterReminderEnabled: false,
    profileReminderTimeDraft: '21:00'
  };
}

function sampleRemoteState(): AppRemoteState {
  return {
    version: 3,
    profile: sampleProfile('remote@health.app'),
    health: sampleHealth()
  };
}

function sampleHealth(): AppHealthState {
  return {
    activeDayKey: '2026-05-14',
    lastCheckInDayKey: '2026-05-14',
    checkedToday: true,
    totalCheckIns: 3,
    streakDays: 2,
    calories: 1400,
    breakfastCalories: 300,
    lunchCalories: 500,
    dinnerCalories: 600,
    snackCalories: 0,
    water: 1200,
    waterRecords: [],
    steps: 5000,
    exerciseCaloriesBurned: 200,
    stepSyncMessage: 'synced',
    isStepPermissionGranted: true,
    isStepSensorReady: true,
    weight: 61.2,
    weekLoss: 0.3,
    weightUpdateTime: '08:00',
    scannedImageUri: '',
    lastScannedFood: '',
    lastScannedCalories: 0,
    lastScannedSummary: '',
    lastScannedAssignedMeal: '',
    scannedCaloriesTotal: 0,
    mealRecords: [],
    exerciseRecords: [],
    weightRecords: [],
    foodFavorites: [],
    messages: sampleMessages(),
    weeklyReports: [{
      id: 1,
      createdAt: '2026-05-13 20:00',
      summary: 'summary',
      confidenceScore: 80,
      confidenceLabel: 'high',
      reply: 'previous weekly report'
    }]
  };
}

function sampleMessages(): ChatMessage[] {
  return [
    {
      id: 1,
      role: 'assistant',
      content: 'hello'
    }
  ];
}
