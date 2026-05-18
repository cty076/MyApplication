export interface DailyCoachInput {
  recordedMealTypeCount: number;
  water: number;
  waterGoal: number;
  exerciseCalories: number;
  hasWeightToday: boolean;
}

export interface DailyCoachTask {
  id: string;
  title: string;
  summary: string;
  actionText: string;
  remainingText: string;
  progressPercent: number;
  completed: boolean;
  tint: string;
  bgColor: string;
}

export interface DailyCoachState {
  headline: string;
  focusTask: DailyCoachTask;
  tasks: DailyCoachTask[];
}

interface RankedTask {
  task: DailyCoachTask;
  urgency: number;
}

const DAILY_COACH_COMPLETE_TASK: DailyCoachTask = {
  id: 'complete',
  title: '今日节奏',
  summary: '四项关键记录都已经完成',
  actionText: '保持节奏',
  remainingText: '今天已经补齐重点记录',
  progressPercent: 100,
  completed: true,
  tint: '#36C79A',
  bgColor: '#ECFBF5'
};

export function buildDailyCoachState(input: DailyCoachInput): DailyCoachState {
  let ranked: RankedTask[] = buildRankedTasks(input);
  if (ranked.length === 0) {
    return {
      headline: '今天已经没有明显缺口',
      focusTask: DAILY_COACH_COMPLETE_TASK,
      tasks: []
    };
  }

  let focus: DailyCoachTask = ranked[0].task;
  return {
    headline: `先补${focus.title}`,
    focusTask: focus,
    tasks: ranked.slice(1).map((item: RankedTask) => item.task)
  };
}

function buildRankedTasks(input: DailyCoachInput): RankedTask[] {
  let ranked: RankedTask[] = [];
  appendIfIncomplete(ranked, mealTask(input.recordedMealTypeCount));
  appendIfIncomplete(ranked, waterTask(input.water, input.waterGoal));
  appendIfIncomplete(ranked, exerciseTask(input.exerciseCalories));
  appendIfIncomplete(ranked, weightTask(input.hasWeightToday));
  ranked.sort((left: RankedTask, right: RankedTask) => right.urgency - left.urgency);
  return ranked;
}

function appendIfIncomplete(target: RankedTask[], task: RankedTask): void {
  if (!task.task.completed) {
    target.push(task);
  }
}

function mealTask(recordedMealTypeCount: number): RankedTask {
  let normalizedCount: number = Math.max(0, Math.min(3, recordedMealTypeCount));
  let progressPercent: number = Math.round((normalizedCount / 3) * 100);
  return {
    task: {
      id: 'meal',
      title: '餐食',
      summary: '先把今天的三餐结构补齐，后面的建议会更准',
      actionText: '去记录',
      remainingText: `还差 ${3 - normalizedCount} 餐`,
      progressPercent: progressPercent,
      completed: normalizedCount >= 3,
      tint: '#FF9D4D',
      bgColor: '#FFF7EE'
    },
    urgency: (100 - progressPercent) * 0.8
  };
}

function waterTask(water: number, waterGoal: number): RankedTask {
  let safeGoal: number = waterGoal > 0 ? waterGoal : 1;
  let progressPercent: number = Math.min(100, Math.max(0, Math.round((water / safeGoal) * 100)));
  let remaining: number = Math.max(0, safeGoal - water);
  return {
    task: {
      id: 'water',
      title: '饮水',
      summary: '先补饮水，今天的基础状态会更稳',
      actionText: '去补水',
      remainingText: `还差 ${remaining}ml`,
      progressPercent: progressPercent,
      completed: waterGoal > 0 && water >= waterGoal,
      tint: '#32C5F4',
      bgColor: '#E9F9FF'
    },
    urgency: 100 - progressPercent
  };
}

function exerciseTask(exerciseCalories: number): RankedTask {
  let progressPercent: number = Math.min(100, Math.max(0, Math.round((exerciseCalories / 180) * 100)));
  let remaining: number = Math.max(0, 180 - exerciseCalories);
  return {
    task: {
      id: 'exercise',
      title: '运动',
      summary: '补一段轻运动，今天的消耗会更完整',
      actionText: '去运动',
      remainingText: `还差 ${remaining}kcal`,
      progressPercent: progressPercent,
      completed: exerciseCalories >= 180,
      tint: '#36C79A',
      bgColor: '#ECFBF5'
    },
    urgency: (100 - progressPercent) * 0.9
  };
}

function weightTask(hasWeightToday: boolean): RankedTask {
  let progressPercent: number = hasWeightToday ? 100 : 0;
  return {
    task: {
      id: 'weight',
      title: '体重',
      summary: '补一次体重，今天的趋势判断才完整',
      actionText: '去记录',
      remainingText: hasWeightToday ? '今日已记录' : '今天还没称重',
      progressPercent: progressPercent,
      completed: hasWeightToday,
      tint: '#4B8DFF',
      bgColor: '#EEF4FF'
    },
    urgency: (100 - progressPercent) * 0.6
  };
}
