import { AppProfileReminderSettings, AppProfileState } from './AppState';

export type SmartReminderType = 'water' | 'dinner' | 'weight' | 'encouragement';

export interface ReminderSettings {
  profile: AppProfileReminderSettings;
  reminderTime: string;
  enabledTypes: SmartReminderType[];
}

export function buildReminderSettings(input: AppProfileReminderSettings): ReminderSettings {
  let normalized: AppProfileReminderSettings = normalizeReminderSettingsInput(input);
  let enabledTypes: SmartReminderType[] = [];
  if (normalized.notificationEnabled && normalized.waterReminderEnabled) {
    enabledTypes.push('water');
  }
  if (normalized.notificationEnabled) {
    enabledTypes.push('dinner');
    enabledTypes.push('weight');
    enabledTypes.push('encouragement');
  }
  return {
    profile: normalized,
    reminderTime: normalized.reminderTime,
    enabledTypes: enabledTypes
  };
}

export function normalizeReminderSettingsInput(input: AppProfileReminderSettings): AppProfileReminderSettings {
  return {
    notificationEnabled: input.notificationEnabled,
    aiDigestEnabled: input.aiDigestEnabled,
    stepSyncEnabled: input.stepSyncEnabled,
    waterReminderEnabled: input.waterReminderEnabled,
    reminderTime: input.reminderTime.trim().length > 0 ? input.reminderTime.trim() : '21:00'
  };
}

export function normalizeProfileReminderSettings(profile: AppProfileState): AppProfileReminderSettings {
  let saved: AppProfileReminderSettings | undefined = profile.profileReminderSettings;
  return normalizeReminderSettingsInput({
    notificationEnabled: saved?.notificationEnabled ?? profile.profileNotificationEnabled ?? true,
    aiDigestEnabled: saved?.aiDigestEnabled ?? profile.profileAiDigestEnabled ?? true,
    stepSyncEnabled: saved?.stepSyncEnabled ?? profile.profileStepSyncEnabled ?? true,
    waterReminderEnabled: saved?.waterReminderEnabled ?? profile.profileWaterReminderEnabled ?? false,
    reminderTime: saved?.reminderTime && saved.reminderTime.trim().length > 0
      ? saved.reminderTime.trim()
      : (profile.profileReminderTimeDraft && profile.profileReminderTimeDraft.trim().length > 0
        ? profile.profileReminderTimeDraft.trim()
        : '21:00')
  });
}

export function buildReminderSettingsFromProfile(profile: AppProfileState): ReminderSettings {
  return buildReminderSettings(normalizeProfileReminderSettings(profile));
}

export function buildReminderSettingsFromProfileReminderSettings(profileReminderSettings: AppProfileReminderSettings): ReminderSettings {
  return buildReminderSettings(profileReminderSettings);
}

export function applyReminderSettingsToProfile(profile: AppProfileState,
  reminderSettings: AppProfileReminderSettings): AppProfileState {
  let normalized: AppProfileReminderSettings = normalizeReminderSettingsInput(reminderSettings);
  return {
    profileName: profile.profileName,
    profileEmail: profile.profileEmail,
    profileMembership: profile.profileMembership,
    profilePoints: profile.profilePoints,
    profileGoalText: profile.profileGoalText,
    profileSignature: profile.profileSignature,
    profileReminderSettings: normalized,
    // Transitional legacy fields: kept only so older restore/readers still see the values.
    profileNotificationEnabled: normalized.notificationEnabled,
    profileAiDigestEnabled: normalized.aiDigestEnabled,
    profileStepSyncEnabled: normalized.stepSyncEnabled,
    profileWaterReminderEnabled: normalized.waterReminderEnabled,
    profileReminderTimeDraft: normalized.reminderTime
  };
}

export function shouldShowReminderType(settings: ReminderSettings, type: SmartReminderType): boolean {
  if (!settings.profile.notificationEnabled) {
    return false;
  }
  for (let index = 0; index < settings.enabledTypes.length; index++) {
    if (settings.enabledTypes[index] === type) {
      return true;
    }
  }
  return false;
}
