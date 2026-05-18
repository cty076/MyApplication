import { describe, it, expect } from '@ohos/hypium';
import { SmartReminder, buildSmartReminders } from '../main/ets/models/FeatureInsights';
import {
  applyReminderSettingsToProfile,
  buildReminderSettings,
  buildReminderSettingsFromProfile,
  buildReminderSettingsFromProfileReminderSettings,
  normalizeProfileReminderSettings
} from '../main/ets/models/ReminderSettingsController';
import { AppProfileReminderSettings, AppProfileState } from '../main/ets/models/AppState';

export default function reminderSettingsControllerTest() {
  describe('reminderSettingsControllerTest', () => {
    it('buildSmartReminders should suppress water reminders when water reminder is disabled', 0, () => {
      let reminders: SmartReminder[] = buildSmartReminders(500, 2000, 600, 1, true, buildReminderSettings({
        notificationEnabled: true,
        aiDigestEnabled: true,
        stepSyncEnabled: true,
        waterReminderEnabled: false,
        reminderTime: '21:00'
      }));

      expect(reminders.length).assertEqual(1);
      expect(reminders[0].title).assertEqual('今天节奏稳定');
    });

    it('buildSmartReminders should suppress all reminders when notifications are disabled', 0, () => {
      let reminders: SmartReminder[] = buildSmartReminders(300, 2000, 0, 5, true, buildReminderSettings({
        notificationEnabled: false,
        aiDigestEnabled: true,
        stepSyncEnabled: true,
        waterReminderEnabled: true,
        reminderTime: '21:00'
      }));

      expect(reminders.length).assertEqual(0);
    });

    it('normalizeProfileReminderSettings should prefer explicit nested reminder settings', 0, () => {
      let explicit: AppProfileReminderSettings = {
        notificationEnabled: false,
        aiDigestEnabled: false,
        stepSyncEnabled: true,
        waterReminderEnabled: true,
        reminderTime: '20:30'
      };
      let profile: AppProfileState = {
        profileName: '灏忔槑',
        profileEmail: 'demo@health.app',
        profileMembership: '鐧介噾浼氬憳',
        profilePoints: 1200,
        profileGoalText: '鍑忚剛 4kg',
        profileSignature: '缁х画鎺ㄨ繘',
        profileReminderSettings: explicit,
        profileNotificationEnabled: true,
        profileAiDigestEnabled: true,
        profileStepSyncEnabled: false,
        profileWaterReminderEnabled: false,
        profileReminderTimeDraft: '21:00'
      };

      let normalized: AppProfileReminderSettings = normalizeProfileReminderSettings(profile);
      let built = buildReminderSettingsFromProfile(profile);

      expect(normalized.notificationEnabled).assertFalse();
      expect(normalized.aiDigestEnabled).assertFalse();
      expect(normalized.stepSyncEnabled).assertTrue();
      expect(normalized.waterReminderEnabled).assertTrue();
      expect(normalized.reminderTime).assertEqual('20:30');
      expect(built.profile.notificationEnabled).assertFalse();
      expect(built.profile.waterReminderEnabled).assertTrue();
      expect(built.reminderTime).assertEqual('20:30');
    });

    it('normalizeProfileReminderSettings should fall back to legacy flat fields and trim reminder time', 0, () => {
      let profile: AppProfileState = {
        profileName: '灏忔槑',
        profileEmail: 'demo@health.app',
        profileMembership: '鐧介噾浼氬憳',
        profilePoints: 1200,
        profileGoalText: '鍑忚剛 4kg',
        profileSignature: '缁х画鎺ㄨ繘',
        profileNotificationEnabled: true,
        profileAiDigestEnabled: false,
        profileStepSyncEnabled: true,
        profileWaterReminderEnabled: false,
        profileReminderTimeDraft: ' 20:45 '
      };

      let normalized: AppProfileReminderSettings = normalizeProfileReminderSettings(profile);
      let built = buildReminderSettingsFromProfile(profile);

      expect(normalized.notificationEnabled).assertTrue();
      expect(normalized.aiDigestEnabled).assertFalse();
      expect(normalized.stepSyncEnabled).assertTrue();
      expect(normalized.waterReminderEnabled).assertFalse();
      expect(normalized.reminderTime).assertEqual('20:45');
      expect(built.profile.aiDigestEnabled).assertFalse();
      expect(built.profile.waterReminderEnabled).assertFalse();
      expect(built.reminderTime).assertEqual('20:45');
    });

    it('buildReminderSettingsFromProfileReminderSettings should default blank reminder time', 0, () => {
      let built = buildReminderSettingsFromProfileReminderSettings({
        notificationEnabled: true,
        aiDigestEnabled: true,
        stepSyncEnabled: true,
        waterReminderEnabled: true,
        reminderTime: '   '
      });

      expect(built.profile.reminderTime).assertEqual('21:00');
      expect(built.reminderTime).assertEqual('21:00');
    });

    it('applyReminderSettingsToProfile should persist canonical nested settings after legacy fallback restore', 0, () => {
      let legacyProfile: AppProfileState = {
        profileName: '灏忔槑',
        profileEmail: 'demo@health.app',
        profileMembership: '鐧介噾浼氬憳',
        profilePoints: 1200,
        profileGoalText: '鍑忚剛 4kg',
        profileSignature: '缁х画鎺ㄨ繘',
        profileNotificationEnabled: false,
        profileAiDigestEnabled: true,
        profileStepSyncEnabled: false,
        profileWaterReminderEnabled: true,
        profileReminderTimeDraft: ' 22:15 '
      };

      let restored: AppProfileReminderSettings = normalizeProfileReminderSettings(legacyProfile);
      let persisted: AppProfileState = applyReminderSettingsToProfile(legacyProfile, restored);

      expect(restored.notificationEnabled).assertFalse();
      expect(restored.waterReminderEnabled).assertTrue();
      expect(restored.reminderTime).assertEqual('22:15');
      expect(persisted.profileReminderSettings?.notificationEnabled).assertFalse();
      expect(persisted.profileReminderSettings?.waterReminderEnabled).assertTrue();
      expect(persisted.profileReminderSettings?.reminderTime).assertEqual('22:15');
      expect(persisted.profileNotificationEnabled).assertFalse();
      expect(persisted.profileWaterReminderEnabled).assertTrue();
      expect(persisted.profileReminderTimeDraft).assertEqual('22:15');
    });
  });
}
