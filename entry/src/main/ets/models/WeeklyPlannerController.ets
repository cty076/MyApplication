import { ChatMessage, WeeklyReportRecord } from './AppState';
import { buildWeeklyReportPrompt, HealthPromptContext } from './AiPromptBuilders';

const WEEKLY_PLANNER_BASE_CONFIDENCE: number = 60;
const WEEKLY_PLANNER_TARGET_BONUS: number = 20;
const WEEKLY_PLANNER_REMINDER_BONUS: number = 20;

export interface WeeklyPlannerState {
  context: HealthPromptContext;
  targetWeeklyChangeKg: number;
  reminderTime: string;
  confidenceScore: number;
  confidenceLabel: string;
  summary: string;
}

export interface WeeklyReportWritebackState {
  profileActionMessage: string;
  weeklyReports: WeeklyReportRecord[];
  messages: ChatMessage[];
}

export interface DifferentAccountResetState {
  weeklyReports: WeeklyReportRecord[];
  messages: ChatMessage[];
}

export interface WeeklyReportWritebackParams {
  history: WeeklyReportRecord[];
  messages: ChatMessage[];
  state: WeeklyPlannerState;
  reply: string;
  createdAt: string;
  reportId: number;
  assistantMessageId: number;
  errorMessage?: string;
}

export function appendWeeklyReportRecord(history: WeeklyReportRecord[], state: WeeklyPlannerState, reply: string,
  createdAt: string, recordId: number): WeeklyReportRecord[] {
  let nextRecord: WeeklyReportRecord = {
    id: recordId,
    createdAt: createdAt,
    summary: state.summary,
    confidenceScore: state.confidenceScore,
    confidenceLabel: state.confidenceLabel,
    reply: reply
  };
  return [nextRecord, ...history].slice(0, 8);
}

export function buildWeeklyReportWriteback(params: WeeklyReportWritebackParams): WeeklyReportWritebackState {
  let hasError: boolean = typeof params.errorMessage === 'string' && params.errorMessage.length > 0;
  let assistantContent: string = hasError ? `\u5468\u62a5\u751f\u6210\u5931\u8d25\uff1a${params.errorMessage}` : params.reply;
  let nextMessages: ChatMessage[] = [
    ...params.messages,
    {
      id: params.assistantMessageId,
      role: 'assistant',
      content: assistantContent
    }
  ];

  return {
    profileActionMessage: '',
    weeklyReports: hasError ? params.history : appendWeeklyReportRecord(params.history, params.state, params.reply,
      params.createdAt, params.reportId),
    messages: nextMessages
  };
}

export function buildDifferentAccountResetState(defaultMessages: ChatMessage[]): DifferentAccountResetState {
  return {
    weeklyReports: [],
    messages: defaultMessages
  };
}

export function buildWeeklyPlannerState(context: HealthPromptContext, weeklyTargetDraft: string,
  reminderTimeDraft: string): WeeklyPlannerState {
  let targetWeeklyChangeKg: number = parseWeeklyTarget(weeklyTargetDraft);
  let reminderTime: string = reminderTimeDraft.trim();
  let confidenceScore: number = WEEKLY_PLANNER_BASE_CONFIDENCE;
  if (targetWeeklyChangeKg > 0) {
    confidenceScore += WEEKLY_PLANNER_TARGET_BONUS;
  }
  if (reminderTime.length > 0) {
    confidenceScore += WEEKLY_PLANNER_REMINDER_BONUS;
  }
  let confidenceLabel: string = weeklyPlannerConfidenceLabel(confidenceScore);

  return {
    context: context,
    targetWeeklyChangeKg: targetWeeklyChangeKg,
    reminderTime: reminderTime,
    confidenceScore: confidenceScore,
    confidenceLabel: confidenceLabel,
    summary: buildWeeklyPlannerSummary(targetWeeklyChangeKg, reminderTime, confidenceLabel)
  };
}

export function buildWeeklyPlannerQuestion(state: WeeklyPlannerState): string {
  return [
    buildWeeklyReportPrompt(state.context),
    `\u5468\u8ba1\u5212\u72b6\u6001\uff1a${state.summary}\u3002`,
    `\u5468\u8ba1\u5212\u7f6e\u4fe1\u5ea6\uff1a${state.confidenceScore}\u5206\uff08${state.confidenceLabel}\uff09\u3002`
  ].join('\n');
}

export function weeklyPlannerConfidenceLabel(score: number): string {
  if (score >= 80) {
    return '\u9ad8';
  }
  if (score >= 50) {
    return '\u4e2d';
  }
  return '\u4f4e';
}

function parseWeeklyTarget(weeklyTargetDraft: string): number {
  let value: number = Number(weeklyTargetDraft.trim());
  if (!Number.isFinite(value) || value <= 0) {
    return 0;
  }
  return value;
}

function buildWeeklyPlannerSummary(targetWeeklyChangeKg: number, reminderTime: string, confidenceLabel: string): string {
  let targetText: string = targetWeeklyChangeKg > 0
    ? `\u6bcf\u5468\u76ee\u6807 ${targetWeeklyChangeKg.toFixed(1)}kg`
    : '\u6bcf\u5468\u76ee\u6807\u5f85\u5b8c\u5584';
  let reminderText: string = reminderTime.length > 0
    ? `${reminderTime} \u63d0\u9192\u590d\u76d8`
    : '\u63d0\u9192\u65f6\u95f4\u5f85\u5b8c\u5584';
  return `${targetText}\uff0c${reminderText}\uff0c\u72b6\u6001\u7f6e\u4fe1\u5ea6 ${confidenceLabel}`;
}
