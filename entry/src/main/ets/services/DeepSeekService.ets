import { backendApiService } from './BackendApiService';

export type DeepSeekRole = 'system' | 'user' | 'assistant';

export interface DeepSeekMessage {
  role: DeepSeekRole;
  content: string;
}

export interface WeeklyReportRequest {
  authToken?: string;
  startDate?: string;
  endDate?: string;
  summary?: string;
  confidenceScore?: number;
  confidenceLabel?: string;
  targetWeeklyChangeKg?: number;
  reminderTime?: string;
}

interface DeepSeekResponse {
  reply?: string;
}

export interface DeepSeekApiClient {
  post(path: string, body: string): Promise<string>;
  postWithToken(path: string, body: string, authToken: string): Promise<string>;
}

class DefaultDeepSeekApiClient implements DeepSeekApiClient {
  async post(path: string, body: string): Promise<string> {
    return backendApiService.post(path, body);
  }

  async postWithToken(path: string, body: string, authToken: string): Promise<string> {
    return backendApiService.postWithToken(path, body, authToken);
  }
}

interface WeeklyReportPayloadBody {
  startDate?: string;
  endDate?: string;
  summary?: string;
  confidenceScore?: number;
  confidenceLabel?: string;
  targetWeeklyChangeKg?: number;
  reminderTime?: string;
}

interface WeeklyReportPayload {
  week: WeeklyReportPayloadBody;
}

let activeDeepSeekApiClient: DeepSeekApiClient = new DefaultDeepSeekApiClient();

export function setDeepSeekApiClient(client: DeepSeekApiClient): void {
  activeDeepSeekApiClient = client;
}

class DeepSeekService {
  async chat(messages: DeepSeekMessage[]): Promise<string> {
    let payload: string = JSON.stringify({
      messages: messages
    });
    let raw: string = await this.withTimeout(
      activeDeepSeekApiClient.post('/ai/chat', payload),
      35000,
      'AI reply timed out. Check backend and network, then retry.'
    );
    let responseBody: DeepSeekResponse = this.parseResponse(raw);
    let content: string = responseBody.reply?.trim() ?? '';
    if (content.length === 0) {
      throw new Error('Server returned no AI content.');
    }
    return content;
  }

  async weeklyReport(week: WeeklyReportRequest): Promise<string> {
    let body: WeeklyReportPayloadBody = {
      startDate: week.startDate,
      endDate: week.endDate,
      summary: week.summary,
      confidenceScore: week.confidenceScore,
      confidenceLabel: week.confidenceLabel,
      targetWeeklyChangeKg: week.targetWeeklyChangeKg,
      reminderTime: week.reminderTime
    };
    let payloadObject: WeeklyReportPayload = {
      week: body
    };
    let payload: string = JSON.stringify(payloadObject);
    let raw: string = await this.withTimeout(
      activeDeepSeekApiClient.postWithToken('/ai/weekly-report', payload, week.authToken ?? ''),
      35000,
      'AI weekly report timed out. Check backend and network, then retry.'
    );
    let responseBody: DeepSeekResponse = this.parseResponse(raw);
    let content: string = responseBody.reply?.trim() ?? '';
    if (content.length === 0) {
      throw new Error('Server returned no AI weekly report content.');
    }
    return content;
  }

  private parseResponse(result: string): DeepSeekResponse {
    return JSON.parse(result) as DeepSeekResponse;
  }

  private withTimeout(task: Promise<string>, timeoutMs: number, timeoutMessage: string): Promise<string> {
    return new Promise((resolve: (value: string) => void, reject: (reason?: Error) => void) => {
      let settled: boolean = false;
      let timerId: number = setTimeout(() => {
        if (settled) {
          return;
        }
        settled = true;
        reject(new Error(timeoutMessage));
      }, timeoutMs);

      task.then((result: string) => {
        if (settled) {
          return;
        }
        settled = true;
        clearTimeout(timerId);
        resolve(result);
      }).catch((error: Error) => {
        if (settled) {
          return;
        }
        settled = true;
        clearTimeout(timerId);
        reject(error);
      });
    });
  }
}

export const deepSeekService: DeepSeekService = new DeepSeekService();
