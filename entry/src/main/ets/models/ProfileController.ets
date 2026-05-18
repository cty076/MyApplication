import { ProfilePanelType } from './IndexModels';
import {
  buildProfileMenuActionTarget as buildProfileMenuActionTargetFlow,
  buildProfilePanelCloseState as buildProfilePanelCloseStateFlow,
  buildProfilePanelDraftState as buildProfilePanelDraftStateFlow,
  buildProfileQuickTagActionTarget as buildProfileQuickTagActionTargetFlow
} from './ProfilePanelFlowController';

export interface ProfileDraftState {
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

export interface ProfilePreferenceState {
  notification: boolean;
  aiDigest: boolean;
  stepSync: boolean;
  waterReminder: boolean;
}

export interface ProfileCloseState {
  panel: ProfilePanelType;
  panelTitle: string;
  profileActionMessage: string;
}

export interface ProfileFeedbackShortcutState {
  feedbackDraft: string;
  profileActionMessage: string;
}

export interface ProfileFeedbackActionState {
  ok: boolean;
  message: string;
}

export interface ProfileMenuTarget {
  panel: ProfilePanelType;
}

export interface ProfileQuickTagTarget {
  type: 'panel' | 'steps' | 'meal' | 'exercise' | 'none';
  panel: ProfilePanelType;
}

export interface ProfileValidationResult {
  ok: boolean;
  message: string;
}

export function buildProfilePanelState(panel: ProfilePanelType, profileName: string, goalText: string,
  signature: string, weeklyTarget: string): ProfileDraftState {
  return buildProfilePanelDraftStateFlow(panel, profileName, goalText, signature, weeklyTarget);
}

export function toggleProfilePreference(toggleKey: string, current: ProfilePreferenceState): ProfilePreferenceState {
  return {
    notification: toggleKey === 'notification' ? !current.notification : current.notification,
    aiDigest: toggleKey === 'aiDigest' ? !current.aiDigest : current.aiDigest,
    stepSync: toggleKey === 'stepSync' ? !current.stepSync : current.stepSync,
    waterReminder: toggleKey === 'waterReminder' ? !current.waterReminder : current.waterReminder
  };
}

export function buildProfilePanelCloseState(): ProfileCloseState {
  return buildProfilePanelCloseStateFlow();
}

export function buildProfileFeedbackShortcutState(message: string): ProfileFeedbackShortcutState {
  return {
    feedbackDraft: message,
    profileActionMessage: '\u5df2\u586b\u5145\u5feb\u6377\u53cd\u9988\uff0c\u53ef\u4ee5\u76f4\u63a5\u53d1\u9001'
  };
}

export function buildProfileFeedbackActionState(content: string, isRequesting: boolean): ProfileFeedbackActionState {
  if (content.trim().length === 0) {
    return {
      ok: false,
      message: '\u8bf7\u5148\u5199\u4e0b\u4f60\u7684\u95ee\u9898\u6216\u5efa\u8bae'
    };
  }
  if (isRequesting) {
    return {
      ok: false,
      message: '\u5f53\u524d AI \u8fd8\u5728\u56de\u590d\u4e0a\u4e00\u6761\u6d88\u606f\uff0c\u7a0d\u7b49\u4e00\u4e0b\u518d\u53d1\u9001'
    };
  }
  return {
    ok: true,
    message: ''
  };
}

export function buildWeeklyReportActionState(isRequesting: boolean): ProfileFeedbackActionState {
  if (isRequesting) {
    return {
      ok: false,
      message: '\u5f53\u524d AI \u8fd8\u5728\u56de\u590d\u4e0a\u4e00\u6761\u6d88\u606f\uff0c\u7a0d\u7b49\u4e00\u4e0b\u518d\u89e3\u8bfb\u5468\u62a5'
    };
  }
  return {
    ok: true,
    message: ''
  };
}

export function buildProfileMenuTarget(itemId: number): ProfileMenuTarget {
  return buildProfileMenuActionTargetFlow(itemId);
}

export function buildProfileQuickTagTarget(action: string): ProfileQuickTagTarget {
  return buildProfileQuickTagActionTargetFlow(action);
}

export function validateProfileSettings(name: string, signature: string): ProfileValidationResult {
  if (name.trim().length === 0 || signature.trim().length === 0) {
    return {
      ok: false,
      message: '\u6635\u79f0\u548c\u4e2a\u6027\u7b7e\u540d\u90fd\u9700\u8981\u586b\u5199'
    };
  }
  return {
    ok: true,
    message: ''
  };
}

export function validateProfileGoal(goalText: string, weeklyTarget: string, reminderTime: string): ProfileValidationResult {
  if (goalText.trim().length === 0 || weeklyTarget.trim().length === 0 || reminderTime.trim().length === 0) {
    return {
      ok: false,
      message: '\u8bf7\u628a\u76ee\u6807\u4fe1\u606f\u586b\u5199\u5b8c\u6574'
    };
  }
  return {
    ok: true,
    message: ''
  };
}

export function validateProfilePassword(currentPassword: string, nextPassword: string,
  confirmPassword: string): ProfileValidationResult {
  if (currentPassword.trim().length === 0 || nextPassword.trim().length === 0 || confirmPassword.trim().length === 0) {
    return {
      ok: false,
      message: '\u8bf7\u628a\u5bc6\u7801\u4fe1\u606f\u586b\u5199\u5b8c\u6574'
    };
  }
  if (nextPassword !== confirmPassword) {
    return {
      ok: false,
      message: '\u4e24\u6b21\u8f93\u5165\u7684\u65b0\u5bc6\u7801\u4e0d\u4e00\u81f4'
    };
  }
  return {
    ok: true,
    message: ''
  };
}
