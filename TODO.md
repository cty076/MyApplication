# TODO / Project Handoff

> 写给下一位接手这个项目的 API provider / AI coding 工具�? 
> 当前项目�?HarmonyOS ArkTS 健康记录 App + Node.js Express 后端 + Web 原型�? 
> 最近一次已知提交：`6ccdeb5 refactor: omit auth token from persisted state`�? 
> 端口：后端默�?`5217`，不要轻易改�?`3100`，这�?Windows 机器�?`3100` 曾出�?`EACCES`�?
---

## 0. 接手后先做这几件�?
- [ ] 运行 `git status --short`，确认工作区是否干净�?- [ ] 运行 `git log -5 --oneline`，确认是否至少包含这些提交：
  - `6ccdeb5 refactor: omit auth token from persisted state`
  - `a56b9af refactor: extract ai conversation helpers`
  - `45ea70d refactor: extract ai prompt builders`
  - `cfd3533 feat: make ai suggestions context aware`
  - `ea36063 feat: add daily record completion summary`
- [ ] 先读这些文件，不要直接改 `Index.ets`�?  - `README.md`
  - `backend/README.md`
  - `backend/src/index.js`
  - `backend/src/config.js`
  - `backend/src/services/deepseek.js`
  - `backend/src/services/doubao.js`
  - `entry/src/main/ets/pages/Index.ets`
  - `entry/src/main/ets/models/AppState.ets`
  - `entry/src/main/ets/models/AiPromptBuilders.ets`
  - `entry/src/main/ets/models/AiConversation.ets`
- [ ] 验证构建�?  - 前端测试：在项目根目录运�?`.\test-app.bat` �?`.\run-hvigor.bat test`
  - 前端构建：在项目根目录运�?`.\build-app.bat`
  - 后端：进�?`backend` 后运�?`npm test`
- [ ] 注意：PowerShell 里直�?`Get-Content README.md` 可能显示乱码，优先相信文件本身编码，必要时用编辑器打开�?
---

## 1. 项目当前结构

### 1.1 HarmonyOS 客户�?
- 入口页面：`entry/src/main/ets/pages/Index.ets`
- 当前 `Index.ets` 仍然很大：约 6896 行�?25KB�?- 已经拆出的页面模块：
  - `entry/src/main/ets/pages/modules/AuthModule.ets`
  - `entry/src/main/ets/pages/modules/RecordModule.ets`
  - `entry/src/main/ets/pages/modules/AiModule.ets`
  - `entry/src/main/ets/pages/modules/ProfileModule.ets`
- 已经拆出的模�?helper�?  - `AiConversation.ets`：AI 聊天消息数组处理、思考中占位、DeepSeek message payload�?  - `AiPromptBuilders.ets`：AI system prompt �?AI 周报 prompt�?  - `AiSuggestions.ets`：AI 快捷建议�?  - `AuthSessionPersistence.ets`：普�?Preferences 持久化时移除 token�?  - `FeatureInsights.ets`：趋势日历、智能提醒、目标调整、成就积分、CSV 导出、收藏食物、体重记�?helper�?  - `RecordInsights.ets`：每日记录完成度�?  - `WaterInsights.ets`：饮水目标、饮水记录展示�?  - `MealInsights.ets`：餐食热量统计�?  - `ExerciseInsights.ets`：运动统计�?  - `WeightPlan.ets`：体重计划、进度、目标体重�?  - `ProfileInsights.ets`：个人中心展示文案和统计�?  - `TrendDetails.ets`：趋势日历详情文案�?  - `IconResolvers.ets`：图标资源映射�?
### 1.2 Node.js 后端

- 入口：`backend/src/index.js`
- 配置：`backend/src/config.js`
- 用户�?token：`backend/src/lib/users.js`
- 用户云端状态：`backend/src/lib/user-state.js`
- AI 对话服务入口：`backend/src/services/ai-provider.js`
- DeepSeek 兼容入口：`backend/src/services/deepseek.js`
- 食物拍照识别：`backend/src/services/doubao.js`
- 薄荷食物搜索：`backend/src/services/boohee.js`
- 测试�?  - `backend/test/auth.test.js`
  - `backend/test/auth-me.test.js`
  - `backend/test/ai-provider.test.js`
  - `backend/test/ai-routes.test.js`
  - `backend/test/weekly-report.test.js`
  - `backend/test/user-state.test.js`

### 1.3 Web 原型

- 目录：`prototype/`
- 它是设计/交互原型，不�?HarmonyOS 生产代码�?- 如果要参�?UI，先读：
  - `prototype/src/app/pages/Home.tsx`
  - `prototype/src/app/pages/AIAssistant.tsx`
  - `prototype/src/app/components/QuickRecord.tsx`
  - `prototype/src/app/components/WeightInput.tsx`
  - `prototype/src/app/components/ExerciseRecord.tsx`

---

## 2. API provider 更换重点

当前客户端不直接保存第三�?API key，所有外�?API 都通过后端代理。这是好事。换 API provider 时优先改后端，不要把 key 放回 ArkTS 客户端�?
### 2.1 当前外部服务清单

- [ ] AI 对话�?  - 当前后端文件：`backend/src/services/deepseek.js`
  - 当前环境变量�?    - `DEEPSEEK_API_KEY`
    - `DEEPSEEK_MODEL`
    - `DEEPSEEK_API_URL`
  - 当前路由：`POST /api/ai/chat`
  - 当前客户端入口：`entry/src/main/ets/services/DeepSeekService.ets`
  - 当前 prompt 构造：`entry/src/main/ets/models/AiPromptBuilders.ets`

- [ ] 食物图片识别�?  - 当前后端文件：`backend/src/services/doubao.js`
  - 当前环境变量�?    - `DOUBAO_API_KEY`
    - `DOUBAO_ENDPOINT_ID`
    - `DOUBAO_API_URL`
  - 当前路由：`POST /api/ai/vision/food`
  - 当前客户端入口：`entry/src/main/ets/services/DoubaoVisionService.ets`

- [ ] 食物搜索�?  - 当前后端文件：`backend/src/services/boohee.js`
  - 当前环境变量�?    - `BOOHEE_BASE_URL`
    - `BOOHEE_APP_ID`
    - `BOOHEE_APP_KEY`
  - 当前路由：`GET /api/foods/search`
  - 当前客户端入口：`entry/src/main/ets/services/BooheeFoodService.ets`

### 2.2 建议�?provider 切换方案

- [ ] 不要�?`DeepSeekService.ets` 改成直连�?provider。它应该继续只请�?`/api/ai/chat`�?- [ ] 在后端新建通用 AI provider 层，例如�?  - `backend/src/services/ai-provider.js`
  - `backend/src/services/providers/deepseek.js`
  - `backend/src/services/providers/openai-compatible.js`
  - `backend/src/services/providers/mock-ai.js`
- [ ] 后端配置改成通用命名�?  - `AI_PROVIDER=deepseek | openai-compatible | mock`
  - `AI_API_KEY=...`
  - `AI_API_URL=...`
  - `AI_MODEL=...`
  - 保留旧的 `DEEPSEEK_*` 作为兼容 fallback�?- [ ] `backend/src/index.js` 不应直接 `require('./services/deepseek')`，应该改�?`require('./services/ai-provider')`�?- [ ] `POST /api/ai/chat` 的入参和返回保持不变�?  - 入参：`{ messages: [{ role, content }] }`
  - 返回：`{ reply: string }`
  - 这样 HarmonyOS 客户端不用改�?- [ ] �?provider 的错误信息必须规范化为中文：
  - key 未配置：`服务端未配置 AI API Key`
  - 上游 401/403：`AI 服务鉴权失败，请检查服务端 API Key`
  - 上游 429：`AI 服务请求过于频繁，请稍后重试`
  - 上游 5xx：`AI 服务暂时不可用，请稍后重试`
  - 空回复：`AI 服务返回了空内容`
- [ ] 保留重试机制�?  - 仅对 429�?xx、网络异常重试�?  - 不要�?400�?01�?03 重试�?  - 当前 `deepseek.js` �?3 次重试，可以迁移为通用 helper�?- [ ] �?provider 层补 Node 测试�?  - 未配�?key 时返回明确错误�?  - 上游�?choices 时返回空内容错误�?  - 429 �?5xx 至少重试一次�?  - `/api/ai/chat` 仍返�?`{ reply }`�?
### 2.3 建议的文件改动顺�?
1. [ ] 新建 `backend/src/services/ai-provider.js`，先包住现有 DeepSeek 行为�?2. [ ] 新建 `backend/src/services/providers/deepseek.js`，把 `deepseek.js` 内容迁进去�?3. [ ] 暂时保留 `backend/src/services/deepseek.js`，让�?re-export �?provider，避免一次性改太大�?4. [ ] �?`backend/src/index.js`，从 `ai-provider` 调用 `chatWithAi`�?5. [ ] �?`backend/src/config.js`，加�?`ai` 通用配置，同时兼�?`deepseek` 老配置�?6. [ ] �?`backend/test/ai-provider.test.js`�?7. [ ] �?`cd backend && npm test`�?8. [ ] �?`.\build-app.bat`，确认客户端不受影响�?9. [ ] 更新 `README.md` �?`backend/README.md` 的环境变量说明�?
---

## 3. 当前安全状态与后续安全 TODO

### 3.1 已修过的安全问题

- [x] `/api/auth/profile` 已经�?`requireAuth`�?- [x] `/api/auth/onboarding` 已经�?`requireAuth`�?- [x] `/api/auth/password` 已经�?`requireAuth`�?- [x] `/api/user/state` 已经�?`requireAuth`�?- [x] token 已经从旧的可伪�?base64 改成 HMAC + exp�?- [x] 普�?Preferences 持久化时不再写出 `authToken` 字段�?
### 3.2 还需要继续做

- [ ] 真实安全存储�?  - 现在 `authToken` 只在内存里；重启后登录态会丢�?  - 下一步需要用 HarmonyOS 更安全的凭据/密钥存储保存 token�?  - 不要再把 token 放进 `AppPersistentState`�?- [ ] 登录态恢复：
  - 实现安全 token store 后，启动时从 token store 读取 token�?  - 读取 token 后调�?`/api/auth/me` �?`/api/user/state` 校验 token 是否还有效�?- [x] 后端增加 `/api/auth/me`�?  - 输入：Bearer token�?  - 输出：当前用户信息�?  - 用途：客户端启动后恢复登录态�?- [ ] 后端生产环境 secret 检查：
  - 当前 `AUTH_TOKEN_SECRET` �?dev fallback：`myapplication-dev-token-secret`�?  - 生产环境必须禁止使用默认 secret�?- [ ] 限流�?  - 登录、注册、AI 对话、图片识别都需�?rate limit�?  - 先做内存限流即可，后续可�?Redis�?- [ ] 输入大小限制�?  - 当前 `express.json({ limit: '10mb' })`�?  - 图片识别接口要明确限�?base64 大小�?mime type�?
---

## 4. Index.ets 重构 TODO

`Index.ets` 仍然是最大风险点。不要一次性“大重构”，建议继续小步提取，每次只抽一个领域，跑构建，提交�?
### 4.1 优先�?P0：饮水控制器（已完成�?
原因：饮水记录之前多次出现“完成后回记录页还是 0ml / 刷新状�?/ 滚动位置”的问题，说明它值得独立测试�?
- [x] 新建 `entry/src/main/ets/models/WaterRecordController.ets`�?- [x] 新建 `entry/src/test/WaterRecordController.test.ets`�?- [x] �?`Index.ets` 抽出纯逻辑�?  - `appendWaterDraft`
  - `removeWaterDraftDigit`
  - `clearWaterDraft`
  - `syncWaterIntake`
  - `refreshWaterCardState`
  - `saveWaterIntake` 里的记录构造逻辑
- [ ] 保留 UI 状态赋值在 `Index.ets`，不要先�?ArkUI sheet�?- [ ] 必测场景�?  - 输入 `350` 并保存后，今日总饮水增加�?  - 保存�?`waterCardValueText` 不是 `0 ml`�?  - 切换日期时只统计当天饮水�?  - 删除/清空输入不会生成无效记录�?  - 非法输入给出错误文案�?- [ ] 特别注意：修饮水时不要破�?`recordScrollOffset` �?`refreshRecordModuleKeepingScroll()`，之前这里反复出过回到顶部的问题�?
### 4.2 优先�?P0：体重控制器（已完成�?
原因：之前出现过“当前体重改了，但体重管理方�?本周减重/半圆条不刷新”�?
- [x] 新建 `entry/src/main/ets/models/WeightRecordController.ets`�?- [x] 新建 `entry/src/test/WeightRecordController.test.ets`�?- [x] 抽出这些逻辑�?  - 创建/更新今日体重记录�?  - 根据 `weightRecords` 重新计算 `weekLoss`�?  - 保存体重后统一刷新�?    - `weight`
    - `weightDraft`
    - `weightUpdateTime`
    - `weekLoss`
    - 体重计划半圆进度
- [ ] 必测场景�?  - 今日第一次记录体重�?  - 今日再次修改体重�?  - 本周第一条体重和今天体重差值改变后 `weekLoss` 更新�?  - 体重单位从斤输入时转换正确�?  - 极端值被 clamp�?
### 4.3 优先�?P1：餐食控制器（已完成�?
- [x] 新建 `entry/src/main/ets/models/MealRecordController.ets`�?- [x] 新建 `entry/src/test/MealRecordController.test.ets`�?- [x] 抽出逻辑�?  - 手动添加食物�?  - 搜索结果添加为餐食�?  - 拍照识别结果分配到餐次�?  - 按餐次计算热量�?  - 收藏食物更新/删除/再次添加�?- [ ] 必测场景�?  - 早餐/午餐/晚餐/加餐分别统计�?  - 修改餐食记录后总热量同步�?  - 拍照识别结果保存后清空分配状态�?  - 收藏食物热量纠偏后，下次添加使用新热量�?
### 4.4 优先�?P1：运动控制器（已完成�?
- [x] 新建 `entry/src/main/ets/models/ExerciseRecordController.ets`�?- [x] 新建 `entry/src/test/ExerciseRecordController.test.ets`�?- [x] 抽出逻辑�?  - 运动分类筛选�?  - 运动搜索�?  - 按时长计算消耗�?  - 保存运动记录�?  - 周运动柱状图数据�?- [ ] 必测场景�?  - 选择运动后默认时长合理�?  - 修改时长后消耗更新�?  - 保存后本周运动统计更新�?
### 4.5 优先�?P2：个人中心控制器（已完成�?
- [x] 新建 `entry/src/main/ets/models/ProfileController.ets`�?- [x] 抽出�?  - 偏好开关�?  - 权益刷新�?  - 积分奖励�?  - 目标计划保存�?  - 反馈跳转 AI�?  - 修改密码表单校验�?- [ ] 修改个人信息时确保：
  - 本地 profile 更新�?  - 后端 `/api/auth/profile` 更新�?  - 远端 `/api/user/state` 同步�?
### 4.6 优先�?P2：ArkUI builder 继续拆分

在控制器拆完之前，不建议大规模拆 UI。等纯逻辑稳定后再拆�?
- [ ] `WaterRecordSheet.ets`
- [ ] `WeightInputSheet.ets`
- [ ] `MealRecordSheet.ets`
- [ ] `ExerciseRecordSheet.ets`
- [ ] `TrendCalendarSection.ets`
- [ ] `ProfileDetailSheet.ets`

---

## 5. 功能完善 TODO

### 5.1 趋势日历

当前已有趋势日历和按日详情�?
- [ ] 增加“上一�?/ 下一月”切换�?- [ ] 点某一天后展示完整记录列表�?  - 饮食明细
  - 饮水明细
  - 运动明细
  - 体重记录
- [ ] 增加空状态文案：这一天还没有记录�?- [ ] 增加“复制这一天饮食到今天”快捷操作�?- [ ] 增加“导出当前月�?CSV”�?
### 5.2 AI 周报升级

当前已有 `buildWeeklyReportPrompt()`�?
- [ ] 加入最�?7 天逐日数据，而不是只给当前累计数据�?- [x] 后端新增 `/api/ai/weekly-report`，由后端组装上下文，前端只提交数据�?- [ ] 周报结构固定为：
  - 做得好的地方
  - 风险提醒
  - 下周目标
  - 饮食建议
  - 运动建议
  - 饮水建议
- [ ] 周报返回后保存到本地历史，个人中心可查看最近一次周报�?- [ ] 周报失败时保�?prompt 或错误详情，方便调试 provider�?
### 5.3 智能提醒

当前已有 `buildSmartReminders()`�?
- [ ] 增加提醒类型字段，不只用 title 区分�?- [ ] 支持用户在个人中心开关：
  - 饮水提醒
  - 晚餐未记录提�?  - 连续未称重提�?  - 周报提醒
- [ ] 接入 HarmonyOS 本地通知�?- [ ] 通知不要打扰：默�?22:00 后不再推�?- [ ] 如果用户当天已经完成目标，不重复提醒�?
### 5.4 食物收藏与纠�?
当前已有收藏、编辑、删�?helper�?
- [ ] 收藏食物增加“常用餐次”�?- [ ] 收藏食物增加“最�?7 天使用次数”�?- [ ] 搜索结果添加后询问是否收藏�?- [ ] 拍照识别结果手动纠偏后可一键收藏�?- [ ] 收藏卡片支持“一键添加到早餐/午餐/晚餐/加餐”�?
### 5.5 目标计划自动调整

当前已有 `buildGoalAdjustment()`�?
- [ ] 用最�?7 天体重趋势计算建议，而不是只�?`weekLoss`�?- [ ] 根据用户目标周减重自动调整：
  - 今日还可吃多�?  - 建议运动�?  - 是否需要恢复日
- [ ] 如果减重过快，提示健康风险�?- [ ] 如果连续几天没有体重，降低建议置信度�?
### 5.6 成就/积分体系

当前已有每日成就积分展示�?
- [ ] 积分真正累计�?`profilePoints`�?- [ ] 防止重复领取同一天同一成就�?- [ ] 增加成就表：
  - 连续 3 天记�?  - 连续 7 天记�?  - 饮水达标
  - 三餐完整
  - 完成运动
  - 一周称�?3 �?- [ ] 个人中心权益和积分挂钩，不要只是静态文案�?
### 5.7 数据导出/备份

当前已有 CSV 预览�?
- [ ] 增加“复�?CSV 到剪贴板”�?- [ ] 增加“保存到文件”�?- [ ] 增加 JSON 备份导出/导入�?- [ ] 远端 `/api/user/state` 增加版本迁移�?- [ ] 后端保存用户状态时�?schema 校验�?
---

## 6. 后端 TODO

### 6.1 API provider 抽象

- [ ] �?`ai-provider` 通用层，见第 2 节�?- [ ] �?provider 写单元测试�?- [ ] README 更新为通用 `AI_*` 环境变量�?- [ ] 保留 DeepSeek 兼容配置至少一个版本�?
### 6.2 路由拆分

当前 `backend/src/index.js` 仍然直接放所有路由�?
- [ ] 新建 `backend/src/routes/auth.js`�?- [ ] 新建 `backend/src/routes/user-state.js`�?- [ ] 新建 `backend/src/routes/ai.js`�?- [ ] 新建 `backend/src/routes/foods.js`�?- [ ] 新建 `backend/src/middleware/auth.js`�?- [ ] 新建 `backend/src/middleware/error-handler.js`�?- [ ] `index.js` 只保�?app 初始化、middleware、listen�?
### 6.3 数据存储

当前后端使用 JSON 文件�?
- [ ] �?`backend/data` �?`.gitignore` 确认不提交用户数据�?- [ ] 增加数据备份机制：写入前保留 `.bak`�?- [ ] 增加写入锁，避免并发请求覆盖 JSON�?- [ ] 长期建议�?SQLite�?
### 6.4 测试补齐

- [ ] `POST /api/auth/onboarding` 需要测试：
  - �?token 401�?  - body.email 指向别人时不会改别人�?- [ ] `POST /api/auth/password` 需要测试：
  - �?token 401�?  - 原密码错误�?  - 新密码太短�?- [ ] `POST /api/ai/chat` 需要测试：
  - provider 未配置�?  - provider 返回空内容�?  - provider 错误映射�?- [ ] `POST /api/ai/vision/food` 需要测试：
  - 未配�?provider�?  - base64 为空�?  - JSON 解析 fallback�?- [ ] `GET /api/foods/search` 需要测试：
  - 空关键词返回空数组�?  - token 刷新逻辑�?
---

## 7. 客户�?TODO

### 7.1 登录态和安全存储

- [ ] 新建安全 token store�?- [ ] 登录成功后写入安�?token store�?- [ ] 退出登录时清除安全 token store�?- [ ] 启动时读�?token，调用后端校验�?- [ ] token 失效后：
  - 清除本地 token�?  - 保留本地健康数据�?  - 提示重新登录�?
### 7.2 后端地址配置

当前：`entry/src/main/ets/config/BackendConfig.ets`

- [ ] 增加开发环境切换：
  - 模拟器：`http://10.0.2.2:5217/api`
  - 本机浏览/部分环境 fallback：`127.0.0.1`、`localhost`
  - 真机：局域网 IP
- [ ] 在设置页增加“后端连接测试”�?- [ ] 连接失败时显示当前正在请求的 base URL�?
### 7.3 错误提示

- [ ] 检查所有中文错误文案是否乱码�?- [ ] 重点文件�?  - `entry/src/main/ets/services/DeepSeekService.ets`
  - `entry/src/main/ets/services/DoubaoVisionService.ets`
  - `backend/src/services/doubao.js`
  - `backend/src/services/boohee.js`
- [ ] `backend/src/services/doubao.js` 里仍有疑似乱码文案，必须修�?- [ ] README 当前在某些终端显示乱码，确认文件编码并必要时重写�?
### 7.4 ArkTS 单测执行

当前 `entry/src/test/*.test.ets` 已经有不�?Hypium 测试，命令行验证也已经打通�?
- [x] 明确 ArkTS 单测的命令或 DevEco 运行方式：`.\test-app.bat` �?`.\run-hvigor.bat test`
- [x] 写进 README�?- [x] 如果命令行可跑，加入 `test-app.bat`�?- [ ] 所有新增模�?helper 都必须加 Hypium 测试�?
---

## 8. UI / 视觉 TODO

- [ ] 继续统一图标风格，优先检查：
  - 饮水图标
  - 运动分类图标
  - AI 助手图标
  - 个人中心菜单图标
- [ ] 不建议再频繁使用在线图像生成模型直接生成图片；之前多次出�?stream disconnected�?- [ ] 更稳的方式：
  - 用现�?SVG 系统继续补齐�?  - 或用本地可控�?PNG/SVG 资产�?- [ ] 检查图片资源是否真正被引用，清理无用资源�?- [ ] `entry/src/main/resources/base/media/` 里资源很多，后续需要做一次资产清点�?- [ ] 移动端文本溢出检查：
  - 体重管理卡片
  - 饮水 sheet
  - AI 建议 chips
  - 个人中心权益�?
---

## 9. 已知容易踩坑

- [ ] 不要把后端端口改�?`3100`，除非你确认系统没有保留它�?- [ ] 不要�?API Key 放进 `entry/src/main/ets/config/*.ets`�?- [ ] 不要直接删除 `Index.ets` 里的方法，很�?ArkUI Builder 还通过 `@BuilderParam` 间接引用�?- [ ] 改饮水后一定要检查：
  - 返回记录页后今日喝水不是 0�?  - 完成后不会跳到记录页最上面�?  - `recordScrollOffset` 逻辑仍有效�?- [ ] 改体重后一定要检查：
  - 当前体重显示更新�?  - 体重管理方案更新�?  - 本周减重更新�?  - 半圆形进度条更新�?- [ ] �?AI provider 后一定要检查：
  - AI 对话�?  - AI 周报�?  - provider 未配置时的错误文案�?  - provider 返回空内容时的错误文案�?- [ ] 改用户状态同步后一定要检查：
  - 离线游客模式�?  - 登录用户云端同步�?  - token 失效�?  - 本地 Preferences 数据恢复�?
---

## 10. 建议的下一轮开发顺�?
### Phase 1：API provider 抽象

- [x] �?`backend/src/services/ai-provider.js`�?- [ ] 保持 `/api/ai/chat` 前后端协议不变�?- [ ] 支持�?API provider�?- [x] 补后端测试�?- [x] 更新 README�?- [ ] 跑：
  - `cd backend && npm test`
  - `.\build-app.bat`
- [ ] 提交：`refactor: add configurable ai provider`

### Phase 2：饮水控制器

- [x] �?`WaterRecordController.ets`�?- [x] �?Hypium 测试�?- [ ] 确认饮水保存、刷新、滚动位置�?- [ ] 跑构建�?- [ ] 提交：`refactor: extract water record controller`

### Phase 3：体重控制器

- [x] �?`WeightRecordController.ets`�?- [x] �?Hypium 测试�?- [ ] 确认体重方案、本周减重、半圆进度刷新�?- [ ] 跑构建�?- [ ] 提交：`refactor: extract weight record controller`

### Phase 4：安全登录态恢�?
- [ ] 新增安全 token store�?- [x] 后端新增 `/api/auth/me`�?- [ ] 启动时恢复登录态�?- [ ] token 失效时降级为未登录但保留本地健康数据�?- [ ] 提交：`feat: restore auth session securely`

### Phase 5：餐食和运动拆分

- [x] �?`MealRecordController.ets`�?- [x] �?`ExerciseRecordController.ets`�?- [x] 补测试�?- [ ] 再考虑�?UI builder�?
---

## 11. 验证命令

### 后端

```powershell
cd backend
npm test
npm run dev
```

后端健康检查：

```text
GET http://localhost:5217/api/health
```

### HarmonyOS 前端

```powershell
.\test-app.bat
.\run-hvigor.bat test
.\build-app.bat
```

如果要直接调 hvigor�?
```powershell
.\run-hvigor.bat test
.\run-hvigor.bat assembleHap
```

### Git

```powershell
git status --short
git diff --stat
git log -5 --oneline
```

---

## 12. 当前最重要的判�?
如果下一�?API provider 看不到历史记录，请优先执行这三条�?
1. 先改后端 provider，不要改客户端直连�?2. `Index.ets` 继续小步拆，不要一次性重写�?3. 每次改完至少�?`.\build-app.bat` �?`cd backend && npm test`，然后再提交�?
