export interface SessionRecoveryResult {
  shouldRestoreSession: boolean;
  authToken: string;
  shouldClearToken: boolean;
}

export function buildSessionRecoveryResult(hadLocalAuth: boolean, token: string, tokenValid: boolean): SessionRecoveryResult {
  let safeToken: string = token.trim();
  if (!hadLocalAuth) {
    return {
      shouldRestoreSession: false,
      authToken: '',
      shouldClearToken: false
    };
  }

  if (safeToken.length > 0 && tokenValid) {
    return {
      shouldRestoreSession: true,
      authToken: safeToken,
      shouldClearToken: false
    };
  }

  return {
    shouldRestoreSession: false,
    authToken: '',
    shouldClearToken: safeToken.length > 0
  };
}
