import { describe, it, expect } from '@ohos/hypium';
import {
  buildDailyCoachState,
  DailyCoachState,
  DailyCoachTask
} from '../main/ets/models/DailyCoachController';

export default function dailyCoachControllerTest() {
  describe('dailyCoachControllerTest', () => {
    it('buildDailyCoachState should prioritize the least complete missing record', 0, () => {
      let state: DailyCoachState = buildDailyCoachState({
        recordedMealTypeCount: 2,
        water: 400,
        waterGoal: 2000,
        exerciseCalories: 60,
        hasWeightToday: false
      });

      expect(state.headline).assertContain('先补饮水');
      expect(state.focusTask.id).assertEqual('water');
      expect(state.focusTask.progressPercent).assertEqual(20);
      expect(state.focusTask.remainingText).assertEqual('还差 1600ml');
      expect(state.tasks.length).assertEqual(3);
      expect(state.tasks[0].id).assertEqual('exercise');
      expect(state.tasks[1].id).assertEqual('weight');
      expect(state.tasks[2].id).assertEqual('meal');
    });

    it('buildDailyCoachState should rank weight first when core intake is complete', 0, () => {
      let state: DailyCoachState = buildDailyCoachState({
        recordedMealTypeCount: 3,
        water: 2100,
        waterGoal: 2000,
        exerciseCalories: 220,
        hasWeightToday: false
      });

      expect(state.focusTask.id).assertEqual('weight');
      expect(state.focusTask.actionText).assertEqual('去记录');
      expect(state.focusTask.completed).assertFalse();
      expect(state.tasks.length).assertEqual(0);
    });

    it('buildDailyCoachState should return a completed state when no gap remains', 0, () => {
      let state: DailyCoachState = buildDailyCoachState({
        recordedMealTypeCount: 3,
        water: 2100,
        waterGoal: 2000,
        exerciseCalories: 220,
        hasWeightToday: true
      });

      expect(state.focusTask.id).assertEqual('complete');
      expect(state.focusTask.completed).assertTrue();
      expect(state.focusTask.progressPercent).assertEqual(100);
      expect(state.focusTask.actionText).assertEqual('保持节奏');
      expect(state.tasks.length).assertEqual(0);
    });

    it('buildDailyCoachState should keep secondary tasks ordered by urgency after the focus item', 0, () => {
      let state: DailyCoachState = buildDailyCoachState({
        recordedMealTypeCount: 1,
        water: 1800,
        waterGoal: 2000,
        exerciseCalories: 0,
        hasWeightToday: false
      });

      let focus: DailyCoachTask = state.focusTask;
      expect(focus.id).assertEqual('exercise');
      expect(state.tasks.length).assertEqual(3);
      expect(state.tasks[0].id).assertEqual('weight');
      expect(state.tasks[1].id).assertEqual('meal');
      expect(state.tasks[2].id).assertEqual('water');
    });
  });
}
