import { describe, it, expect } from '@ohos/hypium';
import { ProfilePanelType } from '../main/ets/models/IndexModels';
import {
  ProfileDraftState,
  ProfileCloseState,
  ProfileFeedbackActionState,
  ProfileFeedbackShortcutState,
  ProfileMenuTarget,
  ProfilePreferenceState,
  ProfileQuickTagTarget,
  ProfileValidationResult,
  buildProfileFeedbackActionState,
  buildProfilePanelState,
  buildProfileFeedbackShortcutState,
  buildProfileMenuTarget,
  buildProfilePanelCloseState,
  buildProfileQuickTagTarget,
  buildWeeklyReportActionState,
  toggleProfilePreference,
  validateProfileGoal,
  validateProfilePassword,
  validateProfileSettings
} from '../main/ets/models/ProfileController';

export default function profileControllerTest() {
  describe('profileControllerTest', () => {
    it('buildProfilePanelState should prepare drafts for goal panel', 0, () => {
      let state: ProfileDraftState = buildProfilePanelState('goal', '小明', '减脂 4kg', '继续保持', '0.3');

      expect(state.panel).assertEqual('goal');
      expect(state.panelTitle).assertEqual('我的目标');
      expect(state.profileNameDraft).assertEqual('小明');
      expect(state.profileGoalDraft).assertEqual('减脂 4kg');
      expect(state.profileSignatureDraft).assertEqual('继续保持');
      expect(state.profileWeeklyTargetDraft).assertEqual('0.3');
      expect(state.profileReminderTimeDraft).assertEqual('21:00');
    });

    it('toggleProfilePreference should only flip the selected switch', 0, () => {
      let nextState: ProfilePreferenceState = toggleProfilePreference('waterReminder', {
        notification: true,
        aiDigest: true,
        stepSync: true,
        waterReminder: false
      });

      expect(nextState.notification).assertTrue();
      expect(nextState.aiDigest).assertTrue();
      expect(nextState.stepSync).assertTrue();
      expect(nextState.waterReminder).assertTrue();
    });

    it('validateProfileSettings should reject blank name or signature', 0, () => {
      let invalid: ProfileValidationResult = validateProfileSettings('', ' ');
      let valid: ProfileValidationResult = validateProfileSettings('小明', '继续保持');

      expect(invalid.ok).assertFalse();
      expect(invalid.message).assertEqual('昵称和个性签名都需要填写');
      expect(valid.ok).assertTrue();
    });

    it('validateProfileGoal should reject incomplete goal form', 0, () => {
      let invalid: ProfileValidationResult = validateProfileGoal('减脂 4kg', '', '21:00');
      let valid: ProfileValidationResult = validateProfileGoal('减脂 4kg', '0.3', '21:00');

      expect(invalid.ok).assertFalse();
      expect(invalid.message).assertEqual('请把目标信息填写完整');
      expect(valid.ok).assertTrue();
    });

    it('validateProfilePassword should reject incomplete or mismatched passwords', 0, () => {
      let incomplete: ProfileValidationResult = validateProfilePassword('', '123456', '123456');
      let mismatch: ProfileValidationResult = validateProfilePassword('111111', '123456', '654321');
      let valid: ProfileValidationResult = validateProfilePassword('111111', '123456', '123456');

      expect(incomplete.ok).assertFalse();
      expect(incomplete.message).assertEqual('请把密码信息填写完整');
      expect(mismatch.ok).assertFalse();
      expect(mismatch.message).assertEqual('两次输入的新密码不一致');
      expect(valid.ok).assertTrue();
    });

    it('buildProfilePanelCloseState should clear active panel state', 0, () => {
      let state: ProfileCloseState = buildProfilePanelCloseState();

      expect(state.panel).assertEqual('none');
      expect(state.panelTitle).assertEqual('');
      expect(state.profileActionMessage).assertEqual('');
    });

    it('buildProfileFeedbackShortcutState should prefill feedback and hint', 0, () => {
      let state: ProfileFeedbackShortcutState = buildProfileFeedbackShortcutState('我想提一个新功能需求');

      expect(state.feedbackDraft).assertEqual('我想提一个新功能需求');
      expect(state.profileActionMessage).assertEqual('已填充快捷反馈，可以直接发送');
    });

    it('buildProfileMenuTarget should map menu ids to profile panels', 0, () => {
      let weekly: ProfileMenuTarget = buildProfileMenuTarget(1);
      let goal: ProfileMenuTarget = buildProfileMenuTarget(2);
      let security: ProfileMenuTarget = buildProfileMenuTarget(3);
      let feedback: ProfileMenuTarget = buildProfileMenuTarget(99);

      expect(weekly.panel).assertEqual('weekly');
      expect(goal.panel).assertEqual('goal');
      expect(security.panel).assertEqual('security');
      expect(feedback.panel).assertEqual('feedback');
    });

    it('buildProfileFeedbackActionState should guard empty or blocked submissions', 0, () => {
      let empty: ProfileFeedbackActionState = buildProfileFeedbackActionState('', false);
      let busy: ProfileFeedbackActionState = buildProfileFeedbackActionState('想提个建议', true);
      let ready: ProfileFeedbackActionState = buildProfileFeedbackActionState('想提个建议', false);

      expect(empty.ok).assertFalse();
      expect(empty.message).assertEqual('请先写下你的问题或建议');
      expect(busy.ok).assertFalse();
      expect(busy.message).assertEqual('当前 AI 还在回复上一条消息，稍等一下再发送');
      expect(ready.ok).assertTrue();
    });

    it('buildWeeklyReportActionState should block only while AI is busy', 0, () => {
      let busy: ProfileFeedbackActionState = buildWeeklyReportActionState(true);
      let ready: ProfileFeedbackActionState = buildWeeklyReportActionState(false);

      expect(busy.ok).assertFalse();
      expect(busy.message).assertEqual('当前 AI 还在回复上一条消息，稍等一下再解读周报');
      expect(ready.ok).assertTrue();
    });

    it('buildProfileQuickTagTarget should map quick tags to actions', 0, () => {
      let goal: ProfileQuickTagTarget = buildProfileQuickTagTarget('goal');
      let steps: ProfileQuickTagTarget = buildProfileQuickTagTarget('steps');
      let meal: ProfileQuickTagTarget = buildProfileQuickTagTarget('meal');
      let exercise: ProfileQuickTagTarget = buildProfileQuickTagTarget('exercise');
      let none: ProfileQuickTagTarget = buildProfileQuickTagTarget('none');

      expect(goal.type).assertEqual('panel');
      expect(goal.panel).assertEqual('goal');
      expect(steps.type).assertEqual('steps');
      expect(meal.type).assertEqual('meal');
      expect(exercise.type).assertEqual('exercise');
      expect(none.type).assertEqual('none');
    });
  });
}
