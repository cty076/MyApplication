import { WaterRecordItem } from './AppState';
import { buildWaterCardDisplayStateFromTotal, WaterCardDisplayState } from './WaterDisplay';

export interface WaterRecordSaveResult {
  records: WaterRecordItem[];
  water: number;
  cardState: WaterCardDisplayState;
  error: string;
  awardedPoints: number;
}

export function appendWaterDraft(currentDraft: string, value: string): string {
  let nextDraft: string = currentDraft;
  if (nextDraft === '0') {
    nextDraft = '';
  }
  nextDraft += value;
  if (nextDraft.length > 4) {
    return currentDraft;
  }
  let numericValue: number = Number(nextDraft);
  if (Number.isNaN(numericValue) || numericValue > 3000) {
    return currentDraft;
  }
  return nextDraft;
}

export function removeWaterDraftDigit(currentDraft: string): string {
  if (currentDraft.length === 0) {
    return '';
  }
  return currentDraft.substring(0, currentDraft.length - 1);
}

export function clearWaterDraft(): string {
  return '';
}

export function saveWaterIntake(draft: string, drinkName: string, time: string, dayKey: string, currentWater: number,
  records: WaterRecordItem[], goalMl: number): WaterRecordSaveResult {
  let amount: number = Number(draft);
  if (Number.isNaN(amount) || amount <= 0) {
    return {
      records: records,
      water: currentWater,
      cardState: buildWaterCardDisplayStateFromTotal(Math.max(0, currentWater), goalMl, latestWaterRecordForDisplay(records, dayKey, currentWater)),
      error: '\u8bf7\u8f93\u5165\u6709\u6548\u7684\u6beb\u5347\u6570',
      awardedPoints: 0
    };
  }

  let nextRecord: WaterRecordItem = {
    id: Date.now(),
    amount: amount,
    drinkName: drinkName,
    time: time,
    dayKey: dayKey
  };
  let nextRecords: WaterRecordItem[] = [nextRecord, ...records];
  let nextWater: number = Math.max(0, currentWater + amount);
  let awardedPoints: number = currentWater < goalMl && nextWater >= goalMl ? 10 : 0;
  let cardState: WaterCardDisplayState = buildWaterCardDisplayStateFromTotal(nextWater, goalMl,
    latestWaterRecordForDisplay(nextRecords, dayKey, nextWater));
  return {
    records: nextRecords,
    water: nextWater,
    cardState: cardState,
    error: '',
    awardedPoints: awardedPoints
  };
}

function latestWaterRecordForDisplay(records: WaterRecordItem[], dayKey: string, total: number): WaterRecordItem | null {
  for (let index = 0; index < records.length; index++) {
    if (records[index].dayKey === dayKey) {
      return records[index];
    }
  }
  if (total > 0 && records.length > 0) {
    return records[0];
  }
  return null;
}
