import { describe, it, expect } from '@ohos/hypium';
import { AppHealthState, AppProfileState, AppRemoteState, ChatMessage, buildAccountStateReset, mergeRemoteStateKeepingProfile } from '../main/ets/models/AppState';
import { buildDifferentAccountResetState, DifferentAccountResetState } from '../main/ets/models/WeeklyPlannerController';

export default function accountIsolationTest() {
  describe('accountIsolationTest', () => {
    it('different-account reset helpers should clear collections and restore default assistant messages', 0, () => {
      let weeklyReset: DifferentAccountResetState = buildDifferentAccountResetState(sampleMessages());
      let collectionReset = buildAccountStateReset(sampleMessages());

      expect(weeklyReset.weeklyReports.length).assertEqual(0);
      expect(weeklyReset.messages.length).assertEqual(1);
      expect(collectionReset.mealRecords.length).assertEqual(0);
      expect(collectionReset.messages[0].content).assertEqual('hello');
    });

    it('mergeRemoteStateKeepingProfile should keep local profile while taking remote health state', 0, () => {
      let merged: AppRemoteState = mergeRemoteStateKeepingProfile(sampleProfile('local@health.app'), sampleRemoteState());

      expect(merged.profile.profileEmail).assertEqual('local@health.app');
      expect(merged.health.water).assertEqual(1200);
      expect(merged.health.weeklyReports?.length).assertEqual(1);
    });
  });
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
