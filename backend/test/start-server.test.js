const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('path');
const net = require('node:net');

const configPath = path.join(__dirname, '..', 'src', 'config.js');
const indexPath = path.join(__dirname, '..', 'src', 'index.js');

test('startServer should listen on the configured localhost port', async (t) => {
  const previousEnv = {
    PORT: process.env.PORT,
    HOST: process.env.HOST
  };

  process.env.PORT = String(await findFreePort());
  process.env.HOST = '127.0.0.1';

  delete require.cache[configPath];
  delete require.cache[indexPath];

  const { startServer } = require(indexPath);
  const server = await startServer();

  t.after(() => {
    server.close();
    for (const [key, value] of Object.entries(previousEnv)) {
      if (value === undefined) {
        delete process.env[key];
      } else {
        process.env[key] = value;
      }
    }
    delete require.cache[configPath];
    delete require.cache[indexPath];
  });

  const address = server.address();
  assert.equal(address.address, '127.0.0.1');
  assert.equal(address.port, Number(process.env.PORT));
});

test('config should default HOST to 0.0.0.0 for simulator reachability', async (t) => {
  const previousEnv = {
    HOST: process.env.HOST
  };

  delete process.env.HOST;
  delete require.cache[configPath];

  const config = require(configPath);

  t.after(() => {
    if (previousEnv.HOST === undefined) {
      delete process.env.HOST;
    } else {
      process.env.HOST = previousEnv.HOST;
    }
    delete require.cache[configPath];
  });

  assert.equal(config.host, '0.0.0.0');
});

function findFreePort() {
  return new Promise((resolve, reject) => {
    const probe = net.createServer();
    probe.listen(0, '127.0.0.1', () => {
      const address = probe.address();
      const port = typeof address === 'object' && address ? address.port : 0;
      probe.close((error) => {
        if (error) {
          reject(error);
          return;
        }
        resolve(port);
      });
    });
    probe.on('error', reject);
  });
}
