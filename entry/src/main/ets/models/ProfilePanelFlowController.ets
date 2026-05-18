import { ProfilePanelType } from './IndexModels';

export interface ProfilePanelDraftState {
  panel: ProfilePanelType;
  panelTitle: string;
  profileNameDraft: string;
  profileGoalDraft: string;
  profileSignatureDraft: string;
  profileWeeklyTargetDraft: string;
  profileReminderTimeDraft: string;
  securityCurrentPasswordDraft: string;
  securityNextPasswordDraft: string;
  securityConfirmPasswordDraft: string;
  profileActionMessage: string;
}

export interface ProfilePanelCloseState {
  panel: ProfilePanelType;
  panelTitle: string;
  profileActionMessage: string;
}

export interface ProfileMenuActionTarget {
  panel: ProfilePanelType;
}

export interface ProfileQuickTagActionTarget {
  type: 'panel' | 'steps' | 'meal' | 'exercise' | 'none';
  panel: ProfilePanelType;
}

export interface ProfileSettingsSaveOutcome {
  ok: boolean;
  message: string;
  name: string;
  signature: string;
  successMessage: string;
  persistAppState: boolean;
  writebackProfileUser: boolean;
}

export interface ProfileGoalSaveOutcome {
  ok: boolean;
  message: string;
  goalText: string;
  weeklyTarget: string;
  reminderTime: string;
  signature: string;
  successMessage: string;
  persistAppState: boolean;
  writebackProfileUser: boolean;
}

export interface ProfilePasswordSaveOutcome {
  ok: boolean;
  message: string;
  currentPassword: string;
  nextPassword: string;
  clearDrafts: boolean;
  persistAppState: boolean;
  defaultSuccessMessage: string;
}

export interface ProfileBenefitRefreshState {
  pointsDelta: number;
  message: string;
}

export function getProfilePanelTitle(panel: ProfilePanelType): string {
  if (panel === 'settings') {
    return '\u8bbe\u7f6e';
  }
  if (panel === 'weekly') {
    return '\u5468\u62a5\u5206\u6790';
  }
  if (panel === 'goal') {
    return '\u6211\u7684\u76ee\u6807';
  }
  if (panel === 'security') {
    return '\u8d26\u53f7\u5b89\u5168';
  }
  if (panel === 'benefits') {
    return '\u4f1a\u5458\u6743\u76ca';
  }
  if (panel === 'feedback') {
    return '\u5e2e\u52a9\u4e0e\u53cd\u9988';
  }
  return '';
}

export function buildProfilePanelDraftState(panel: ProfilePanelType, profileName: string, goalText: string,
  signature: string, weeklyTarget: string): ProfilePanelDraftState {
  return {
    panel: panel,
    panelTitle: getProfilePanelTitle(panel),
    profileNameDraft: profileName,
    profileGoalDraft: goalText,
    profileSignatureDraft: signature,
    profileWeeklyTargetDraft: weeklyTarget,
    profileReminderTimeDraft: '21:00',
    securityCurrentPasswordDraft: '',
    securityNextPasswordDraft: '',
    securityConfirmPasswordDraft: '',
    profileActionMessage: ''
  };
}

export function buildProfilePanelCloseState(): ProfilePanelCloseState {
  return {
    panel: 'none',
    panelTitle: '',
    profileActionMessage: ''
  };
}

export function buildProfileMenuActionTarget(itemId: number): ProfileMenuActionTarget {
  if (itemId === 1) {
    return { panel: 'weekly' };
  }
  if (itemId === 2) {
    return { panel: 'goal' };
  }
  if (itemId === 3) {
    return { panel: 'security' };
  }
  return { panel: 'feedback' };
}

export function buildProfileQuickTagActionTarget(action: string): ProfileQuickTagActionTarget {
  if (action === 'goal') {
    return { type: 'panel', panel: 'goal' };
  }
  if (action === 'steps') {
    return { type: 'steps', panel: 'none' };
  }
  if (action === 'meal') {
    return { type: 'meal', panel: 'none' };
  }
  if (action === 'exercise') {
    return { type: 'exercise', panel: 'none' };
  }
  return { type: 'none', panel: 'none' };
}

export function buildProfileSettingsSaveOutcome(nameDraft: string, signatureDraft: string): ProfileSettingsSaveOutcome {
  if (nameDraft.trim().length === 0 || signatureDraft.trim().length === 0) {
    return {
      ok: false,
      message: '\u6635\u79f0\u548c\u4e2a\u6027\u7b7e\u540d\u90fd\u9700\u8981\u586b\u5199',
      name: '',
      signature: '',
      successMessage: '',
      persistAppState: false,
      writebackProfileUser: false
    };
  }
  let name: string = nameDraft.trim();
  let signature: string = signatureDraft.trim();
  return {
    ok: true,
    message: '',
    name: name,
    signature: signature,
    successMessage: '\u4e2a\u4eba\u4fe1\u606f\u5df2\u4fdd\u5b58',
    persistAppState: true,
    writebackProfileUser: true
  };
}

export function buildProfileGoalSaveOutcome(goalDraft: string, weeklyTargetDraft: string,
  reminderTimeDraft: string): ProfileGoalSaveOutcome {
  if (goalDraft.trim().length === 0 || weeklyTargetDraft.trim().length === 0 || reminderTimeDraft.trim().length === 0) {
    return {
      ok: false,
      message: '\u8bf7\u628a\u76ee\u6807\u4fe1\u606f\u586b\u5199\u5b8c\u6574',
      goalText: '',
      weeklyTarget: '',
      reminderTime: '',
      signature: '',
      successMessage: '',
      persistAppState: false,
      writebackProfileUser: false
    };
  }
  let goalText: string = goalDraft.trim();
  let weeklyTarget: string = weeklyTargetDraft.trim();
  let reminderTime: string = reminderTimeDraft.trim();
  return {
    ok: true,
    message: '',
    goalText: goalText,
    weeklyTarget: weeklyTarget,
    reminderTime: reminderTime,
    signature: `\u672c\u5468\u76ee\u6807\uff1a\u6bcf\u5468\u7a33\u5b9a\u8fdb\u5c55 ${weeklyTarget}kg\uff0c${reminderTime} \u63d0\u9192\u56de\u770b`,
    successMessage: '\u76ee\u6807\u8bbe\u5b9a\u5df2\u66f4\u65b0',
    persistAppState: true,
    writebackProfileUser: true
  };
}

export function buildProfilePasswordSaveOutcome(currentPasswordDraft: string, nextPasswordDraft: string,
  confirmPasswordDraft: string): ProfilePasswordSaveOutcome {
  if (currentPasswordDraft.trim().length === 0 || nextPasswordDraft.trim().length === 0 ||
    confirmPasswordDraft.trim().length === 0) {
    return {
      ok: false,
      message: '\u8bf7\u628a\u5bc6\u7801\u4fe1\u606f\u586b\u5199\u5b8c\u6574',
      currentPassword: '',
      nextPassword: '',
      clearDrafts: false,
      persistAppState: false,
      defaultSuccessMessage: ''
    };
  }
  if (nextPasswordDraft !== confirmPasswordDraft) {
    return {
      ok: false,
      message: '\u4e24\u6b21\u8f93\u5165\u7684\u65b0\u5bc6\u7801\u4e0d\u4e00\u81f4',
      currentPassword: '',
      nextPassword: '',
      clearDrafts: false,
      persistAppState: false,
      defaultSuccessMessage: ''
    };
  }
  return {
    ok: true,
    message: '',
    currentPassword: currentPasswordDraft.trim(),
    nextPassword: nextPasswordDraft.trim(),
    clearDrafts: true,
    persistAppState: true,
    defaultSuccessMessage: '\u5bc6\u7801\u4fee\u6539\u6210\u529f'
  };
}

export function buildRefreshBenefitStatusMessage(pointsDelta: number): ProfileBenefitRefreshState {
  return {
    pointsDelta: 5,
    message: '\u6743\u76ca\u72b6\u6001\u5df2\u5237\u65b0\uff0c\u5df2\u5956\u52b1 5 \u79ef\u5206'
  };
}

export function buildOpenSystemNotificationSettingsMessage(isSystemNotificationEnabled: boolean): string {
  return isSystemNotificationEnabled
    ? '\u7cfb\u7edf\u901a\u77e5\u5df2\u53ef\u7528\uff0c\u63d0\u9192\u4f1a\u5728\u4e0b\u6b21\u540c\u6b65\u540e\u751f\u6548'
    : '\u7cfb\u7edf\u901a\u77e5\u4ecd\u5904\u4e8e\u5173\u95ed\u72b6\u6001\uff0c\u8bf7\u5728\u7cfb\u7edf\u8bbe\u7f6e\u4e2d\u5f00\u542f';
}
