import { ExerciseRecordItem } from './AppState';
import { ExercisePresetItem } from './IndexModels';
import { exerciseCaloriesForDuration, resolvedExerciseDuration } from './ExerciseInsights';

export interface ExerciseSelectionResult {
  saved: boolean;
  records: ExerciseRecordItem[];
  todayCalories: number;
}

export interface ExercisePanelState {
  activeExerciseCategory: string;
  exerciseSearchKeyword: string;
  selectedExerciseId: number;
  exerciseDurationDraft: string;
  exerciseSheetTime: string;
  isExerciseSheetOpen: boolean;
  isExerciseHistoryOpen: boolean;
}

export interface ExerciseSelectionDisplay {
  duration: number;
  calories: number;
  summary: string;
}

export function saveExerciseSelection(selectedExerciseId: number, durationDraft: string, presets: ExercisePresetItem[],
  time: string, dayKey: string, records: ExerciseRecordItem[]): ExerciseSelectionResult {
  if (selectedExerciseId < 0) {
    return {
      saved: false,
      records: records,
      todayCalories: currentDayExerciseCalories(records, dayKey)
    };
  }

  for (let index = 0; index < presets.length; index++) {
    let item: ExercisePresetItem = presets[index];
    if (item.id === selectedExerciseId) {
      let duration: number = resolvedExerciseDuration(durationDraft, records, item);
      let calories: number = exerciseCaloriesForDuration(item, duration);
      let nextRecord: ExerciseRecordItem = {
        id: Date.now(),
        name: item.name,
        calories: calories,
        duration: duration,
        category: item.category,
        time: time,
        dayKey: dayKey
      };
      return appendExerciseRecord(nextRecord, records, dayKey);
    }
  }

  return {
    saved: false,
    records: records,
    todayCalories: currentDayExerciseCalories(records, dayKey)
  };
}

export function appendExerciseRecord(record: ExerciseRecordItem, records: ExerciseRecordItem[],
  dayKey: string): ExerciseSelectionResult {
  let nextRecords: ExerciseRecordItem[] = [record, ...records];
  return {
    saved: true,
    records: nextRecords,
    todayCalories: currentDayExerciseCalories(nextRecords, dayKey)
  };
}

export function removeExerciseRecord(recordId: number, records: ExerciseRecordItem[],
  dayKey: string): ExerciseSelectionResult {
  let nextRecords: ExerciseRecordItem[] = [];
  for (let index = 0; index < records.length; index++) {
    if (records[index].id !== recordId) {
      nextRecords.push(records[index]);
    }
  }

  return {
    saved: false,
    records: nextRecords,
    todayCalories: currentDayExerciseCalories(nextRecords, dayKey)
  };
}

export function currentDayExerciseCalories(records: ExerciseRecordItem[], dayKey: string): number {
  let total: number = 0;
  for (let index = 0; index < records.length; index++) {
    if (records[index].dayKey === dayKey) {
      total += records[index].calories;
    }
  }
  return total;
}

export function buildExerciseSheetOpenedState(time: string): ExercisePanelState {
  return {
    activeExerciseCategory: '\u70ed\u95e8',
    exerciseSearchKeyword: '',
    selectedExerciseId: -1,
    exerciseDurationDraft: '',
    exerciseSheetTime: time,
    isExerciseSheetOpen: true,
    isExerciseHistoryOpen: false
  };
}

export function buildExerciseSheetClosedState(): ExercisePanelState {
  return {
    activeExerciseCategory: '\u70ed\u95e8',
    exerciseSearchKeyword: '',
    selectedExerciseId: -1,
    exerciseDurationDraft: '',
    exerciseSheetTime: '',
    isExerciseSheetOpen: false,
    isExerciseHistoryOpen: false
  };
}

export function buildExerciseHistoryState(isOpen: boolean): ExercisePanelState {
  return {
    activeExerciseCategory: '\u70ed\u95e8',
    exerciseSearchKeyword: '',
    selectedExerciseId: -1,
    exerciseDurationDraft: '',
    exerciseSheetTime: '',
    isExerciseSheetOpen: false,
    isExerciseHistoryOpen: isOpen
  };
}

export function buildSelectedExerciseDisplay(presets: ExercisePresetItem[], selectedExerciseId: number,
  durationDraft: string, records: ExerciseRecordItem[] = []): ExerciseSelectionDisplay {
  for (let index = 0; index < presets.length; index++) {
    let item: ExercisePresetItem = presets[index];
    if (item.id === selectedExerciseId) {
      let duration: number = resolvedExerciseDuration(durationDraft, records, item);
      let calories: number = exerciseCaloriesForDuration(item, duration);
      return {
        duration: duration,
        calories: calories,
        summary: `${item.name}  ${duration}\u5206\u949f  \u9884\u8ba1\u6d88\u8017 ${calories} \u5343\u5361`
      };
    }
  }
  return {
    duration: 0,
    calories: 0,
    summary: ''
  };
}
