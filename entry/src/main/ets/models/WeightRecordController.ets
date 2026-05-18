import { WeightRecordItem } from './AppState';
import { clampWeightKg, displayWeightDraft, weightDraftToKg } from './WeightPlan';
import { calculateWeekLoss, firstWeightForDay, upsertWeightRecordKeepingBaseline } from './FeatureInsights';

export interface WeightRecordSaveResult {
  weight: number;
  weightUpdateTime: string;
  onboardingCurrentWeight: string;
  weightRecords: WeightRecordItem[];
  weekLoss: number;
  error: string;
}

export interface WeightUnitSwitchResult {
  weightDraft: string;
}

export function isWeightDraftValid(value: string): boolean {
  return /^\d*\.?\d{0,2}$/.test(value);
}

export function switchWeightUnit(currentDraft: string, fromUnit: 'kg' | 'jin', toUnit: 'kg' | 'jin',
  fallbackWeightKg: number): WeightUnitSwitchResult {
  if (fromUnit === toUnit) {
    let unchanged: WeightUnitSwitchResult = {
      weightDraft: currentDraft
    };
    return unchanged;
  }
  let converted: WeightUnitSwitchResult = {
    weightDraft: displayWeightDraft(weightDraftToKg(currentDraft, fromUnit, fallbackWeightKg), toUnit)
  };
  return converted;
}

export function adjustWeightDraft(currentDraft: string, unit: 'kg' | 'jin', fallbackWeightKg: number, deltaKg: number): string {
  return displayWeightDraft(clampWeightKg(weightDraftToKg(currentDraft, unit, fallbackWeightKg) + deltaKg), unit);
}

export function weightDraftDisplayValue(currentDraft: string, unit: 'kg' | 'jin', fallbackWeightKg: number): number {
  let parsed: number = Number(currentDraft);
  if (Number.isNaN(parsed) || parsed <= 0) {
    return unit === 'jin' ? fallbackWeightKg * 2 : fallbackWeightKg;
  }
  return parsed;
}

export function weightDisplayMin(unit: 'kg' | 'jin'): number {
  return unit === 'jin' ? 60 : 30;
}

export function weightDisplayMax(unit: 'kg' | 'jin'): number {
  return unit === 'jin' ? 300 : 150;
}

export function weightDisplayStep(unit: 'kg' | 'jin'): number {
  return unit === 'jin' ? 0.2 : 0.1;
}

export function updateWeightDraftFromDisplay(value: number): string {
  return value.toFixed(2);
}

export function saveWeightInput(draft: string, unit: 'kg' | 'jin', currentWeight: number, time: string, dayKey: string,
  records: WeightRecordItem[], weekDayKeys: string[]): WeightRecordSaveResult {
  let parsed: number = Number(draft);
  if (Number.isNaN(parsed) || parsed <= 0) {
    return {
      weight: currentWeight,
      weightUpdateTime: time,
      onboardingCurrentWeight: currentWeight.toFixed(1),
      weightRecords: records,
      weekLoss: recalculateWeekLoss(records, currentWeight, weekDayKeys),
      error: '\u8bf7\u8f93\u5165\u6709\u6548\u7684\u4f53\u91cd\u6570\u503c'
    };
  }

  let nextWeight: number = clampWeightKg(weightDraftToKg(draft, unit, currentWeight));
  let nextRecord: WeightRecordItem = createWeightRecord(nextWeight, time, dayKey);
  let nextRecords: WeightRecordItem[] = upsertWeightRecordKeepingBaseline(records, nextRecord);
  return {
    weight: nextWeight,
    weightUpdateTime: time,
    onboardingCurrentWeight: nextWeight.toFixed(1),
    weightRecords: nextRecords,
    weekLoss: recalculateWeekLoss(nextRecords, nextWeight, weekDayKeys),
    error: ''
  };
}

export function recalculateWeekLoss(records: WeightRecordItem[], currentWeight: number, weekDayKeys: string[]): number {
  let nextWeekLoss: number = calculateWeekLoss(records, currentWeight, weekDayKeys);
  if (nextWeekLoss !== 0) {
    return nextWeekLoss;
  }
  return Number((weekStartWeight(records, currentWeight, weekDayKeys) - currentWeight).toFixed(2));
}

function weekStartWeight(records: WeightRecordItem[], currentWeight: number, weekDayKeys: string[]): number {
  for (let index = 0; index < weekDayKeys.length; index++) {
    let startWeight: number = firstWeightForDay(records, weekDayKeys[index]);
    if (startWeight > 0) {
      return startWeight;
    }
  }
  return currentWeight;
}

function createWeightRecord(value: number, time: string, dayKey: string): WeightRecordItem {
  return {
    id: Date.now(),
    value: Number(value.toFixed(2)),
    time: time,
    dayKey: dayKey
  };
}
