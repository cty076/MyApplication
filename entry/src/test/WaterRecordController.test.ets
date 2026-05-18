import { describe, it, expect } from '@ohos/hypium';
import { WaterRecordItem } from '../main/ets/models/AppState';
import { appendWaterDraft, clearWaterDraft, removeWaterDraftDigit, saveWaterIntake } from '../main/ets/models/WaterRecordController';

export default function waterRecordControllerTest() {
  describe('waterRecordControllerTest', () => {
    it('appendWaterDraft should keep numeric draft within bounds', 0, () => {
      expect(appendWaterDraft('', '3')).assertEqual('3');
      expect(appendWaterDraft('0', '8')).assertEqual('8');
      expect(appendWaterDraft('300', '1')).assertEqual('300');
    });

    it('removeWaterDraftDigit and clearWaterDraft should reset the draft', 0, () => {
      expect(removeWaterDraftDigit('350')).assertEqual('35');
      expect(clearWaterDraft()).assertEqual('');
    });

    it('saveWaterIntake should add a today record and update totals', 0, () => {
      let records: WaterRecordItem[] = [];
      let result = saveWaterIntake('350', '茶水', '13:47', '2026-05-09', 1250, records, 1500);

      expect(result.error).assertEqual('');
      expect(result.records.length).assertEqual(1);
      expect(result.records[0].amount).assertEqual(350);
      expect(result.water).assertEqual(1600);
      expect(result.awardedPoints).assertEqual(10);
      expect(result.cardState.valueText).assertEqual('1600 ml');
      expect(result.cardState.buttonText).assertEqual('再记一杯');
    });

    it('saveWaterIntake should reject invalid input without creating a record', 0, () => {
      let records: WaterRecordItem[] = [
        {
          id: 1,
          amount: 200,
          drinkName: '水',
          time: '08:00',
          dayKey: '2026-05-08'
        }
      ];
      let result = saveWaterIntake('', '水', '13:47', '2026-05-09', 1250, records, 1500);

      expect(result.error).assertEqual('请输入有效的毫升数');
      expect(result.records.length).assertEqual(1);
      expect(result.water).assertEqual(1250);
      expect(result.awardedPoints).assertEqual(0);
    });
  });
}
