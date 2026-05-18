import { AppRemoteState, ExerciseRecordItem, MealRecordItem, WaterRecordItem, WeightRecordItem } from './AppState';
import { buildHealthDataCsv } from './FeatureInsights';

export interface ExportPreviewState {
  title: string;
  preview: string;
  summary: string;
  lineCount: number;
  actionMessage: string;
}

const EMPTY_EXPORT_SUMMARY: string = '点击底部“生成 CSV 备份”，会把饮食、饮水、体重和运动整理成 CSV 文本。';

export function buildEmptyExportPreviewState(): ExportPreviewState {
  return {
    title: 'CSV 备份',
    preview: '',
    summary: EMPTY_EXPORT_SUMMARY,
    lineCount: 0,
    actionMessage: ''
  };
}

export function buildCsvExportPreviewState(meals: MealRecordItem[], waters: WaterRecordItem[],
  weights: WeightRecordItem[], exercises: ExerciseRecordItem[]): ExportPreviewState {
  let preview: string = buildHealthDataCsv(meals, waters, weights, exercises);
  let lineCount: number = csvRecordLineCount(preview);
  return {
    title: 'CSV 备份',
    preview: preview,
    summary: previewFirstLines(preview, 4),
    lineCount: lineCount,
    actionMessage: `CSV 备份已生成，共 ${lineCount} 行记录`
  };
}

export function buildJsonExportPreviewState(remoteState: AppRemoteState): ExportPreviewState {
  let preview: string = JSON.stringify(remoteState, null, 2);
  let lineCount: number = previewLineCount(preview);
  return {
    title: 'JSON 备份',
    preview: preview,
    summary: preview,
    lineCount: lineCount,
    actionMessage: `JSON 备份已生成，共 ${lineCount} 行预览`
  };
}

function csvRecordLineCount(preview: string): number {
  let lineCount: number = previewLineCount(preview);
  return lineCount > 0 ? lineCount - 1 : 0;
}

function previewLineCount(preview: string): number {
  if (preview.length === 0) {
    return 0;
  }
  return preview.split('\n').length;
}

function previewFirstLines(preview: string, maxLines: number): string {
  let lines: string[] = preview.split('\n');
  let previewLines: string[] = [];
  let safeMaxLines: number = Math.min(maxLines, lines.length);
  for (let index = 0; index < safeMaxLines; index++) {
    previewLines.push(lines[index]);
  }
  return previewLines.join('\n');
}
