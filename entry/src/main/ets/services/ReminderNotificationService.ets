import notificationManager from '@ohos.notificationManager';
import wantAgent from '@ohos.app.ability.wantAgent';
import Want from '@ohos.app.ability.Want';
import common from '@ohos.app.ability.common';
import { SmartReminder } from '../models/FeatureInsights';
import { ReminderSettings } from '../models/ReminderSettingsController';

export interface ReminderNotificationRequest {
  id: number;
  deliveryTime: number;
  content: notificationManager.NotificationContent;
  notificationSlotType: notificationManager.SlotType;
  title: string;
  message: string;
  extraInfo: Record<string, Object>;
}

export interface ReminderNotificationPublisher {
  publish(request: ReminderNotificationRequest): Promise<void>;
  cancel(id: number): Promise<void>;
}

export interface NotificationAvailabilityService {
  isEnabled(): Promise<boolean>;
  openSettings(context: common.Context): Promise<void>;
}

export interface ReminderNotificationSyncService {
  sync(settings: ReminderSettings, reminders: SmartReminder[], now: number): Promise<void>;
}

export interface ManagedReminderNotificationIds {
  water: number;
  dinner: number;
  weight: number;
  encouragement: number;
}

interface NotificationExtraInfo {
  reminderType: Object;
}

interface ReminderLaunchParameters {
  reminderNotificationId: Object;
}

interface ReminderWantAgentInfo {
  wants: Want[];
  actionType: wantAgent.OperationType;
  requestCode: number;
  actionFlags: wantAgent.WantAgentFlags[];
}

interface ReminderParametersMap extends Record<string, Object> {
  reminderNotificationId: Object;
}

interface ReminderNotificationPublishPayload {
  id: number;
  content: notificationManager.NotificationContent;
  notificationSlotType: notificationManager.SlotType;
  deliveryTime: number;
  wantAgent?: object;
  tapDismissed: boolean;
  showDeliveryTime: boolean;
  label: string;
  extraInfo: Record<string, Object>;
  isAlertOnce: boolean;
}

interface NotificationBasicContentPayload extends notificationManager.NotificationBasicContent {
  title: string;
  text: string;
  additionalText: string;
}

interface NotificationContentPayload extends notificationManager.NotificationContent {
  notificationContentType: notificationManager.ContentType;
  normal: NotificationBasicContentPayload;
}

export const managedReminderNotificationIds: ManagedReminderNotificationIds = {
  water: 4101,
  dinner: 4102,
  weight: 4103,
  encouragement: 4104
};

const QUIET_HOUR_START: number = 22;
const QUIET_HOUR_END: number = 8;
const ACTIVE_REMINDER_DELAY_MS: number = 60 * 1000;

class HarmonyReminderNotificationPublisher implements ReminderNotificationPublisher {
  async publish(request: ReminderNotificationRequest): Promise<void> {
    try {
      let wantAgentValue: object | undefined = await this.buildOpenAppWantAgent(request.id);
      let payload: ReminderNotificationPublishPayload = {
        id: request.id,
        content: request.content,
        notificationSlotType: request.notificationSlotType,
        deliveryTime: request.deliveryTime,
        wantAgent: wantAgentValue,
        tapDismissed: true,
        showDeliveryTime: true,
        label: `health-reminder-${request.id}`,
        extraInfo: request.extraInfo,
        isAlertOnce: false
      };
      await notificationManager.publish(payload);
    } catch (error) {
    }
  }

  async cancel(id: number): Promise<void> {
    try {
      await notificationManager.cancel(id, `health-reminder-${id}`);
    } catch (error) {
      try {
        await notificationManager.cancel(id);
      } catch (innerError) {
      }
    }
  }

  private async buildOpenAppWantAgent(id: number): Promise<object | undefined> {
    try {
      let parameters: ReminderParametersMap = {} as ReminderParametersMap;
      parameters.reminderNotificationId = id as Object;
      let appWant: Want = new Want();
      appWant.bundleName = 'com.example.myapplication';
      appWant.abilityName = 'EntryAbility';
      appWant.moduleName = 'entry';
      appWant.parameters = parameters;
      let info: ReminderWantAgentInfo = {
        wants: [appWant],
        actionType: wantAgent.OperationType.START_ABILITY,
        requestCode: id,
        actionFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
      };
      return await wantAgent.getWantAgent(info);
    } catch (error) {
      return undefined;
    }
  }
}

class DefaultReminderNotificationSyncService implements ReminderNotificationSyncService {
  private readonly publisher: ReminderNotificationPublisher;
  private readonly availabilityService: NotificationAvailabilityService;

  constructor(publisher: ReminderNotificationPublisher, availabilityService: NotificationAvailabilityService) {
    this.publisher = publisher;
    this.availabilityService = availabilityService;
  }

  async sync(settings: ReminderSettings, reminders: SmartReminder[], now: number): Promise<void> {
    await cancelManagedReminderNotifications(this.publisher);
    if (!await this.availabilityService.isEnabled()) {
      return;
    }
    let requests: ReminderNotificationRequest[] = buildReminderNotificationRequests(settings, reminders, now);
    for (let index = 0; index < requests.length; index++) {
      await this.publisher.publish(requests[index]);
    }
  }
}

export function createReminderNotificationSyncService(
  publisher: ReminderNotificationPublisher,
  availabilityService: NotificationAvailabilityService = notificationAvailabilityService
): ReminderNotificationSyncService {
  return new DefaultReminderNotificationSyncService(publisher, availabilityService);
}

class HarmonyNotificationAvailabilityService implements NotificationAvailabilityService {
  async isEnabled(): Promise<boolean> {
    try {
      return await notificationManager.isNotificationEnabled();
    } catch (error) {
      return false;
    }
  }

  async openSettings(context: common.Context): Promise<void> {
    try {
      await notificationManager.openNotificationSettings(context as common.UIAbilityContext);
    } catch (error) {
    }
  }
}

class DelegatingNotificationAvailabilityService implements NotificationAvailabilityService {
  private readonly active: NotificationAvailabilityService;

  constructor(active: NotificationAvailabilityService) {
    this.active = active;
  }

  async isEnabled(): Promise<boolean> {
    return this.active.isEnabled();
  }

  async openSettings(context: common.Context): Promise<void> {
    await this.active.openSettings(context);
  }
}

export function createNotificationAvailabilityService(
  service: NotificationAvailabilityService
): NotificationAvailabilityService {
  return new DelegatingNotificationAvailabilityService(service);
}

export function buildReminderNotificationRequests(
  settings: ReminderSettings,
  reminders: SmartReminder[],
  now: number
): ReminderNotificationRequest[] {
  if (!settings.profile.notificationEnabled) {
    return [];
  }

  let requests: ReminderNotificationRequest[] = [];
  for (let index = 0; index < reminders.length; index++) {
    let reminder: SmartReminder = reminders[index];
    let reminderId: number = reminderNotificationId(reminder.type);
    if (reminderId <= 0) {
      continue;
    }
    requests.push({
      id: reminderId,
      title: reminder.title,
      message: reminder.message,
      deliveryTime: nextReminderDeliveryTime(reminder.type, settings.reminderTime, now),
      notificationSlotType: reminderNotificationSlotType(reminder.type),
      content: {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: {
          title: reminder.title,
          text: reminder.message,
          additionalText: 'Health Coach'
        }
      } as NotificationContentPayload,
      extraInfo: buildNotificationExtraInfo(reminder.type)
    });
  }
  return requests;
}

export async function cancelManagedReminderNotifications(
  publisher: ReminderNotificationPublisher
): Promise<void> {
  let ids: number[] = [
    managedReminderNotificationIds.water,
    managedReminderNotificationIds.dinner,
    managedReminderNotificationIds.weight,
    managedReminderNotificationIds.encouragement
  ];
  for (let index = 0; index < ids.length; index++) {
    await publisher.cancel(ids[index]);
  }
}

function reminderNotificationId(type: string): number {
  if (type === 'water') {
    return managedReminderNotificationIds.water;
  }
  if (type === 'dinner') {
    return managedReminderNotificationIds.dinner;
  }
  if (type === 'weight') {
    return managedReminderNotificationIds.weight;
  }
  if (type === 'encouragement') {
    return managedReminderNotificationIds.encouragement;
  }
  return -1;
}

function nextReminderDeliveryTime(type: string, reminderTime: string, now: number): number {
  let current: Date = new Date(now);
  if (isQuietHour(current)) {
    return nextMorningTimestamp(current);
  }

  if (type === 'water') {
    return now + ACTIVE_REMINDER_DELAY_MS;
  }

  if (type === 'weight') {
    return nextMorningTimestamp(current);
  }

  let parsed: TimeOfDay = parseReminderTime(reminderTime);
  let candidate: Date = new Date(current.getFullYear(), current.getMonth(), current.getDate(), parsed.hour, parsed.minute, 0, 0);
  if (candidate.getTime() <= now) {
    if (type === 'encouragement') {
      return nextMorningTimestamp(current);
    }
    return now + ACTIVE_REMINDER_DELAY_MS;
  }
  return candidate.getTime();
}

function reminderNotificationSlotType(type: string): notificationManager.SlotType {
  if (type === 'water' || type === 'encouragement') {
    return notificationManager.SlotType.CONTENT_INFORMATION;
  }
  return notificationManager.SlotType.SERVICE_INFORMATION;
}

function isQuietHour(date: Date): boolean {
  let hour: number = date.getHours();
  return hour >= QUIET_HOUR_START || hour < QUIET_HOUR_END;
}

function nextMorningTimestamp(date: Date): number {
  let target: Date = new Date(date.getFullYear(), date.getMonth(), date.getDate(), QUIET_HOUR_END, 0, 0, 0);
  if (target.getTime() <= date.getTime()) {
    target.setDate(target.getDate() + 1);
  }
  return target.getTime();
}

interface TimeOfDay {
  hour: number;
  minute: number;
}

function parseReminderTime(value: string): TimeOfDay {
  let trimmed: string = value.trim();
  let parts: string[] = trimmed.split(':');
  if (parts.length !== 2) {
    return {
      hour: 21,
      minute: 0
    };
  }

  let hour: number = Number(parts[0]);
  let minute: number = Number(parts[1]);
  if (!isFinite(hour) || hour < 0 || hour > 23 || !isFinite(minute) || minute < 0 || minute > 59) {
    return {
      hour: 21,
      minute: 0
    };
  }
  return {
    hour: Math.floor(hour),
    minute: Math.floor(minute)
  };
}

function buildNotificationExtraInfo(type: string): Record<string, Object> {
  let extraInfo: Record<string, Object> = {} as Record<string, Object>;
  extraInfo['reminderType'] = type as Object;
  return extraInfo;
}

export const reminderNotificationSyncService: ReminderNotificationSyncService =
  createReminderNotificationSyncService(
    new HarmonyReminderNotificationPublisher(),
    new HarmonyNotificationAvailabilityService()
  );

export const notificationAvailabilityService: NotificationAvailabilityService =
  createNotificationAvailabilityService(new HarmonyNotificationAvailabilityService());
