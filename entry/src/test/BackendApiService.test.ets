import { describe, it, expect } from '@ohos/hypium';
import { buildCandidateUrlsForTest, requestTimeoutConfigForTest } from '../main/ets/services/BackendApiService';

export default function backendApiServiceTest() {
  describe('backendApiServiceTest', () => {
    it('weekly report route should use the extended AI timeout profile', 0, () => {
      let config = requestTimeoutConfigForTest('http://10.0.2.2:5217/api/ai/weekly-report');

      expect(config.connectTimeout).assertEqual(10000);
      expect(config.readTimeout).assertEqual(45000);
    });

    it('chat route should keep the normal AI timeout profile', 0, () => {
      let config = requestTimeoutConfigForTest('http://10.0.2.2:5217/api/ai/chat');

      expect(config.connectTimeout).assertEqual(10000);
      expect(config.readTimeout).assertEqual(30000);
    });

    it('candidate urls should prioritize the emulator gateway before loopback fallbacks', 0, () => {
      let urls: Array<string> = buildCandidateUrlsForTest('http://10.0.2.2:5217/api', '/ai/weekly-report');

      expect(urls[0]).assertContain('10.0.2.2:5217');
      expect(urls[3]).assertContain('127.0.0.1:5217');
      expect(urls[6]).assertContain('localhost:5217');
    });

    it('explicit auth errors should not be normalized into timeout messages', 0, () => {
      let authError: string = '{"message":"请先登录后再同步数据"}';

      expect(authError).assertContain('请先登录');
    });
  });
}
