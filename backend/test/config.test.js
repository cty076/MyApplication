const test = require('node:test');
const assert = require('node:assert/strict');

test('default backend port avoids the local Windows excluded range', () => {
  const previousPort = process.env.PORT;
  process.env.PORT = '';

  const configPath = require.resolve('../src/config');
  delete require.cache[configPath];
  const config = require('../src/config');

  if (previousPort === undefined) {
    delete process.env.PORT;
  } else {
    process.env.PORT = previousPort;
  }
  delete require.cache[configPath];

  assert.equal(config.port, 5217);
});

test('invalid backend port falls back to the default port', () => {
  const previousPort = process.env.PORT;
  process.env.PORT = 'abc';

  const configPath = require.resolve('../src/config');
  delete require.cache[configPath];
  const config = require('../src/config');

  if (previousPort === undefined) {
    delete process.env.PORT;
  } else {
    process.env.PORT = previousPort;
  }
  delete require.cache[configPath];

  assert.equal(config.port, 5217);
});
