import common from '@ohos.app.ability.common';
import appAccount from '@ohos.account.appAccount';

export interface SecureTokenStore {
  load(context: common.Context): Promise<string>;
  save(context: common.Context, token: string): Promise<void>;
  clear(context: common.Context): Promise<void>;
}

const SECURE_ACCOUNT_NAME: string = 'health_app_session';
const SECURE_CREDENTIAL_TYPE: string = 'auth_token';

class AppAccountSecureTokenStore implements SecureTokenStore {
  private manager = appAccount.createAppAccountManager();

  async load(context: common.Context): Promise<string> {
    try {
      return (await this.manager.getCredential(SECURE_ACCOUNT_NAME, SECURE_CREDENTIAL_TYPE)).trim();
    } catch (error) {
      return '';
    }
  }

  async save(context: common.Context, token: string): Promise<void> {
    let safeToken: string = token.trim();
    if (safeToken.length === 0) {
      await this.clear(context);
      return;
    }

    try {
      try {
        await this.manager.createAccount(SECURE_ACCOUNT_NAME);
      } catch (error) {
      }
      await this.manager.setCredential(SECURE_ACCOUNT_NAME, SECURE_CREDENTIAL_TYPE, safeToken);
    } catch (error) {
    }
  }

  async clear(context: common.Context): Promise<void> {
    try {
      await this.manager.deleteCredential(SECURE_ACCOUNT_NAME, SECURE_CREDENTIAL_TYPE);
    } catch (error) {
    }
  }
}

let activeSecureTokenStore: SecureTokenStore = new AppAccountSecureTokenStore();

export function setSecureTokenStore(store: SecureTokenStore): void {
  activeSecureTokenStore = store;
}

class DelegatingSecureTokenStore implements SecureTokenStore {
  async load(context: common.Context): Promise<string> {
    return activeSecureTokenStore.load(context);
  }

  async save(context: common.Context, token: string): Promise<void> {
    await activeSecureTokenStore.save(context, token);
  }

  async clear(context: common.Context): Promise<void> {
    await activeSecureTokenStore.clear(context);
  }
}

export const secureTokenStore: SecureTokenStore = new DelegatingSecureTokenStore();
