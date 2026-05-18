import { describe, it, expect } from '@ohos/hypium';
import { FavoriteFoodItem, MealRecordItem } from '../main/ets/models/AppState';
import {
  AddFavoriteFoodResult,
  AdjustScannedCaloriesResult,
  FavoriteEditorState,
  MealPanelState,
  SaveFavoriteEditResult,
  AddMealRecordResult,
  AddManualFoodResult,
  AssignScannedFoodResult,
  adjustScannedCalories,
  addFavoriteFood,
  addFavoriteFoodRecord,
  addManualFoodRecord,
  assignScannedFoodToMeal,
  buildMealSheetClosedState,
  buildMealSheetOpenedState,
  mealTypeFromLabel,
  buildFavoriteEditorState,
  buildFavoriteEditorClosedState,
  appendMealRecord,
  removeFavoriteFood,
  removeMealRecord,
  saveFavoriteEdit
} from '../main/ets/models/MealRecordController';

export default function mealRecordControllerTest() {
  describe('mealRecordControllerTest', () => {
    it('addManualFoodRecord should validate name and calories', 0, () => {
      let invalidName: AddManualFoodResult = addManualFoodRecord('', '180', false, 'breakfast', '08:30',
        '2026-05-09', [], [], 0);
      let invalidCalories: AddManualFoodResult = addManualFoodRecord('\u9e21\u86cb', '0', false, 'breakfast', '08:30',
        '2026-05-09', [], [], 0);

      expect(invalidName.error).assertEqual('\u8bf7\u5148\u8f93\u5165\u98df\u7269\u540d');
      expect(invalidCalories.error).assertEqual('\u70ed\u91cf\u8bf7\u8f93\u5165 1~3000 kcal');
    });

    it('addManualFoodRecord should create a meal record and optional favorite', 0, () => {
      let result: AddManualFoodResult = addManualFoodRecord('\u9e21\u86cb', '120', true, 'breakfast', '08:30',
        '2026-05-09', [], [], 0);

      expect(result.error).assertEqual('\u5df2\u52a0\u5165\u672c\u9910\u5e76\u6536\u85cf');
      expect(result.records.length).assertEqual(1);
      expect(result.records[0].name).assertEqual('\u9e21\u86cb');
      expect(result.favorites.length).assertEqual(1);
      expect(result.favorites[0].defaultMealType).assertEqual('breakfast');
      expect(result.favorites[0].recentUseCount).assertEqual(1);
      expect(result.favorites[0].lastUsedDayKey).assertEqual('2026-05-09');
      expect(result.totals.total).assertEqual(120);
      expect(result.totals.breakfast).assertEqual(120);
    });

    it('addFavoriteFood should update duplicate favorites instead of appending', 0, () => {
      let favorites: FavoriteFoodItem[] = [
        { id: 1, name: '\u9e21\u86cb', calories: 100, source: '\u624b\u52a8', lastUsedAt: '08:00' }
      ];

      let result: AddFavoriteFoodResult = addFavoriteFood('\u9e21\u86cb', 120, '\u624b\u52a8', '08:30', favorites);

      expect(result.favorites.length).assertEqual(1);
      expect(result.favorites[0].calories).assertEqual(120);
      expect(result.message).assertEqual('\u5df2\u6536\u85cf \u9e21\u86cb');
    });

    it('addFavoriteFood should preserve existing metadata when duplicate update has no meal context', 0, () => {
      let favorites: FavoriteFoodItem[] = [
        {
          id: 1,
          name: '\u9e21\u86cb',
          calories: 100,
          source: '\u624b\u52a8',
          lastUsedAt: '08:00',
          defaultMealType: 'breakfast',
          recentUseCount: 2,
          lastUsedDayKey: '2026-05-08'
        }
      ];

      let result: AddFavoriteFoodResult = addFavoriteFood('\u9e21\u86cb', 120, '\u624b\u52a8', '08:30', favorites);

      expect(result.favorites.length).assertEqual(1);
      expect(result.favorites[0].defaultMealType).assertEqual('breakfast');
      expect(result.favorites[0].recentUseCount).assertEqual(3);
      expect(result.favorites[0].lastUsedDayKey).assertEqual('2026-05-08');
    });

    it('addFavoriteFoodRecord should add the meal and refresh favorite usage', 0, () => {
      let favorites: FavoriteFoodItem[] = [
        {
          id: 1,
          name: '\u725b\u5976',
          calories: 90,
          source: '\u6536\u85cf',
          lastUsedAt: '08:00',
          defaultMealType: 'snack',
          recentUseCount: 2,
          lastUsedDayKey: '2026-05-08'
        }
      ];

      let result: AddMealRecordResult = addFavoriteFoodRecord(favorites[0], 'breakfast', '08:30', '2026-05-09',
        [], favorites, 0);

      expect(result.records.length).assertEqual(1);
      expect(result.records[0].name).assertEqual('\u725b\u5976');
      expect(result.favorites.length).assertEqual(1);
      expect(result.favorites[0].defaultMealType).assertEqual('breakfast');
      expect(result.favorites[0].recentUseCount).assertEqual(3);
      expect(result.favorites[0].lastUsedDayKey).assertEqual('2026-05-09');
      expect(result.totals.total).assertEqual(90);
    });

    it('appendMealRecord and removeMealRecord should keep calorie totals in sync', 0, () => {
      let breakfast: MealRecordItem = {
        id: 1,
        mealType: 'breakfast',
        name: '\u9e21\u86cb',
        calories: 120,
        time: '08:30',
        dayKey: '2026-05-09'
      };
      let snack: MealRecordItem = {
        id: 2,
        mealType: 'snack',
        name: '\u9178\u5976',
        calories: 80,
        time: '10:30',
        dayKey: '2026-05-09'
      };

      let appended: AddMealRecordResult = appendMealRecord(snack, [breakfast], '2026-05-09', 0);
      let removed: AddMealRecordResult = removeMealRecord(2, appended.records, '2026-05-09', 0);

      expect(appended.totals.total).assertEqual(200);
      expect(appended.totals.snack).assertEqual(80);
      expect(removed.records.length).assertEqual(1);
      expect(removed.totals.total).assertEqual(120);
      expect(removed.totals.snack).assertEqual(0);
    });

    it('favorite editor helpers should open and close with clean drafts', 0, () => {
      let item: FavoriteFoodItem = {
        id: 7,
        name: '\u9178\u5976',
        calories: 110,
        source: '\u624b\u52a8',
        lastUsedAt: '08:00'
      };

      let opened: FavoriteEditorState = buildFavoriteEditorState(item);
      let closed: FavoriteEditorState = buildFavoriteEditorClosedState();

      expect(opened.editingFavoriteId).assertEqual(7);
      expect(opened.favoriteEditNameDraft).assertEqual('\u9178\u5976');
      expect(opened.favoriteEditCaloriesDraft).assertEqual('110');
      expect(closed.editingFavoriteId).assertEqual(-1);
      expect(closed.favoriteEditNameDraft).assertEqual('');
    });

    it('saveFavoriteEdit should validate input and update the matching favorite', 0, () => {
      let favorites: FavoriteFoodItem[] = [
        { id: 1, name: '\u9e21\u86cb', calories: 100, source: '\u624b\u52a8', lastUsedAt: '08:00' }
      ];
      let invalid: SaveFavoriteEditResult = saveFavoriteEdit(1, '', '100', '09:00', favorites);
      let valid: SaveFavoriteEditResult = saveFavoriteEdit(1, '\u6c34\u716e\u86cb', '78', '09:00', favorites);

      expect(invalid.message).assertEqual('\u8bf7\u8f93\u5165\u98df\u7269\u540d');
      expect(valid.message).assertEqual('\u5df2\u66f4\u65b0 \u6c34\u716e\u86cb');
      expect(valid.favorites[0].name).assertEqual('\u6c34\u716e\u86cb');
      expect(valid.favorites[0].calories).assertEqual(78);
    });

    it('removeFavoriteFood should delete the selected favorite', 0, () => {
      let favorites: FavoriteFoodItem[] = [
        { id: 1, name: '\u9e21\u86cb', calories: 100, source: '\u624b\u52a8', lastUsedAt: '08:00' },
        { id: 2, name: '\u725b\u5976', calories: 90, source: '\u6536\u85cf', lastUsedAt: '08:30' }
      ];

      let result: SaveFavoriteEditResult = removeFavoriteFood(2, favorites);

      expect(result.message).assertEqual('\u5df2\u5220\u9664\u6536\u85cf');
      expect(result.favorites.length).assertEqual(1);
      expect(result.favorites[0].id).assertEqual(1);
    });

    it('assignScannedFoodToMeal should append a meal record and return assignment text', 0, () => {
      let result: AssignScannedFoodResult = assignScannedFoodToMeal('\u7d2b\u85af\u71d5\u9ea6\u676f', 260, 'breakfast', '08:40',
        '2026-05-09', [], 0);

      expect(result.records.length).assertEqual(1);
      expect(result.records[0].mealType).assertEqual('breakfast');
      expect(result.totals.total).assertEqual(260);
      expect(result.assignmentMessage).assertEqual('\u5df2\u6dfb\u52a0\u5230\u65e9\u9910');
    });

    it('assignScannedFoodToMeal should ignore empty scan results', 0, () => {
      let result: AssignScannedFoodResult = assignScannedFoodToMeal('', 0, 'dinner', '19:30',
        '2026-05-09', [], 0);

      expect(result.records.length).assertEqual(0);
      expect(result.assignmentMessage).assertEqual('');
      expect(result.totals.total).assertEqual(0);
    });

    it('meal sheet helpers should open with clean drafts and close cleanly', 0, () => {
      let opened: MealPanelState = buildMealSheetOpenedState('lunch', '12:30');
      let closed: MealPanelState = buildMealSheetClosedState();

      expect(opened.activeMealType).assertEqual('lunch');
      expect(opened.mealSheetTime).assertEqual('12:30');
      expect(opened.isMealSheetOpen).assertTrue();
      expect(opened.manualFoodNameDraft).assertEqual('');
      expect(closed.isMealSheetOpen).assertFalse();
      expect(closed.mealSearchKeyword).assertEqual('');
    });

    it('mealTypeFromLabel should map meal labels', 0, () => {
      expect(mealTypeFromLabel('\u65e9\u9910')).assertEqual('breakfast');
      expect(mealTypeFromLabel('\u5348\u9910')).assertEqual('lunch');
      expect(mealTypeFromLabel('\u665a\u9910')).assertEqual('dinner');
      expect(mealTypeFromLabel('\u522b\u7684')).assertEqual('');
    });

    it('adjustScannedCalories should clamp calories and refresh summary text', 0, () => {
      let unchanged: AdjustScannedCaloriesResult = adjustScannedCalories(0, 50);
      let adjusted: AdjustScannedCaloriesResult = adjustScannedCalories(180, 50);

      expect(unchanged.calories).assertEqual(0);
      expect(unchanged.summary).assertEqual('');
      expect(adjusted.calories).assertEqual(230);
      expect(adjusted.summary).assertEqual('\u5df2\u624b\u52a8\u6821\u6b63\u4e3a 230 \u5343\u5361');
      expect(adjusted.assignmentMessage).assertEqual('');
    });
  });
}
