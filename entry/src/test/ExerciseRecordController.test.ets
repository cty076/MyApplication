import { describe, it, expect } from '@ohos/hypium';
import { ExerciseRecordItem } from '../main/ets/models/AppState';
import { ExercisePresetItem } from '../main/ets/models/IndexModels';
import {
  ExercisePanelState,
  ExerciseSelectionDisplay,
  ExerciseSelectionResult,
  appendExerciseRecord,
  buildExerciseHistoryState,
  buildExerciseSheetClosedState,
  buildExerciseSheetOpenedState,
  buildSelectedExerciseDisplay,
  currentDayExerciseCalories,
  removeExerciseRecord,
  saveExerciseSelection
} from '../main/ets/models/ExerciseRecordController';

export default function exerciseRecordControllerTest() {
  describe('exerciseRecordControllerTest', () => {
    it('saveExerciseSelection should close when nothing is selected', 0, () => {
      let result: ExerciseSelectionResult = saveExerciseSelection(-1, '', samplePresets(), '20:30', '2026-05-09', []);

      expect(result.saved).assertFalse();
      expect(result.records.length).assertEqual(0);
      expect(result.todayCalories).assertEqual(0);
    });

    it('saveExerciseSelection should append a record with computed calories', 0, () => {
      let result: ExerciseSelectionResult = saveExerciseSelection(1, '30', samplePresets(), '20:30', '2026-05-09', []);

      expect(result.saved).assertTrue();
      expect(result.records.length).assertEqual(1);
      expect(result.records[0].name).assertEqual('快走');
      expect(result.records[0].duration).assertEqual(30);
      expect(result.records[0].calories).assertEqual(167);
      expect(result.todayCalories).assertEqual(167);
    });

    it('appendExerciseRecord and removeExerciseRecord should keep current-day calories in sync', 0, () => {
      let existing: ExerciseRecordItem = {
        id: 1,
        name: '拉伸',
        calories: 80,
        duration: 20,
        category: '拉伸',
        time: '07:00',
        dayKey: '2026-05-09'
      };
      let nextRecord: ExerciseRecordItem = {
        id: 2,
        name: '快走',
        calories: 167,
        duration: 30,
        category: '热门',
        time: '20:30',
        dayKey: '2026-05-09'
      };

      let appended: ExerciseSelectionResult = appendExerciseRecord(nextRecord, [existing], '2026-05-09');
      let removed: ExerciseSelectionResult = removeExerciseRecord(2, appended.records, '2026-05-09');

      expect(appended.todayCalories).assertEqual(247);
      expect(removed.records.length).assertEqual(1);
      expect(removed.todayCalories).assertEqual(80);
    });

    it('currentDayExerciseCalories should ignore records from other days', 0, () => {
      let records: ExerciseRecordItem[] = [
        {
          id: 1,
          name: '快走',
          calories: 167,
          duration: 30,
          category: '热门',
          time: '20:30',
          dayKey: '2026-05-09'
        },
        {
          id: 2,
          name: '跑步',
          calories: 220,
          duration: 20,
          category: '跑步',
          time: '20:30',
          dayKey: '2026-05-08'
        }
      ];

      expect(currentDayExerciseCalories(records, '2026-05-09')).assertEqual(167);
    });

    it('exercise panel helpers should open and close with clean draft state', 0, () => {
      let opened: ExercisePanelState = buildExerciseSheetOpenedState('21:00');
      let closed: ExercisePanelState = buildExerciseSheetClosedState();
      let history: ExercisePanelState = buildExerciseHistoryState(true);

      expect(opened.activeExerciseCategory).assertEqual('热门');
      expect(opened.exerciseSheetTime).assertEqual('21:00');
      expect(opened.isExerciseSheetOpen).assertTrue();
      expect(closed.selectedExerciseId).assertEqual(-1);
      expect(closed.exerciseDurationDraft).assertEqual('');
      expect(closed.isExerciseSheetOpen).assertFalse();
      expect(history.isExerciseHistoryOpen).assertTrue();
    });

    it('buildSelectedExerciseDisplay should summarize selected preset', 0, () => {
      let display: ExerciseSelectionDisplay = buildSelectedExerciseDisplay(samplePresets(), 1, '30');

      expect(display.duration).assertEqual(30);
      expect(display.calories).assertEqual(167);
      expect(display.summary).assertContain('快走');
      expect(display.summary).assertContain('30分钟');
    });

    it('buildSelectedExerciseDisplay should use the recent matching duration when draft is empty', 0, () => {
      let display: ExerciseSelectionDisplay = buildSelectedExerciseDisplay(samplePresets(), 1, '', sampleRecords());

      expect(display.duration).assertEqual(20);
      expect(display.calories).assertEqual(111);
      expect(display.summary).assertContain('快走');
      expect(display.summary).assertContain('20分钟');
    });

    it('saveExerciseSelection should use the recent matching duration when draft is empty', 0, () => {
      let result: ExerciseSelectionResult = saveExerciseSelection(1, '', samplePresets(), '21:10', '2026-05-09', sampleRecords());

      expect(result.saved).assertTrue();
      expect(result.records.length).assertEqual(3);
      expect(result.records[0].name).assertEqual('快走');
      expect(result.records[0].duration).assertEqual(20);
      expect(result.records[0].calories).assertEqual(111);
      expect(result.todayCalories).assertEqual(201);
    });

    it('saveExerciseSelection should use the preset duration when draft is empty and no history matches', 0, () => {
      let result: ExerciseSelectionResult = saveExerciseSelection(1, '', samplePresets(), '21:10', '2026-05-09', []);

      expect(result.saved).assertTrue();
      expect(result.records.length).assertEqual(1);
      expect(result.records[0].duration).assertEqual(45);
      expect(result.records[0].calories).assertEqual(250);
      expect(result.todayCalories).assertEqual(250);
    });

    it('buildSelectedExerciseDisplay should return empty summary when nothing is selected', 0, () => {
      let display: ExerciseSelectionDisplay = buildSelectedExerciseDisplay(samplePresets(), -1, '');

      expect(display.duration).assertEqual(0);
      expect(display.calories).assertEqual(0);
      expect(display.summary).assertEqual('');
    });
  });
}

function samplePresets(): ExercisePresetItem[] {
  return [
    {
      id: 1,
      category: '热门',
      name: '快走',
      calories: 250,
      duration: 45,
      glyph: '走',
      bgColor: '#EEF4FF'
    },
    {
      id: 2,
      category: '拉伸',
      name: '拉伸',
      calories: 120,
      duration: 30,
      glyph: '伸',
      bgColor: '#E8FCF8'
    }
  ];
}

function sampleRecords(): ExerciseRecordItem[] {
  return [
    {
      id: 10,
      name: '快走',
      calories: 111,
      duration: 20,
      category: '热门',
      time: '19:30',
      dayKey: '2026-05-08'
    },
    {
      id: 11,
      name: '拉伸',
      calories: 90,
      duration: 25,
      category: '拉伸',
      time: '08:10',
      dayKey: '2026-05-09'
    }
  ];
}
