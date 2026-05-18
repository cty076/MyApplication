import { describe, it, expect } from '@ohos/hypium';
import { SessionRecoveryResult, buildSessionRecoveryResult } from '../main/ets/models/SessionRecoveryController';

export default function sessionRecoveryControllerTest() {
  describe('sessionRecoveryControllerTest', () => {
    it('buildSessionRecoveryResult should restore authenticated session for a valid token', 0, () => {
      let result: SessionRecoveryResult = buildSessionRecoveryResult(true, 'server-token', true);

      expect(result.shouldRestoreSession).assertTrue();
      expect(result.authToken).assertEqual('server-token');
      expect(result.shouldClearToken).assertFalse();
    });

    it('buildSessionRecoveryResult should clear invalid stored token but keep local auth context', 0, () => {
      let result: SessionRecoveryResult = buildSessionRecoveryResult(true, 'expired-token', false);

      expect(result.shouldRestoreSession).assertFalse();
      expect(result.authToken).assertEqual('');
      expect(result.shouldClearToken).assertTrue();
    });

    it('buildSessionRecoveryResult should ignore token when local auth was not persisted', 0, () => {
      let result: SessionRecoveryResult = buildSessionRecoveryResult(false, 'server-token', true);

      expect(result.shouldRestoreSession).assertFalse();
      expect(result.authToken).assertEqual('');
      expect(result.shouldClearToken).assertFalse();
    });

    it('buildSessionRecoveryResult should treat trimmed empty token as clearable when marked invalid', 0, () => {
      let result: SessionRecoveryResult = buildSessionRecoveryResult(true, '', false);

      expect(result.shouldRestoreSession).assertFalse();
      expect(result.authToken).assertEqual('');
      expect(result.shouldClearToken).assertFalse();
    });
  });
}
