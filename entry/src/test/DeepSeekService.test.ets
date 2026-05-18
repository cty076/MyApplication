import { describe, it, expect } from '@ohos/hypium';
import { DeepSeekMessage, WeeklyReportRequest, deepSeekService, setDeepSeekApiClient, DeepSeekApiClient } from '../main/ets/services/DeepSeekService';

class MemoryDeepSeekApiClient implements DeepSeekApiClient {
  lastPath: string = '';
  lastBody: string = '';
  lastAuthToken: string = '';
  mode: 'chat' | 'weekly' = 'chat';

  async post(path: string, body: string): Promise<string> {
    this.lastPath = path;
    this.lastBody = body;
    this.lastAuthToken = '';
    return JSON.stringify({
      reply: this.mode === 'chat' ? 'chat reply' : 'weekly reply'
    });
  }

  async postWithToken(path: string, body: string, authToken: string): Promise<string> {
    this.lastPath = path;
    this.lastBody = body;
    this.lastAuthToken = authToken;
    return JSON.stringify({
      reply: this.mode === 'weekly' ? 'weekly reply' : 'chat reply'
    });
  }
}

export default function deepSeekServiceTest() {
  describe('deepSeekServiceTest', () => {
    it('chat should use the unauthenticated api path', 0, async () => {
      let client: MemoryDeepSeekApiClient = new MemoryDeepSeekApiClient();
      client.mode = 'chat';
      setDeepSeekApiClient(client);

      let reply: string = await deepSeekService.chat(sampleMessages());

      expect(reply).assertEqual('chat reply');
      expect(client.lastPath).assertEqual('/ai/chat');
      expect(client.lastAuthToken).assertEqual('');
    });

    it('weeklyReport should send the auth token through postWithToken', 0, async () => {
      let client: MemoryDeepSeekApiClient = new MemoryDeepSeekApiClient();
      client.mode = 'weekly';
      setDeepSeekApiClient(client);

      let reply: string = await deepSeekService.weeklyReport({
        authToken: 'server-token',
        summary: 'weekly summary',
        confidenceScore: 80,
        confidenceLabel: 'high'
      });

      expect(reply).assertEqual('weekly reply');
      expect(client.lastPath).assertEqual('/ai/weekly-report');
      expect(client.lastAuthToken).assertEqual('server-token');
      expect(client.lastBody).assertContain('weekly summary');
      expect(client.lastBody).assertContain('confidenceScore');
    });
  });
}

function sampleMessages(): DeepSeekMessage[] {
  return [
    {
      role: 'user',
      content: 'hello'
    }
  ];
}
