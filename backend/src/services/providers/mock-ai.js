async function chat(messages) {
  const latestUserMessage = Array.isArray(messages)
    ? [...messages].reverse().find((message) => message?.role === 'user' && typeof message?.content === 'string')
    : null;

  const suffix = latestUserMessage?.content?.trim() ? ` ${latestUserMessage.content.trim()}` : '';
  return `Mock AI reply:${suffix}`.trim();
}

module.exports = {
  chat
};
