function buildWeeklyReportMessages(authUser, week) {
  const safeWeek = week && typeof week === 'object' ? week : {};

  return [
    {
      role: 'system',
      content: '你是一名健康管理助手，请基于用户提供的一周数据生成简洁、鼓励性的周报。'
    },
    {
      role: 'user',
      content: `请根据以下一周数据生成周报：${JSON.stringify({
        user: {
          id: authUser?.id,
          name: authUser?.name,
          goalText: authUser?.goalText
        },
        week: safeWeek
      })}`
    }
  ];
}

module.exports = {
  buildWeeklyReportMessages
};
