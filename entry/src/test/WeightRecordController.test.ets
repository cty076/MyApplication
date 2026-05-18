import { describe, it, expect } from '@ohos/hypium';
import { WeightRecordItem } from '../main/ets/models/AppState';
import { adjustWeightDraft, isWeightDraftValid, recalculateWeekLoss, saveWeightInput, switchWeightUnit, updateWeightDraftFromDisplay, weightDisplayMax, weightDisplayMin, weightDisplayStep, weightDraftDisplayValue } from '../main/ets/models/WeightRecordController';

export default function weightRecordControllerTest() {
  describe('weightRecordControllerTest', () => {
    it('weight draft helpers should keep unit conversion stable', 0, () => {
      expect(isWeightDraftValid('61.90')).assertTrue();
      expect(isWeightDraftValid('61.901')).assertFalse();
      expect(switchWeightUnit('61.90', 'kg', 'jin', 61.9).weightDraft).assertEqual('123.80');
      expect(switchWeightUnit('123.80', 'jin', 'kg', 61.9).weightDraft).assertEqual('61.90');
      expect(adjustWeightDraft('61.90', 'kg', 61.9, 0.1)).assertEqual('62.00');
      expect(weightDraftDisplayValue('', 'jin', 61.9)).assertEqual(123.8);
      expect(weightDisplayMin('kg')).assertEqual(30);
      expect(weightDisplayMax('jin')).assertEqual(300);
      expect(weightDisplayStep('jin')).assertEqual(0.2);
      expect(updateWeightDraftFromDisplay(61.9)).assertEqual('61.90');
    });

    it('saveWeightInput should update records and week loss', 0, () => {
      let records: WeightRecordItem[] = [
        {
          id: 1,
          value: 62.00,
          time: '08:00',
          dayKey: '2026-05-05'
        }
      ];
      let result = saveWeightInput('61.90', 'kg', 62.0, '14:59', '2026-05-09', records, ['2026-05-05', '2026-05-06', '2026-05-07', '2026-05-08', '2026-05-09', '2026-05-10', '2026-05-11']);

      expect(result.error).assertEqual('');
      expect(result.weight).assertEqual(61.9);
      expect(result.weightUpdateTime).assertEqual('14:59');
      expect(result.onboardingCurrentWeight).assertEqual('61.9');
      expect(result.weightRecords.length).assertEqual(2);
      expect(result.weekLoss).assertEqual(0.1);
    });

    it('saveWeightInput should reject invalid input', 0, () => {
      let result = saveWeightInput('', 'kg', 61.9, '14:59', '2026-05-09', [], ['2026-05-05', '2026-05-06', '2026-05-07', '2026-05-08', '2026-05-09', '2026-05-10', '2026-05-11']);

      expect(result.error).assertEqual('请输入有效的体重数值');
      expect(result.weight).assertEqual(61.9);
      expect(result.weightRecords.length).assertEqual(0);
    });

    it('recalculateWeekLoss should follow the first record in the current week', 0, () => {
      let records: WeightRecordItem[] = [
        {
          id: 1,
          value: 63.00,
          time: '08:00',
          dayKey: '2026-05-06'
        },
        {
          id: 2,
          value: 62.40,
          time: '08:00',
          dayKey: '2026-05-08'
        }
      ];

      expect(recalculateWeekLoss(records, 62.2, ['2026-05-05', '2026-05-06', '2026-05-07', '2026-05-08', '2026-05-09', '2026-05-10', '2026-05-11'])).assertEqual(0.8);
    });
  });
}
