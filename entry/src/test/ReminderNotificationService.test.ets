import { describe, it, expect } from '@ohos/hypium';
import notificationManager from '@ohos.notificationManager';
import common from '@ohos.app.ability.common';
import {
  NotificationAvailabilityService,
  ReminderNotificationPublisher,
  ReminderNotificationRequest,
  buildReminderNotificationRequests,
  createNotificationAvailabilityService,
  createReminderNotificationSyncService,
  managedReminderNotificationIds
} from '../main/ets/services/ReminderNotificationService';
import { SmartReminder } from '../main/ets/models/FeatureInsights';
import { buildReminderSettings, ReminderSettings } from '../main/ets/models/ReminderSettingsController';
import { AppProfileReminderSettings } from '../main/ets/models/AppState';

class MemoryReminderNotificationPublisher implements ReminderNotificationPublisher {
  published: ReminderNotificationRequest[] = [];
  cancelled: number[] = [];

  async publish(request: ReminderNotificationRequest): Promise<void> {
    this.published.push(request);
  }

  async cancel(id: number): Promise<void> {
    this.cancelled.push(id);
  }
}

class MemoryNotificationAvailabilityService implements NotificationAvailabilityService {
  enabled: boolean = true;
  openCount: number = 0;

  async isEnabled(): Promise<boolean> {
    return this.enabled;
  }

  async openSettings(_context: common.Context): Promise<void> {
    this.openCount += 1;
  }
}

export default function reminderNotificationServiceTest() {
  describe('reminderNotificationServiceTest', () => {
    it('buildReminderNotificationRequests should schedule dinner reminders at the configured reminder time when it is still ahead', 0, () => {
      let requests: ReminderNotificationRequest[] = buildReminderNotificationRequests(
        buildReminderSettings(sampleProfileReminderSettings('21:00')),
        [sampleReminder('dinner')],
        timestampForLocalTime(2026, 5, 11, 20, 15)
      );

      expect(requests.length).assertEqual(1);
      expect(requests[0].id).assertEqual(managedReminderNotificationIds.dinner);
      expect(requests[0].deliveryTime).assertEqual(timestampForLocalTime(2026, 5, 11, 21, 0));
      expect(requests[0].content.notificationContentType).assertEqual(notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT);
    });

    it('buildReminderNotificationRequests should publish water reminders as soon as possible during active hours', 0, () => {
      let now: number = timestampForLocalTime(2026, 5, 11, 15, 10);
      let requests: ReminderNotificationRequest[] = buildReminderNotificationRequests(
        buildReminderSettings(sampleProfileReminderSettings('21:00')),
        [sampleReminder('water')],
        now
      );

      expect(requests.length).assertEqual(1);
      expect(requests[0].id).assertEqual(managedReminderNotificationIds.water);
      expect(requests[0].deliveryTime).assertEqual(now + 60 * 1000);
      expect(requests[0].notificationSlotType).assertEqual(notificationManager.SlotType.CONTENT_INFORMATION);
    });

    it('buildReminderNotificationRequests should defer reminders to the next morning during quiet hours', 0, () => {
      let requests: ReminderNotificationRequest[] = buildReminderNotificationRequests(
        buildReminderSettings(sampleProfileReminderSettings('21:00')),
        [sampleReminder('weight')],
        timestampForLocalTime(2026, 5, 11, 23, 5)
      );

      expect(requests.length).assertEqual(1);
      expect(requests[0].deliveryTime).assertEqual(timestampForLocalTime(2026, 5, 12, 8, 0));
    });

    it('buildReminderNotificationRequests should schedule weight reminders for the next morning even during active hours', 0, () => {
      let requests: ReminderNotificationRequest[] = buildReminderNotificationRequests(
        buildReminderSettings(sampleProfileReminderSettings('21:00')),
        [sampleReminder('weight')],
        timestampForLocalTime(2026, 5, 11, 16, 20)
      );

      expect(requests.length).assertEqual(1);
      expect(requests[0].deliveryTime).assertEqual(timestampForLocalTime(2026, 5, 12, 8, 0));
      expect(requests[0].notificationSlotType).assertEqual(notificationManager.SlotType.SERVICE_INFORMATION);
    });

    it('buildReminderNotificationRequests should use a calmer slot for encouragement reminders', 0, () => {
      let requests: ReminderNotificationRequest[] = buildReminderNotificationRequests(
        buildReminderSettings(sampleProfileReminderSettings('21:00')),
        [sampleReminder('encouragement')],
        timestampForLocalTime(2026, 5, 11, 18, 40)
      );

      expect(requests.length).assertEqual(1);
      expect(requests[0].notificationSlotType).assertEqual(notificationManager.SlotType.CONTENT_INFORMATION);
      expect(requests[0].deliveryTime).assertEqual(timestampForLocalTime(2026, 5, 11, 21, 0));
    });

    it('sync should cancel managed notifications before publishing the latest reminder set', 0, async () => {
      let publisher: MemoryReminderNotificationPublisher = new MemoryReminderNotificationPublisher();
      let service = createReminderNotificationSyncService(publisher, new MemoryNotificationAvailabilityService());

      await service.sync(buildReminderSettings(sampleProfileReminderSettings('21:00')), [sampleReminder('dinner')], timestampForLocalTime(2026, 5, 11, 20, 0));

      expect(publisher.cancelled.length).assertEqual(4);
      expect(publisher.published.length).assertEqual(1);
      expect(publisher.published[0].id).assertEqual(managedReminderNotificationIds.dinner);
    });

    it('sync should only clear notifications when notifications are disabled', 0, async () => {
      let publisher: MemoryReminderNotificationPublisher = new MemoryReminderNotificationPublisher();
      let service = createReminderNotificationSyncService(publisher, new MemoryNotificationAvailabilityService());

      let settings: ReminderSettings = buildReminderSettings({
        notificationEnabled: false,
        aiDigestEnabled: true,
        stepSyncEnabled: true,
        waterReminderEnabled: true,
        reminderTime: '21:00'
      });

      await service.sync(settings, [sampleReminder('water')], timestampForLocalTime(2026, 5, 11, 15, 0));

      expect(publisher.cancelled.length).assertEqual(4);
      expect(publisher.published.length).assertEqual(0);
    });

    it('sync should not publish reminders when system notifications are disabled', 0, async () => {
      let publisher: MemoryReminderNotificationPublisher = new MemoryReminderNotificationPublisher();
      let availability: MemoryNotificationAvailabilityService = new MemoryNotificationAvailabilityService();
      availability.enabled = false;
      let service = createReminderNotificationSyncService(publisher, availability);

      await service.sync(buildReminderSettings(sampleProfileReminderSettings('21:00')), [sampleReminder('dinner')], timestampForLocalTime(2026, 5, 11, 20, 0));

      expect(publisher.cancelled.length).assertEqual(4);
      expect(publisher.published.length).assertEqual(0);
    });

    it('notification availability service should open system notification settings through the active implementation', 0, async () => {
      let memoryService: MemoryNotificationAvailabilityService = new MemoryNotificationAvailabilityService();
      let service: NotificationAvailabilityService = createNotificationAvailabilityService(memoryService);

      await service.openSettings({} as common.Context);

      expect(memoryService.openCount).assertEqual(1);
    });
  });
}

function sampleProfileReminderSettings(reminderTime: string) {
  let settings: AppProfileReminderSettings = {
    notificationEnabled: true,
    aiDigestEnabled: true,
    stepSyncEnabled: true,
    waterReminderEnabled: true,
    reminderTime: reminderTime
  };
  return settings;
}

function sampleReminder(type: 'water' | 'dinner' | 'weight' | 'encouragement'): SmartReminder {
  return {
    type: type,
    title: `${type}-title`,
    message: `${type}-message`,
    tint: '#36C79A',
    bgColor: '#ECFBF5'
  };
}

function timestampForLocalTime(year: number, month: number, day: number, hour: number, minute: number): number {
  return new Date(year, month - 1, day, hour, minute, 0, 0).getTime();
}
