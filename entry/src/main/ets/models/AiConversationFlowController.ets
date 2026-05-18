import { ChatMessage, WeeklyReportRecord } from './AppState';
import { createPendingAiQuestion, replaceThinkingMessage } from './AiConversation';
import { WeeklyReportWritebackParams, WeeklyReportWritebackState, buildWeeklyReportWriteback } from './WeeklyPlannerController';

export interface AiConversationSendInput {
  chatInput: string;
  isRequesting: boolean;
}

export interface AiConversationSuggestedQuestionInput extends AiConversationSendInput {
  label: string;
}

export interface AiConversationSendState {
  content: string;
  chatInput: string;
  shouldSubmit: boolean;
}

export interface AiConversationSubmitState {
  stableMessages: ChatMessage[];
  userMessage: ChatMessage;
  thinkingMessage: ChatMessage;
  messages: ChatMessage[];
}

export interface AiConversationClearState {
  chatInput: string;
  askInput: string;
  messages: ChatMessage[];
}

export interface AiConversationWritebackState {
  profileActionMessage: string;
  messages: ChatMessage[];
}

export interface AiConversationFlowState {
  profileActionMessage: string;
  weeklyReports: WeeklyReportRecord[];
}

export interface BuildAiConversationFlowStateInput {
  profileActionMessage: string;
  weeklyReports: WeeklyReportRecord[];
  weeklyReportWriteback?: WeeklyReportWritebackState;
}

export function sendSuggestedQuestionState(input: AiConversationSuggestedQuestionInput): AiConversationSendState {
  let content: string = input.label.trim();
  if (input.isRequesting) {
    return {
      content: content,
      chatInput: content,
      shouldSubmit: false
    };
  }
  return {
    content: content,
    chatInput: '',
    shouldSubmit: content.length > 0
  };
}

export function sendCurrentMessageState(input: AiConversationSendInput): AiConversationSendState {
  let content: string = input.chatInput.trim();
  if (input.isRequesting || content.length === 0) {
    return {
      content: content,
      chatInput: input.chatInput,
      shouldSubmit: false
    };
  }
  return {
    content: content,
    chatInput: '',
    shouldSubmit: true
  };
}

export function clearAiConversationState(defaultMessages: ChatMessage[], chatInputDraft: string, askInputDraft: string,
  firstMessageId: number): AiConversationClearState {
  return {
    chatInput: '',
    askInput: '',
    messages: cloneMessagesWithFirstId(defaultMessages, firstMessageId)
  };
}

export function createPendingQuestionFlowState(history: ChatMessage[], content: string,
  requestId: number): AiConversationSubmitState {
  let pending = createPendingAiQuestion(history, content, requestId);
  return {
    stableMessages: pending.stableMessages,
    userMessage: pending.userMessage,
    thinkingMessage: pending.thinkingMessage,
    messages: pending.messages
  };
}

export function buildAiConversationErrorWriteback(history: ChatMessage[], thinkingId: number, content: string,
  assistantMessageId: number): AiConversationWritebackState {
  return {
    profileActionMessage: '',
    messages: replaceThinkingMessage(history, thinkingId, content, assistantMessageId)
  };
}

export function buildAiConversationReplyWriteback(history: ChatMessage[], thinkingId: number, content: string,
  assistantMessageId: number): AiConversationWritebackState {
  return {
    profileActionMessage: '',
    messages: replaceThinkingMessage(history, thinkingId, content, assistantMessageId)
  };
}

export function buildWeeklyReportWritebackForFlow(params: WeeklyReportWritebackParams): WeeklyReportWritebackState {
  return buildWeeklyReportWriteback(params);
}

export function buildWeeklyReportFlowWriteback(params: WeeklyReportWritebackParams): WeeklyReportWritebackState {
  return buildWeeklyReportWriteback(params);
}

export function buildAiConversationFlowState(input: BuildAiConversationFlowStateInput): AiConversationFlowState {
  return {
    profileActionMessage: input.profileActionMessage,
    weeklyReports: input.weeklyReportWriteback ? input.weeklyReportWriteback.weeklyReports : input.weeklyReports
  };
}

function cloneMessagesWithFirstId(messages: ChatMessage[], firstMessageId: number): ChatMessage[] {
  let cloned: ChatMessage[] = [];
  for (let index = 0; index < messages.length; index++) {
    let message: ChatMessage = messages[index];
    cloned.push({
      id: index === 0 ? firstMessageId : message.id,
      role: message.role,
      content: message.content,
      isThinking: message.isThinking
    });
  }
  return cloned;
}
