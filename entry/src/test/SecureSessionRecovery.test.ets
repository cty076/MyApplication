import { describe, it, expect } from '@ohos/hypium';
import common from '@ohos.app.ability.common';
import { AppSessionState } from '../main/ets/models/AppState';
import { SecureTokenStore, setSecureTokenStore } from '../main/ets/services/SecureTokenStore';
import { SecureSessionLoadResult, loadSecureSessionRecovery, resolveSecureSessionRecovery } from '../main/ets/models/SecureSessionRecovery';

function buildSession(isAuthenticated: boolean): AppSessionState {
  return {
    isAuthenticated: isAuthenticated,
    authMode: 'login',
    authHint: 'welcome back',
    authProvider: 'local',
    loginEmail: 'alice@example.com',
    needsOnboarding: false,
    onboardingName: '',
    onboardingGender: '',
    onboardingAge: '',
    onboardingHeight: '',
    onboardingCurrentWeight: '',
    onboardingTargetWeight: '',
    onboardingWeeklyTarget: ''
  };
}

class WhitespaceTokenStore implements SecureTokenStore {
  clearCount: number = 0;

  async load(context: common.Context): Promise<string> {
    return '   ';
  }

  async save(context: common.Context, token: string): Promise<void> {
  }

  async clear(context: common.Context): Promise<void> {
    this.clearCount += 1;
  }
}

class ThrowingLoadTokenStore implements SecureTokenStore {
  async load(context: common.Context): Promise<string> {
    throw new Error('load failed');
  }

  async save(context: common.Context, token: string): Promise<void> {
  }

  async clear(context: common.Context): Promise<void> {
  }
}

export default function secureSessionRecoveryTest() {
  describe('secureSessionRecoveryTest', () => {
    it('resolveSecureSessionRecovery should mark whitespace-only stored token as clearable', 0, () => {
      let result: SecureSessionLoadResult = resolveSecureSessionRecovery(buildSession(true), '   ');

      expect(result.recovery.shouldRestoreSession).assertFalse();
      expect(result.recovery.authToken).assertEqual('');
      expect(result.shouldClearStoredToken).assertTrue();
    });

    it('resolveSecureSessionRecovery should restore session for trimmed non-empty stored token', 0, () => {
      let result: SecureSessionLoadResult = resolveSecureSessionRecovery(buildSession(true), ' server-token ');

      expect(result.recovery.shouldRestoreSession).assertTrue();
      expect(result.recovery.authToken).assertEqual('server-token');
      expect(result.shouldClearStoredToken).assertFalse();
    });

    it('loadSecureSessionRecovery should load and clear whitespace-only stored token through secure store seam', 0, async () => {
      let store: WhitespaceTokenStore = new WhitespaceTokenStore();
      setSecureTokenStore(store);

      let result = await loadSecureSessionRecovery({} as common.Context, buildSession(true));

      expect(result.shouldRestoreSession).assertFalse();
      expect(result.authToken).assertEqual('');
      expect(result.shouldClearToken).assertFalse();
      expect(store.clearCount).assertEqual(1);
    });

    it('loadSecureSessionRecovery should return conservative recovery when secure store load throws', 0, async () => {
      setSecureTokenStore(new ThrowingLoadTokenStore());

      let result = await loadSecureSessionRecovery({} as common.Context, buildSession(true));

      expect(result.shouldRestoreSession).assertFalse();
      expect(result.authToken).assertEqual('');
      expect(result.shouldClearToken).assertFalse();
    });
  });
}
