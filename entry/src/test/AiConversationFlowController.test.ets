import { describe, it, expect } from '@ohos/hypium';
import { ChatMessage, WeeklyReportRecord } from '../main/ets/models/AppState';
import {
  AiConversationFlowState,
  AiConversationSendState,
  AiConversationSubmitState,
  buildAiConversationErrorWriteback,
  buildAiConversationFlowState,
  buildAiConversationReplyWriteback,
  buildWeeklyReportFlowWriteback,
  buildWeeklyReportWritebackForFlow,
  clearAiConversationState,
  createPendingQuestionFlowState,
  sendCurrentMessageState,
  sendSuggestedQuestionState
} from '../main/ets/models/AiConversationFlowController';
import { WeeklyPlannerState } from '../main/ets/models/WeeklyPlannerController';
import { HealthPromptContext } from '../main/ets/models/AiPromptBuilders';

export default function aiConversationFlowControllerTest() {
  describe('aiConversationFlowControllerTest', () => {
    it('sendSuggestedQuestionState should keep typed text while requesting and clear it otherwise', 0, () => {
      let requestingState: AiConversationSendState = sendSuggestedQuestionState({
        label: '  plan dinner  ',
        isRequesting: true,
        chatInput: 'old value'
      });
      let idleState: AiConversationSendState = sendSuggestedQuestionState({
        label: '  plan dinner  ',
        isRequesting: false,
        chatInput: 'old value'
      });

      expect(requestingState.chatInput).assertEqual('plan dinner');
      expect(requestingState.shouldSubmit).assertFalse();
      expect(idleState.chatInput).assertEqual('');
      expect(idleState.shouldSubmit).assertTrue();
      expect(idleState.content).assertEqual('plan dinner');
    });

    it('sendCurrentMessageState should ignore empty text and clear it when sending', 0, () => {
      let blankState: AiConversationSendState = sendCurrentMessageState({
        chatInput: '   ',
        isRequesting: false
      });
      let readyState: AiConversationSendState = sendCurrentMessageState({
        chatInput: '  lunch ideas  ',
        isRequesting: false
      });

      expect(blankState.shouldSubmit).assertFalse();
      expect(blankState.content).assertEqual('');
      expect(readyState.shouldSubmit).assertTrue();
      expect(readyState.chatInput).assertEqual('');
      expect(readyState.content).assertEqual('lunch ideas');
    });

    it('clearAiConversationState should reset drafts and replace the first message id', 0, () => {
      let state = clearAiConversationState(sampleMessages(), 'chat draft', 'ask draft', 123);

      expect(state.chatInput).assertEqual('');
      expect(state.askInput).assertEqual('');
      expect(state.messages.length).assertEqual(1);
      expect(state.messages[0].id).assertEqual(123);
    });

    it('createPendingQuestionFlowState should append user and thinking messages', 0, () => {
      let state: AiConversationSubmitState = createPendingQuestionFlowState(sampleMessages(), 'today dinner', 9);

      expect(state.stableMessages.length).assertEqual(1);
      expect(state.userMessage.id).assertEqual(9);
      expect(state.thinkingMessage.id).assertEqual(10);
      expect(state.messages.length).assertEqual(3);
      expect(state.messages[2].isThinking).assertTrue();
    });

    it('buildAiConversationErrorWriteback should append failure text without touching profile action message', 0, () => {
      let writeback = buildAiConversationErrorWriteback(sampleMessages(), 7, 'DeepSeek failed: timeout.', 11);

      expect(writeback.profileActionMessage).assertEqual('');
      expect(writeback.messages.length).assertEqual(2);
      expect(writeback.messages[1].content).assertEqual('DeepSeek failed: timeout.');
      expect(writeback.messages[1].id).assertEqual(11);
    });

    it('buildAiConversationReplyWriteback should append assistant reply without touching profile action message', 0, () => {
      let writeback = buildAiConversationReplyWriteback(sampleMessages(), 7, 'DeepSeek reply.', 11);

      expect(writeback.profileActionMessage).assertEqual('');
      expect(writeback.messages.length).assertEqual(2);
      expect(writeback.messages[1].content).assertEqual('DeepSeek reply.');
      expect(writeback.messages[1].id).assertEqual(11);
    });

    it('buildWeeklyReportWritebackForFlow should append weekly report result without touching profile action message', 0, () => {
      let writeback = buildWeeklyReportWritebackForFlow({
        history: sampleWeeklyReports(),
        messages: sampleMessages(),
        state: samplePlannerState(),
        reply: 'weekly state is stable',
        createdAt: '2026-05-14 20:00',
        reportId: 12,
        assistantMessageId: 13
      });

      expect(writeback.profileActionMessage).assertEqual('');
      expect(writeback.weeklyReports.length).assertEqual(2);
      expect(writeback.weeklyReports[0].reply).assertEqual('weekly state is stable');
      expect(writeback.messages.length).assertEqual(2);
      expect(writeback.messages[1].content).assertEqual('weekly state is stable');
    });

    it('buildWeeklyReportFlowWriteback should keep weekly report history unchanged on failure', 0, () => {
      let writeback = buildWeeklyReportFlowWriteback({
        history: sampleWeeklyReports(),
        messages: sampleMessages(),
        state: samplePlannerState(),
        reply: '',
        createdAt: '2026-05-14 20:00',
        reportId: 12,
        assistantMessageId: 13,
        errorMessage: 'backend timeout, please try again'
      });

      expect(writeback.profileActionMessage).assertEqual('');
      expect(writeback.weeklyReports.length).assertEqual(1);
      expect(writeback.weeklyReports[0].reply).assertEqual('last weekly report');
      expect(writeback.messages[1].content).assertContain('周报生成失败');
    });

    it('buildAiConversationFlowState should keep profile action message untouched on weekly report writeback', 0, () => {
      let state: AiConversationFlowState = buildAiConversationFlowState({
        profileActionMessage: 'existing banner',
        weeklyReports: sampleWeeklyReports(),
        weeklyReportWriteback: buildWeeklyReportWritebackForFlow({
          history: sampleWeeklyReports(),
          messages: sampleMessages(),
          state: samplePlannerState(),
          reply: 'weekly state is stable',
          createdAt: '2026-05-14 20:00',
          reportId: 12,
          assistantMessageId: 13
        })
      });

      expect(state.profileActionMessage).assertEqual('existing banner');
      expect(state.weeklyReports.length).assertEqual(2);
    });
  });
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

function sampleWeeklyReports(): WeeklyReportRecord[] {
  return [
    {
      id: 1,
      createdAt: '2026-05-13 20:00',
      summary: 'previous summary',
      confidenceScore: 80,
      confidenceLabel: 'high',
      reply: 'last weekly report'
    }
  ];
}

function samplePlannerState(): WeeklyPlannerState {
  return {
    context: sampleContext(),
    targetWeeklyChangeKg: 0.3,
    reminderTime: '21:00',
    confidenceScore: 80,
    confidenceLabel: 'high',
    summary: 'weekly target 0.3kg, 21:00 reminder, confidence high'
  };
}

function sampleContext(): HealthPromptContext {
  return {
    weight: 61.2,
    calories: 1420,
    water: 900,
    steps: 6200,
    streakDays: 6,
    weekLoss: 0.4,
    exerciseCalories: 160,
    goalAdjustment: {
      calorieText: 'flexible today',
      exerciseText: 'add 20 min light exercise',
      paceText: 'steady pace'
    },
    reminders: [],
    achievementSummary: {
      points: 22,
      lines: ['check in streak +12']
    }
  };
}
