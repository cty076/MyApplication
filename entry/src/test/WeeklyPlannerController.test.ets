import { describe, it, expect } from '@ohos/hypium';
import { HealthPromptContext } from '../main/ets/models/AiPromptBuilders';
import {
  WeeklyPlannerState,
  buildWeeklyPlannerState,
  buildWeeklyPlannerQuestion,
  weeklyPlannerConfidenceLabel
} from '../main/ets/models/WeeklyPlannerController';

export default function weeklyPlannerControllerTest() {
  describe('weeklyPlannerControllerTest', () => {
    it('buildWeeklyPlannerState should calculate high confidence when weekly inputs are complete', 0, () => {
      let state: WeeklyPlannerState = buildWeeklyPlannerState(sampleContext(), '0.3', '21:00');

      expect(state.confidenceScore).assertEqual(100);
      expect(state.confidenceLabel).assertEqual('\u9ad8');
      expect(state.summary).assertContain('\u6bcf\u5468\u76ee\u6807 0.3kg');
      expect(state.targetWeeklyChangeKg).assertEqual(0.3);
      expect(state.reminderTime).assertEqual('21:00');
    });

    it('buildWeeklyPlannerState should trim reminder time before storing it', 0, () => {
      let state: WeeklyPlannerState = buildWeeklyPlannerState(sampleContext(), '0.3', ' 21:00 ');

      expect(state.confidenceScore).assertEqual(100);
      expect(state.reminderTime).assertEqual('21:00');
      expect(state.summary).assertContain('21:00');
    });

    it('buildWeeklyPlannerState should lower confidence when reminder or target is missing', 0, () => {
      let state: WeeklyPlannerState = buildWeeklyPlannerState(sampleContext(), '', '');

      expect(state.confidenceScore).assertEqual(60);
      expect(state.confidenceLabel).assertEqual('\u4e2d');
      expect(state.targetWeeklyChangeKg).assertEqual(0);
      expect(state.reminderTime).assertEqual('');
      expect(state.summary).assertContain('\u6bcf\u5468\u76ee\u6807\u5f85\u5b8c\u5584');
    });

    it('buildWeeklyPlannerState should treat invalid weekly target text as incomplete input', 0, () => {
      let state: WeeklyPlannerState = buildWeeklyPlannerState(sampleContext(), 'abc', '20:30');

      expect(state.targetWeeklyChangeKg).assertEqual(0);
      expect(state.confidenceScore).assertEqual(80);
      expect(state.confidenceLabel).assertEqual('\u9ad8');
      expect(state.summary).assertContain('\u6bcf\u5468\u76ee\u6807\u5f85\u5b8c\u5584');
    });

    it('buildWeeklyPlannerQuestion should append planner summary and confidence to the weekly report prompt', 0, () => {
      let plannerState: WeeklyPlannerState = buildWeeklyPlannerState(sampleContext(), '0.4', '20:30');
      let question: string = buildWeeklyPlannerQuestion(plannerState);

      expect(question).assertContain('\u505a\u5f97\u597d\u7684\u5730\u65b9');
      expect(question).assertContain('\u5468\u8ba1\u5212\u72b6\u6001\uff1a');
      expect(question).assertContain('\u6bcf\u5468\u76ee\u6807 0.4kg');
      expect(question).assertContain('\u5468\u8ba1\u5212\u7f6e\u4fe1\u5ea6\uff1a100\u5206\uff08\u9ad8\uff09');
    });

    it('weeklyPlannerConfidenceLabel should map score-band edges to readable text', 0, () => {
      expect(weeklyPlannerConfidenceLabel(80)).assertEqual('\u9ad8');
      expect(weeklyPlannerConfidenceLabel(79)).assertEqual('\u4e2d');
      expect(weeklyPlannerConfidenceLabel(50)).assertEqual('\u4e2d');
      expect(weeklyPlannerConfidenceLabel(49)).assertEqual('\u4f4e');
      expect(weeklyPlannerConfidenceLabel(40)).assertEqual('\u4f4e');
    });
  });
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
      calorieText: '\u4eca\u65e5\u8fd8\u53ef\u7075\u6d3b\u5b89\u6392',
      exerciseText: '\u8865\u4e00\u6b21 20 \u5206\u949f\u8f7b\u8fd0\u52a8',
      paceText: '\u8282\u594f\u6b63\u5e38'
    },
    reminders: [
      {
        type: 'water',
        title: '\u996e\u6c34\u8fdb\u5ea6\u504f\u4f4e',
        message: '\u8fd8\u9700\u8865\u6c34',
        tint: '#32C5F4',
        bgColor: '#E9F9FF'
      }
    ],
    achievementSummary: {
      points: 22,
      lines: ['\u8fde\u7eed\u6253\u5361 +12', '\u5b8c\u6210\u8fd0\u52a8 +10']
    }
  };
}
