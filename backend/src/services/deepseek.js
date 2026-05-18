const deepseekProvider = require('./providers/deepseek');

async function chatWithDeepSeek(messages) {
  return deepseekProvider.chat(messages);
}

module.exports = {
  chatWithDeepSeek
};
