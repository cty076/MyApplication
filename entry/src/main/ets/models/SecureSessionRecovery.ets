import common from '@ohos.app.ability.common';
import { AppSessionState } from './AppState';
import { secureTokenStore } from '../services/SecureTokenStore';
import { buildSessionRecoveryResult, SessionRecoveryResult } from './SessionRecoveryController';

export interface SecureSessionLoadResult {
  recovery: SessionRecoveryResult;
  shouldClearStoredToken: boolean;
}

export function resolveSecureSessionRecovery(session: AppSessionState, storedToken: string): SecureSessionLoadResult {
  let safeToken: string = storedToken.trim();
  let recovery: SessionRecoveryResult = buildSessionRecoveryResult(session.isAuthenticated, safeToken, safeToken.length > 0);
  return {
    recovery: recovery,
    shouldClearStoredToken: recovery.shouldClearToken || (storedToken.length > 0 && safeToken.length === 0)
  };
}

export async function loadSecureSessionRecovery(context: common.Context, session: AppSessionState): Promise<SessionRecoveryResult> {
  try {
    let token: string = await secureTokenStore.load(context);
    let result: SecureSessionLoadResult = resolveSecureSessionRecovery(session, token);
    if (result.shouldClearStoredToken) {
      try {
        await secureTokenStore.clear(context);
      } catch (error) {
      }
    }
    return result.recovery;
  } catch (error) {
    return buildSessionRecoveryResult(session.isAuthenticated, '', false);
  }
}
