import { AppHealthState, AppProfileState, AppRemoteState, AppSessionState, AuthMode, ChatMessage, ExerciseRecordItem, FavoriteFoodItem, MealRecordItem, WaterRecordItem, WeeklyReportRecord, WeightRecordItem } from './AppState';
import { normalizeProfileReminderSettings } from './ReminderSettingsController';
import { restorePersistedAuthToken } from './AuthSessionPersistence';

export interface AppPersistentStateSegments {
  session: AppSessionState;
  profile: AppProfileState;
  health: AppHealthState;
}

export interface AppPersistentStateLike {
  isAuthenticated: boolean;
  authMode: string;
  authToken: string;
  authHint: string;
  authProvider: string;
  loginEmail: string;
  needsOnboarding: boolean;
  onboardingName: string;
  onboardingGender: string;
  onboardingAge: string;
  onboardingHeight: string;
  onboardingCurrentWeight: string;
  onboardingTargetWeight: string;
  onboardingWeeklyTarget: string;
  profile: AppProfileState;
  health: AppHealthState;
}

export interface ExpandedPersistentState {
  isAuthenticated: boolean;
  authMode: AuthMode;
  authToken: string;
  authHint: string;
  authProvider: string;
  loginEmail: string;
  needsOnboarding: boolean;
  onboardingName: string;
  onboardingGender: string;
  onboardingAge: string;
  onboardingHeight: string;
  onboardingCurrentWeight: string;
  onboardingTargetWeight: string;
  onboardingWeeklyTarget: string;
  profile: AppProfileState;
  health: AppHealthState;
}

export interface AccountStateReset {
  mealRecords: MealRecordItem[];
  waterRecords: WaterRecordItem[];
  exerciseRecords: ExerciseRecordItem[];
  weightRecords: WeightRecordItem[];
  foodFavorites: FavoriteFoodItem[];
  messages: ChatMessage[];
  weeklyReports: WeeklyReportRecord[];
}

export interface AccountStateReuseContext {
  profileEmail: string;
  weightRecordsLength: number;
  mealRecordsLength: number;
  exerciseRecordsLength: number;
  messagesLength: number;
  totalCheckIns: number;
}

export function buildAccountStateReset(defaultMessages: ChatMessage[]): AccountStateReset {
  return {
    mealRecords: [],
    waterRecords: [],
    exerciseRecords: [],
    weightRecords: [],
    foodFavorites: [],
    messages: defaultMessages,
    weeklyReports: []
  };
}

export function mergeRemoteStateKeepingProfile(profile: AppProfileState, remoteState: AppRemoteState): AppRemoteState {
  return {
    version: remoteState.version,
    profile: profile,
    health: {
      activeDayKey: remoteState.health.activeDayKey,
      lastCheckInDayKey: remoteState.health.lastCheckInDayKey,
      checkedToday: remoteState.health.checkedToday,
      totalCheckIns: remoteState.health.totalCheckIns,
      streakDays: remoteState.health.streakDays,
      calories: remoteState.health.calories,
      breakfastCalories: remoteState.health.breakfastCalories,
      lunchCalories: remoteState.health.lunchCalories,
      dinnerCalories: remoteState.health.dinnerCalories,
      snackCalories: remoteState.health.snackCalories,
      water: remoteState.health.water,
      waterRecords: remoteState.health.waterRecords,
      steps: remoteState.health.steps,
      exerciseCaloriesBurned: remoteState.health.exerciseCaloriesBurned,
      stepSyncMessage: remoteState.health.stepSyncMessage,
      isStepPermissionGranted: remoteState.health.isStepPermissionGranted,
      isStepSensorReady: remoteState.health.isStepSensorReady,
      weight: remoteState.health.weight,
      weekLoss: remoteState.health.weekLoss,
      weightUpdateTime: remoteState.health.weightUpdateTime,
      scannedImageUri: remoteState.health.scannedImageUri,
      lastScannedFood: remoteState.health.lastScannedFood,
      lastScannedCalories: remoteState.health.lastScannedCalories,
      lastScannedSummary: remoteState.health.lastScannedSummary,
      lastScannedAssignedMeal: remoteState.health.lastScannedAssignedMeal,
      scannedCaloriesTotal: remoteState.health.scannedCaloriesTotal,
      mealRecords: remoteState.health.mealRecords,
      exerciseRecords: remoteState.health.exerciseRecords,
      weightRecords: remoteState.health.weightRecords,
      foodFavorites: remoteState.health.foodFavorites,
      messages: remoteState.health.messages,
      weeklyReports: Array.isArray(remoteState.health.weeklyReports) ? remoteState.health.weeklyReports : []
    }
  };
}

export function buildPersistentStateFromExpandedState(state: AppPersistentStateSegments, currentDayKey: string,
  shouldRestoreSession: boolean | undefined,
  authToken: string | undefined): ExpandedPersistentState {
  let session: AppSessionState = state.session;
  let profile: AppProfileState = state.profile;
  let health: AppHealthState = state.health;
  let reminderSettings = normalizeProfileReminderSettings(profile);
  let recoveredAuthToken: string = typeof authToken === 'string' ? authToken : restorePersistedAuthToken(session);
  return {
    isAuthenticated: shouldRestoreSession === undefined ? session.isAuthenticated : shouldRestoreSession,
    authMode: session.authMode,
    authToken: recoveredAuthToken,
    authHint: shouldRestoreSession === false && session.isAuthenticated
      ? '\u4f1a\u8bdd\u5df2\u8fc7\u671f\uff0c\u8bf7\u91cd\u65b0\u767b\u5f55'
      : session.authHint,
    authProvider: session.authProvider,
    loginEmail: session.loginEmail,
    needsOnboarding: session.needsOnboarding,
    onboardingName: session.onboardingName,
    onboardingGender: session.onboardingGender,
    onboardingAge: session.onboardingAge,
    onboardingHeight: session.onboardingHeight,
    onboardingCurrentWeight: session.onboardingCurrentWeight,
    onboardingTargetWeight: session.onboardingTargetWeight,
    onboardingWeeklyTarget: session.onboardingWeeklyTarget,
    profile: {
      profileName: profile.profileName,
      profileEmail: profile.profileEmail,
      profileMembership: profile.profileMembership,
      profilePoints: profile.profilePoints,
      profileGoalText: profile.profileGoalText,
      profileSignature: profile.profileSignature,
      profileReminderSettings: profile.profileReminderSettings,
      profileNotificationEnabled: reminderSettings.notificationEnabled,
      profileAiDigestEnabled: reminderSettings.aiDigestEnabled,
      profileStepSyncEnabled: reminderSettings.stepSyncEnabled,
      profileWaterReminderEnabled: reminderSettings.waterReminderEnabled,
      profileReminderTimeDraft: reminderSettings.reminderTime
    },
    health: {
      activeDayKey: health.activeDayKey || currentDayKey,
      lastCheckInDayKey: health.lastCheckInDayKey || (health.checkedToday ? (health.activeDayKey || currentDayKey) : ''),
      checkedToday: health.checkedToday,
      totalCheckIns: health.totalCheckIns,
      streakDays: health.streakDays,
      calories: health.calories,
      breakfastCalories: health.breakfastCalories,
      lunchCalories: health.lunchCalories,
      dinnerCalories: health.dinnerCalories,
      snackCalories: health.snackCalories,
      water: health.water,
      waterRecords: Array.isArray(health.waterRecords) ? health.waterRecords : [],
      steps: health.steps,
      exerciseCaloriesBurned: health.exerciseCaloriesBurned,
      stepSyncMessage: health.stepSyncMessage,
      isStepPermissionGranted: health.isStepPermissionGranted,
      isStepSensorReady: health.isStepSensorReady,
      weight: health.weight,
      weekLoss: health.weekLoss,
      weightUpdateTime: health.weightUpdateTime,
      scannedImageUri: health.scannedImageUri,
      lastScannedFood: health.lastScannedFood,
      lastScannedCalories: health.lastScannedCalories,
      lastScannedSummary: health.lastScannedSummary,
      lastScannedAssignedMeal: health.lastScannedAssignedMeal,
      scannedCaloriesTotal: health.scannedCaloriesTotal,
      mealRecords: Array.isArray(health.mealRecords) ? health.mealRecords : [],
      exerciseRecords: Array.isArray(health.exerciseRecords) ? health.exerciseRecords : [],
      weightRecords: Array.isArray(health.weightRecords) ? health.weightRecords : [],
      foodFavorites: Array.isArray(health.foodFavorites) ? health.foodFavorites : [],
      messages: Array.isArray(health.messages) ? health.messages : [],
      weeklyReports: Array.isArray(health.weeklyReports) ? health.weeklyReports : []
    }
  };
}

export function canReuseLocalStateForUser(state: AccountStateReuseContext, email: string): boolean {
  return state.profileEmail === email && (
    state.weightRecordsLength > 0
      || state.mealRecordsLength > 0
      || state.exerciseRecordsLength > 0
      || state.messagesLength > 1
      || state.totalCheckIns > 0
  );
}
