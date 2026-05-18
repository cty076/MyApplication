import { describe, it, expect } from '@ohos/hypium';
import {
  buildOpenSystemNotificationSettingsMessage,
  buildProfileGoalSaveOutcome,
  buildProfileMenuActionTarget,
  buildProfilePanelCloseState,
  buildProfilePanelDraftState,
  buildProfilePasswordSaveOutcome,
  buildProfileQuickTagActionTarget,
  buildProfileSettingsSaveOutcome,
  buildRefreshBenefitStatusMessage
} from '../main/ets/models/ProfilePanelFlowController';

export default function profilePanelFlowControllerTest() {
  describe('profilePanelFlowControllerTest', () => {
    it('buildProfilePanelDraftState should prepare panel title and drafts for goal', 0, () => {
      let state = buildProfilePanelDraftState('goal', 'Xiao Ming', 'cut 4kg', 'keep going', '0.3');

      expect(state.panel).assertEqual('goal');
      expect(state.panelTitle).assertEqual('\u6211\u7684\u76ee\u6807');
      expect(state.profileNameDraft).assertEqual('Xiao Ming');
      expect(state.profileGoalDraft).assertEqual('cut 4kg');
      expect(state.profileSignatureDraft).assertEqual('keep going');
      expect(state.profileWeeklyTargetDraft).assertEqual('0.3');
      expect(state.profileReminderTimeDraft).assertEqual('21:00');
      expect(state.profileActionMessage).assertEqual('');
    });

    it('buildProfilePanelCloseState should clear panel state', 0, () => {
      let state = buildProfilePanelCloseState();

      expect(state.panel).assertEqual('none');
      expect(state.panelTitle).assertEqual('');
      expect(state.profileActionMessage).assertEqual('');
    });

    it('buildProfileMenuActionTarget should map menu ids to panels', 0, () => {
      expect(buildProfileMenuActionTarget(1).panel).assertEqual('weekly');
      expect(buildProfileMenuActionTarget(2).panel).assertEqual('goal');
      expect(buildProfileMenuActionTarget(3).panel).assertEqual('security');
      expect(buildProfileMenuActionTarget(9).panel).assertEqual('feedback');
    });

    it('buildProfileQuickTagActionTarget should map visible quick tags to actions', 0, () => {
      let goal = buildProfileQuickTagActionTarget('goal');
      let steps = buildProfileQuickTagActionTarget('steps');
      let meal = buildProfileQuickTagActionTarget('meal');
      let exercise = buildProfileQuickTagActionTarget('exercise');
      let other = buildProfileQuickTagActionTarget('unknown');

      expect(goal.type).assertEqual('panel');
      expect(goal.panel).assertEqual('goal');
      expect(steps.type).assertEqual('steps');
      expect(meal.type).assertEqual('meal');
      expect(exercise.type).assertEqual('exercise');
      expect(other.type).assertEqual('none');
      expect(other.panel).assertEqual('none');
    });

    it('buildProfileSettingsSaveOutcome should block blank input and keep writeback rules', 0, () => {
      let invalid = buildProfileSettingsSaveOutcome('', 'keep going');
      let ok = buildProfileSettingsSaveOutcome('Xiao Ming', 'keep going');

      expect(invalid.ok).assertFalse();
      expect(invalid.message).assertEqual('\u6635\u79f0\u548c\u4e2a\u6027\u7b7e\u540d\u90fd\u9700\u8981\u586b\u5199');
      expect(ok.ok).assertTrue();
      expect(ok.name).assertEqual('Xiao Ming');
      expect(ok.signature).assertEqual('keep going');
      expect(ok.successMessage).assertEqual('\u4e2a\u4eba\u4fe1\u606f\u5df2\u4fdd\u5b58');
      expect(ok.persistAppState).assertTrue();
      expect(ok.writebackProfileUser).assertTrue();
    });

    it('buildProfileGoalSaveOutcome should build signature and success message', 0, () => {
      let invalid = buildProfileGoalSaveOutcome('cut 4kg', '', '21:00');
      let ok = buildProfileGoalSaveOutcome('cut 4kg', '0.3', '21:00');

      expect(invalid.ok).assertFalse();
      expect(invalid.message).assertEqual('\u8bf7\u628a\u76ee\u6807\u4fe1\u606f\u586b\u5199\u5b8c\u6574');
      expect(ok.ok).assertTrue();
      expect(ok.goalText).assertEqual('cut 4kg');
      expect(ok.signature).assertEqual('\u672c\u5468\u76ee\u6807\uff1a\u6bcf\u5468\u7a33\u5b9a\u8fdb\u5c55 0.3kg\uff0c21:00 \u63d0\u9192\u56de\u770b');
      expect(ok.successMessage).assertEqual('\u76ee\u6807\u8bbe\u5b9a\u5df2\u66f4\u65b0');
      expect(ok.persistAppState).assertTrue();
      expect(ok.writebackProfileUser).assertTrue();
    });

    it('buildProfilePasswordSaveOutcome should clear drafts after success', 0, () => {
      let invalid = buildProfilePasswordSaveOutcome('', '123456', '123456');
      let mismatch = buildProfilePasswordSaveOutcome('111111', '123456', '654321');
      let ok = buildProfilePasswordSaveOutcome('111111', '123456', '123456');

      expect(invalid.ok).assertFalse();
      expect(invalid.message).assertEqual('\u8bf7\u628a\u5bc6\u7801\u4fe1\u606f\u586b\u5199\u5b8c\u6574');
      expect(mismatch.ok).assertFalse();
      expect(mismatch.message).assertEqual('\u4e24\u6b21\u8f93\u5165\u7684\u65b0\u5bc6\u7801\u4e0d\u4e00\u81f4');
      expect(ok.ok).assertTrue();
      expect(ok.currentPassword).assertEqual('111111');
      expect(ok.nextPassword).assertEqual('123456');
      expect(ok.clearDrafts).assertTrue();
      expect(ok.persistAppState).assertTrue();
      expect(ok.defaultSuccessMessage).assertEqual('\u5bc6\u7801\u4fee\u6539\u6210\u529f');
    });

    it('buildRefreshBenefitStatusMessage should reward points and message', 0, () => {
      let state = buildRefreshBenefitStatusMessage(7);

      expect(state.pointsDelta).assertEqual(5);
      expect(state.message).assertEqual('\u6743\u76ca\u72b6\u6001\u5df2\u5237\u65b0\uff0c\u5df2\u5956\u52b1 5 \u79ef\u5206');
    });

    it('buildOpenSystemNotificationSettingsMessage should use success and fallback copy', 0, () => {
      let enabled = buildOpenSystemNotificationSettingsMessage(true);
      let disabled = buildOpenSystemNotificationSettingsMessage(false);

      expect(enabled).assertEqual('\u7cfb\u7edf\u901a\u77e5\u5df2\u53ef\u7528\uff0c\u63d0\u9192\u4f1a\u5728\u4e0b\u6b21\u540c\u6b65\u540e\u751f\u6548');
      expect(disabled).assertEqual('\u7cfb\u7edf\u901a\u77e5\u4ecd\u5904\u4e8e\u5173\u95ed\u72b6\u6001\uff0c\u8bf7\u5728\u7cfb\u7edf\u8bbe\u7f6e\u4e2d\u5f00\u542f');
    });
  });
}
