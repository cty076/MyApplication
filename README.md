# MyApplication

HarmonyOS 健康记录 App，包含鸿蒙 ArkTS 客户端、Node.js 后端服务和一份 Web 原型。当前重点功能覆盖饮食、饮水、体重、运动、AI 健康助手、趋势日历、AI 周报和个人中心。

## 功能概览

- 账号注册、登录、首次资料初始化和资料同步
- 体重记录、体重管理方案、周内减重进度和体重曲线
- 饮水记录、饮品选择、每日目标和进度展示
- 餐食记录、食物搜索、拍照识别、收藏常吃食物和手动纠偏
- 运动记录、运动分类、消耗统计和本周运动柱状图
- 趋势日历，按日期回看热量、饮水、运动和体重记录
- AI 健康助手和 AI 周报入口
- 个人中心、成就积分、目标计划、数据导出预览

## 项目结构

```text
.
├── entry/                         # HarmonyOS ArkTS 主应用
│   └── src/main/ets/
│       ├── pages/Index.ets        # 主页面入口，保留 UI 编排和状态调度
│       ├── pages/modules/         # 登录、记录、AI、个人中心页面模块
│       ├── models/                # 状态模型、展示计算、业务 helper
│       ├── services/              # 后端、AI、食物库、持久化服务
│       └── config/                # 客户端配置
├── backend/                       # Express 后端服务
│   ├── src/index.js               # API 路由入口
│   ├── src/lib/                   # 用户、状态存储
│   ├── src/services/              # AI provider、识图、食物库代理
│   └── test/                      # Node 测试
├── prototype/                     # Web 原型
├── docs/                          # 设计和重构计划文档
├── build-app.bat                  # 构建 HAP 的便捷脚本
├── run-hvigor.bat                 # hvigor 命令包装脚本
└── test-app.bat                   # ArkTS 单测便捷脚本
```

## 环境要求

- DevEco Studio，并确认 `build-app.bat` 里的 DevEco 安装路径正确
- Node.js 18 或更高版本
- npm

当前后端默认端口是 `5217`。此前 `3100` 在这台 Windows 机器上容易出现 `EACCES`，因此项目已统一切到 `5217`。

## 启动后端

```bash
cd backend
npm install
npm run dev
```

默认地址：

```text
http://localhost:5217
```

健康检查：

```text
GET http://localhost:5217/api/health
```

## 后端环境变量

后端读取 `backend/.env`，该文件不会提交到 Git。常用配置如下：

```env
PORT=5217
HOST=0.0.0.0
CLIENT_ORIGIN=*
AUTH_TOKEN_SECRET=replace-with-a-long-random-secret
AUTH_TOKEN_TTL_MS=604800000

AI_PROVIDER=deepseek
AI_API_KEY=
AI_MODEL=deepseek-chat
AI_API_URL=https://api.deepseek.com/chat/completions

# Optional DeepSeek compatibility fallback
DEEPSEEK_API_KEY=
DEEPSEEK_MODEL=deepseek-chat
DEEPSEEK_API_URL=https://api.deepseek.com/chat/completions

DOUBAO_API_KEY=
DOUBAO_ENDPOINT_ID=
DOUBAO_API_URL=https://ark.cn-beijing.volces.com/api/v3/chat/completions

BOOHEE_APP_ID=
BOOHEE_APP_KEY=
BOOHEE_BASE_URL=https://fc.boohee.com

DEMO_EMAIL=demo@health.app
DEMO_PASSWORD=12345678
```

第三方 API Key 统一放在后端，客户端只请求自己的后端服务。

## 客户端连接后端

配置文件：

[C:\Users\cheny\DevEcoStudioProjects\MyApplication\entry\src\main\ets\config\BackendConfig.ets](C:/Users/cheny/DevEcoStudioProjects/MyApplication/entry/src/main/ets/config/BackendConfig.ets)

模拟器默认使用：

```ts
export const BACKEND_API_BASE_URL: string = 'http://10.0.2.2:5217/api';
```

真机调试时，把 `10.0.2.2` 改成电脑的局域网 IP，例如：

```text
http://192.168.1.20:5217/api
```

真机和电脑需要在同一个网络里，并确保防火墙允许 `5217` 端口。

## 构建 HarmonyOS 应用

在项目根目录运行：

```bash
.\build-app.bat
```

如需直接调用 hvigor：

```bash
.\run-hvigor.bat assembleHap
```

## 运行测试

ArkTS / Hypium：

```bash
.\test-app.bat
```

或：

```bash
.\run-hvigor.bat test
```

后端：

```bash
cd backend
npm test
```

常用整体验证组合：

```bash
.\run-hvigor.bat test
.\build-app.bat
cd backend
npm test
```

## 主要 API

认证与用户：

- `POST /api/auth/register`
- `POST /api/auth/login`
- `GET /api/auth/me`
- `POST /api/auth/profile`
- `POST /api/auth/onboarding`
- `POST /api/auth/password`
- `GET /api/user/state`
- `PUT /api/user/state`

AI 与业务：

- `POST /api/ai/chat`
- `POST /api/ai/weekly-report`
- `POST /api/ai/vision/food`
- `GET /api/foods/search`

## 当前架构说明

客户端主入口仍是 [C:\Users\cheny\DevEcoStudioProjects\MyApplication\entry\src\main\ets\pages\Index.ets](C:/Users/cheny/DevEcoStudioProjects/MyApplication/entry/src/main/ets/pages/Index.ets)，但核心纯逻辑已经逐步拆出到 controller / model 层，例如：

- `WaterRecordController`
- `WeightRecordController`
- `MealRecordController`
- `ExerciseRecordController`
- `ProfileController`
- `AccountStateController`
- `AiConversationFlowController`
- `ProfilePanelFlowController`
- `ReminderSettingsController`
- `SessionRecoveryController`
- `DailyCoachController`
- `WeeklyPlannerController`

后续继续拆分时，应优先继续减少 `Index.ets` 中的状态编排和 UI builder 逻辑。

## 常见问题

### 后端启动时报 `EACCES`

请不要改回 `3100`。当前默认端口是 `5217`。如果 `5217` 被占用，请同时修改：

- `backend/.env`
- [C:\Users\cheny\DevEcoStudioProjects\MyApplication\entry\src\main\ets\config\BackendConfig.ets](C:/Users/cheny/DevEcoStudioProjects/MyApplication/entry/src/main/ets/config/BackendConfig.ets)

### 模拟器请求不到后端

优先检查：

- 后端是否已执行 `npm run dev`
- 客户端是否指向 `http://10.0.2.2:5217/api`
- 防火墙是否放行 Node.js 或 `5217`

### 真机请求不到后端

真机不能使用 `10.0.2.2`，必须改成电脑局域网 IP，并确保手机和电脑在同一个网络里。

### AI 或识图不可用

请检查 `backend/.env` 中的 DeepSeek、豆包、薄荷食物库配置是否完整。
