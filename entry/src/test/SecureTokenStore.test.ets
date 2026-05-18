import { describe, it, expect } from '@ohos/hypium';
import common from '@ohos.app.ability.common';
import { SecureTokenStore, setSecureTokenStore, secureTokenStore } from '../main/ets/services/SecureTokenStore';

class MemoryTokenStore implements SecureTokenStore {
  token: string = '';

  async load(_context: common.Context): Promise<string> {
    return this.token;
  }

  async save(_context: common.Context, token: string): Promise<void> {
    this.token = token;
  }

  async clear(_context: common.Context): Promise<void> {
    this.token = '';
  }
}

export default function secureTokenStoreTest() {
  describe('secureTokenStoreTest', () => {
    it('delegating secure token store should save load and clear through the active implementation', 0, async () => {
      let store: MemoryTokenStore = new MemoryTokenStore();
      setSecureTokenStore(store);

      await secureTokenStore.save({} as common.Context, 'server-token');
      let loaded: string = await secureTokenStore.load({} as common.Context);
      await secureTokenStore.clear({} as common.Context);
      let cleared: string = await secureTokenStore.load({} as common.Context);

      expect(loaded).assertEqual('server-token');
      expect(cleared).assertEqual('');
    });
  });
}
