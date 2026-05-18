const config = require('../config');
const deepseekProvider = require('./providers/deepseek');
const mockAiProvider = require('./providers/mock-ai');

function resolveProvider() {
  const providerName = String(config.ai?.provider || 'deepseek').trim().toLowerCase();

  if (providerName === 'deepseek') {
    return deepseekProvider;
  }

  if (providerName === 'mock') {
    return mockAiProvider;
  }

  throw new Error(`AI provider is not supported: ${providerName}`);
}

async function chatWithAi(messages) {
  const provider = resolveProvider();
  return provider.chat(Array.isArray(messages) ? messages : []);
}

module.exports = {
  chatWithAi
};
