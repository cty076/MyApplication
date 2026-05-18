import { describe, it, expect } from '@ohos/hypium';
import { ChatMessage, WeeklyReportRecord } from '../main/ets/models/AppState';
import { WeeklyPlannerState, appendWeeklyReportRecord, buildWeeklyReportWriteback } from '../main/ets/models/WeeklyPlannerController';
import { HealthPromptContext } from '../main/ets/models/AiPromptBuilders';

export default function weeklyReportFlowTest() {
  describe('weeklyReportFlowTest', () => {
    it('appendWeeklyReportRecord should prepend the latest report and preserve summary and confidence', 0, () => {
      let state: WeeklyPlannerState = {
        context: sampleContext(),
        targetWeeklyChangeKg: 0.3,
        reminderTime: '21:00',
        confidenceScore: 80,
        confidenceLabel: '高',
        summary: '每周目标 0.3kg，21:00 提醒复盘，状态置信度 高'
      };

      let history: WeeklyReportRecord[] = appendWeeklyReportRecord([], state, '本周做得不错', '2026-05-11 21:00', 1);

      expect(history.length).assertEqual(1);
      expect(history[0].summary).assertEqual(state.summary);
      expect(history[0].confidenceScore).assertEqual(80);
      expect(history[0].reply).assertEqual('本周做得不错');
    });

    it('appendWeeklyReportRecord should keep only the latest 8 items', 0, () => {
      let state: WeeklyPlannerState = {
        context: sampleContext(),
        targetWeeklyChangeKg: 0.3,
        reminderTime: '21:00',
        confidenceScore: 80,
        confidenceLabel: '高',
        summary: 'summary'
      };
      let history: WeeklyReportRecord[] = [];
      for (let index = 0; index < 9; index++) {
        history = appendWeeklyReportRecord(history, state, `reply-${index}`, `2026-05-${index + 1}`, index);
      }

      expect(history.length).assertEqual(8);
      expect(history[0].reply).assertEqual('reply-8');
      expect(history[7].reply).assertEqual('reply-1');
    });

    it('buildWeeklyReportWriteback should append assistant reply without leaking profile panel error state', 0, () => {
      let writeback = buildWeeklyReportWriteback({
        history: [],
        messages: sampleMessages(),
        state: sampleState(),
        reply: '本周执行稳定，继续保持',
        createdAt: '2026-05-14 20:00',
        reportId: 9,
        assistantMessageId: 10
      });

      expect(writeback.profileActionMessage).assertEqual('');
      expect(writeback.weeklyReports.length).assertEqual(1);
      expect(writeback.messages.length).assertEqual(2);
      expect(writeback.messages[1].content).assertEqual('本周执行稳定，继续保持');
    });

    it('buildWeeklyReportWriteback should keep history unchanged on failure and still append assistant error', 0, () => {
      let history: WeeklyReportRecord[] = appendWeeklyReportRecord([], sampleState(), '上一周周报', '2026-05-13 20:00', 1);
      let writeback = buildWeeklyReportWriteback({
        history: history,
        messages: sampleMessages(),
        state: sampleState(),
        reply: '',
        createdAt: '2026-05-14 20:00',
        reportId: 2,
        assistantMessageId: 11,
        errorMessage: '请求后端超时，请稍后再试'
      });

      expect(writeback.profileActionMessage).assertEqual('');
      expect(writeback.weeklyReports.length).assertEqual(1);
      expect(writeback.weeklyReports[0].reply).assertEqual('上一周周报');
      expect(writeback.messages[1].content).assertContain('周报生成失败');
    });
  });
}

function sampleState(): WeeklyPlannerState {
  return {
    context: sampleContext(),
    targetWeeklyChangeKg: 0.3,
    reminderTime: '21:00',
    confidenceScore: 80,
    confidenceLabel: '高',
    summary: '每周目标 0.3kg，21:00 提醒复盘，状态置信度 高'
  };
}

function sampleMessages(): ChatMessage[] {
  return [
    {
      id: 1,
      role: 'assistant',
      content: '你好'
    }
  ];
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
      calorieText: '今日还可灵活安排',
      exerciseText: '补一次 20 分钟轻运动',
      paceText: '节奏正常'
    },
    reminders: [],
    achievementSummary: {
      points: 22,
      lines: ['连续打卡 +12']
    }
  };
}
