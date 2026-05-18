import { FavoriteFoodItem, MealRecordItem, MealType } from './AppState';
import { MealCalorieTotals, mealCalorieTotals } from './MealInsights';

export interface AddFavoriteFoodResult {
  favorites: FavoriteFoodItem[];
  message: string;
}

export interface AddMealRecordResult {
  records: MealRecordItem[];
  favorites: FavoriteFoodItem[];
  totals: MealCalorieTotals;
}

export interface AddManualFoodResult extends AddMealRecordResult {
  error: string;
}

export interface FavoriteEditorState {
  editingFavoriteId: number;
  favoriteEditNameDraft: string;
  favoriteEditCaloriesDraft: string;
  favoriteEditMessage: string;
}

export interface SaveFavoriteEditResult {
  favorites: FavoriteFoodItem[];
  message: string;
}

export interface MealPanelState {
  activeMealType: MealType;
  mealSheetTime: string;
  mealSearchKeyword: string;
  mealSearchError: string;
  manualFoodNameDraft: string;
  manualFoodCaloriesDraft: string;
  manualFoodError: string;
  isMealSheetOpen: boolean;
}

export interface AssignScannedFoodResult extends AddMealRecordResult {
  assignmentMessage: string;
}

export interface AdjustScannedCaloriesResult {
  calories: number;
  summary: string;
  assignmentMessage: string;
}

export function addFavoriteFood(name: string, calories: number, source: string, updatedAt: string,
  favorites: FavoriteFoodItem[], defaultMealType?: MealType, lastUsedDayKey?: string): AddFavoriteFoodResult {
  let safeName: string = name.trim();
  let safeCalories: number = Math.max(1, Math.round(calories));
  if (safeName.length === 0 || safeCalories <= 0) {
    return {
      favorites: favorites,
      message: ''
    };
  }

  let nextFavorites: FavoriteFoodItem[] = [];
  let didUpdate: boolean = false;
  for (let index = 0; index < favorites.length; index++) {
    let item: FavoriteFoodItem = favorites[index];
    if (item.name.toLowerCase() === safeName.toLowerCase()) {
      let nextMealType: MealType | undefined = defaultMealType === undefined ? item.defaultMealType : defaultMealType;
      let nextDayKey: string | undefined = lastUsedDayKey === undefined ? item.lastUsedDayKey : lastUsedDayKey;
      nextFavorites.push(buildFavoriteFoodItem(item.id, safeName, safeCalories, source, updatedAt, nextMealType,
        nextDayKey, nextRecentUseCount(item.recentUseCount)));
      didUpdate = true;
    } else {
      nextFavorites.push(item);
    }
  }

  if (!didUpdate) {
    nextFavorites.unshift(buildFavoriteFoodItem(Date.now(), safeName, safeCalories, source, updatedAt, defaultMealType,
      lastUsedDayKey, favoriteUseCountForCreate(defaultMealType, lastUsedDayKey)));
  }

  return {
    favorites: nextFavorites.slice(0, 8),
    message: `\u5df2\u6536\u85cf ${safeName}`
  };
}

export function addManualFoodRecord(nameDraft: string, caloriesDraft: string, shouldFavorite: boolean,
  activeMealType: MealType, time: string, dayKey: string, records: MealRecordItem[], favorites: FavoriteFoodItem[],
  scannedCaloriesTotal: number): AddManualFoodResult {
  let safeName: string = nameDraft.trim();
  let calories: number = Number(caloriesDraft.trim());
  if (safeName.length === 0) {
    return buildManualFoodError('\u8bf7\u5148\u8f93\u5165\u98df\u7269\u540d', records, favorites, dayKey, scannedCaloriesTotal);
  }
  if (Number.isNaN(calories) || calories <= 0 || calories > 3000) {
    return buildManualFoodError('\u70ed\u91cf\u8bf7\u8f93\u5165 1~3000 kcal', records, favorites, dayKey, scannedCaloriesTotal);
  }

  let roundedCalories: number = Math.round(calories);
  let nextRecord: MealRecordItem = createMealRecord(activeMealType, safeName, roundedCalories, time, dayKey);
  let mealResult: AddMealRecordResult = appendMealRecord(nextRecord, records, dayKey, scannedCaloriesTotal);
  let nextFavorites: FavoriteFoodItem[] = favorites;
  let message: string = '\u5df2\u52a0\u5165\u672c\u9910';
  if (shouldFavorite) {
    let favoriteResult: AddFavoriteFoodResult = addFavoriteFood(safeName, roundedCalories, '\u624b\u52a8', time, favorites,
      activeMealType, dayKey);
    nextFavorites = favoriteResult.favorites;
    message = '\u5df2\u52a0\u5165\u672c\u9910\u5e76\u6536\u85cf';
  }

  return {
    error: message,
    records: mealResult.records,
    favorites: nextFavorites,
    totals: mealResult.totals
  };
}

export function addFavoriteFoodRecord(item: FavoriteFoodItem, activeMealType: MealType, time: string, dayKey: string,
  records: MealRecordItem[], favorites: FavoriteFoodItem[], scannedCaloriesTotal: number): AddMealRecordResult {
  let favoriteResult: AddFavoriteFoodResult = addFavoriteFood(item.name, item.calories, item.source, time, favorites,
    activeMealType, dayKey);
  let nextRecord: MealRecordItem = createMealRecord(activeMealType, item.name, item.calories, time, dayKey);
  let mealResult: AddMealRecordResult = appendMealRecord(nextRecord, records, dayKey, scannedCaloriesTotal);
  return {
    records: mealResult.records,
    favorites: favoriteResult.favorites,
    totals: mealResult.totals
  };
}

export function appendMealRecord(record: MealRecordItem, records: MealRecordItem[], dayKey: string,
  scannedCaloriesTotal: number): AddMealRecordResult {
  let nextRecords: MealRecordItem[] = [record, ...records];
  return {
    records: nextRecords,
    favorites: [],
    totals: mealCalorieTotals(nextRecords, dayKey, scannedCaloriesTotal)
  };
}

export function removeMealRecord(recordId: number, records: MealRecordItem[], dayKey: string,
  scannedCaloriesTotal: number): AddMealRecordResult {
  let nextRecords: MealRecordItem[] = [];
  for (let index = 0; index < records.length; index++) {
    if (records[index].id !== recordId) {
      nextRecords.push(records[index]);
    }
  }

  return {
    records: nextRecords,
    favorites: [],
    totals: mealCalorieTotals(nextRecords, dayKey, scannedCaloriesTotal)
  };
}

export function buildFavoriteEditorState(item: FavoriteFoodItem): FavoriteEditorState {
  return {
    editingFavoriteId: item.id,
    favoriteEditNameDraft: item.name,
    favoriteEditCaloriesDraft: item.calories.toString(),
    favoriteEditMessage: ''
  };
}

export function buildFavoriteEditorClosedState(): FavoriteEditorState {
  return {
    editingFavoriteId: -1,
    favoriteEditNameDraft: '',
    favoriteEditCaloriesDraft: '',
    favoriteEditMessage: ''
  };
}

export function saveFavoriteEdit(favoriteId: number, nameDraft: string, caloriesDraft: string,
  updatedAt: string, favorites: FavoriteFoodItem[]): SaveFavoriteEditResult {
  if (favoriteId <= 0) {
    return {
      favorites: favorites,
      message: '\u8bf7\u5148\u9009\u62e9\u8981\u7f16\u8f91\u7684\u6536\u85cf'
    };
  }
  let safeName: string = nameDraft.trim();
  let calories: number = Number(caloriesDraft.trim());
  if (safeName.length === 0) {
    return {
      favorites: favorites,
      message: '\u8bf7\u8f93\u5165\u98df\u7269\u540d'
    };
  }
  if (Number.isNaN(calories) || calories <= 0 || calories > 3000) {
    return {
      favorites: favorites,
      message: '\u70ed\u91cf\u8bf7\u8f93\u5165 1~3000 kcal'
    };
  }

  let nextFavorites: FavoriteFoodItem[] = [];
  for (let index = 0; index < favorites.length; index++) {
    let item: FavoriteFoodItem = favorites[index];
    if (item.id === favoriteId) {
      nextFavorites.push(buildFavoriteFoodItem(item.id, safeName, Math.round(calories), item.source, updatedAt,
        item.defaultMealType, item.lastUsedDayKey, item.recentUseCount));
    } else {
      nextFavorites.push(item);
    }
  }
  return {
    favorites: nextFavorites,
    message: `\u5df2\u66f4\u65b0 ${safeName}`
  };
}

export function removeFavoriteFood(favoriteId: number, favorites: FavoriteFoodItem[]): SaveFavoriteEditResult {
  let nextFavorites: FavoriteFoodItem[] = [];
  for (let index = 0; index < favorites.length; index++) {
    if (favorites[index].id !== favoriteId) {
      nextFavorites.push(favorites[index]);
    }
  }
  return {
    favorites: nextFavorites,
    message: '\u5df2\u5220\u9664\u6536\u85cf'
  };
}

export function assignScannedFoodToMeal(foodName: string, calories: number, mealType: MealType, time: string,
  dayKey: string, records: MealRecordItem[], scannedCaloriesTotal: number): AssignScannedFoodResult {
  if (foodName.length === 0 || calories <= 0) {
    return {
      records: records,
      favorites: [],
      totals: mealCalorieTotals(records, dayKey, scannedCaloriesTotal),
      assignmentMessage: ''
    };
  }

  let nextRecord: MealRecordItem = createMealRecord(mealType, foodName, calories, time, dayKey);
  let mealResult: AddMealRecordResult = appendMealRecord(nextRecord, records, dayKey, scannedCaloriesTotal);
  return {
    records: mealResult.records,
    favorites: mealResult.favorites,
    totals: mealResult.totals,
    assignmentMessage: `\u5df2\u6dfb\u52a0\u5230${mealTypeLabel(mealType)}`
  };
}

export function buildMealSheetOpenedState(mealType: MealType, time: string): MealPanelState {
  return {
    activeMealType: mealType,
    mealSheetTime: time,
    mealSearchKeyword: '',
    mealSearchError: '',
    manualFoodNameDraft: '',
    manualFoodCaloriesDraft: '',
    manualFoodError: '',
    isMealSheetOpen: true
  };
}

export function buildMealSheetClosedState(): MealPanelState {
  return {
    activeMealType: 'breakfast',
    mealSheetTime: '',
    mealSearchKeyword: '',
    mealSearchError: '',
    manualFoodNameDraft: '',
    manualFoodCaloriesDraft: '',
    manualFoodError: '',
    isMealSheetOpen: false
  };
}

export function mealTypeFromLabel(label: string): MealType | '' {
  if (label === '\u65e9\u9910') {
    return 'breakfast';
  }
  if (label === '\u5348\u9910') {
    return 'lunch';
  }
  if (label === '\u665a\u9910') {
    return 'dinner';
  }
  return '';
}

export function adjustScannedCalories(currentCalories: number, delta: number): AdjustScannedCaloriesResult {
  if (currentCalories <= 0) {
    return {
      calories: 0,
      summary: '',
      assignmentMessage: ''
    };
  }
  let nextCalories: number = Math.max(1, Math.min(2000, currentCalories + delta));
  return {
    calories: nextCalories,
    summary: `\u5df2\u624b\u52a8\u6821\u6b63\u4e3a ${nextCalories} \u5343\u5361`,
    assignmentMessage: ''
  };
}

function buildManualFoodError(error: string, records: MealRecordItem[], favorites: FavoriteFoodItem[], dayKey: string,
  scannedCaloriesTotal: number): AddManualFoodResult {
  return {
    error: error,
    records: records,
    favorites: favorites,
    totals: mealCalorieTotals(records, dayKey, scannedCaloriesTotal)
  };
}

function createMealRecord(mealType: MealType, name: string, calories: number, time: string, dayKey: string): MealRecordItem {
  return {
    id: Date.now(),
    mealType: mealType,
    name: name,
    calories: calories,
    time: time,
    dayKey: dayKey
  };
}

function buildFavoriteFoodItem(id: number, name: string, calories: number, source: string, lastUsedAt: string,
  defaultMealType?: MealType, lastUsedDayKey?: string, recentUseCount?: number): FavoriteFoodItem {
  return {
    id: id,
    name: name,
    calories: calories,
    source: source,
    lastUsedAt: lastUsedAt,
    defaultMealType: defaultMealType,
    recentUseCount: recentUseCount,
    lastUsedDayKey: lastUsedDayKey
  };
}

function nextRecentUseCount(recentUseCount?: number): number {
  if (recentUseCount === undefined || recentUseCount < 1) {
    return 1;
  }
  return recentUseCount + 1;
}

function favoriteUseCountForCreate(defaultMealType?: MealType, lastUsedDayKey?: string): number | undefined {
  if (defaultMealType === undefined && lastUsedDayKey === undefined) {
    return undefined;
  }
  return 1;
}

function mealTypeLabel(mealType: MealType): string {
  if (mealType === 'breakfast') {
    return '\u65e9\u9910';
  }
  if (mealType === 'lunch') {
    return '\u5348\u9910';
  }
  if (mealType === 'dinner') {
    return '\u665a\u9910';
  }
  return '\u52a0\u9910';
}
