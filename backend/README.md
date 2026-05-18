# 后端服务说明

## 1. 安装依赖

```bash
cd backend
npm install
```

## 2. 环境变量

后端使用 `backend/.env` 保存所有敏感配置，不再把第三方密钥放到客户端里。

当前支持的配置项：

- `PORT`
- `HOST`
- `CLIENT_ORIGIN`
- `AUTH_TOKEN_SECRET`
- `AUTH_TOKEN_TTL_MS`
- `AI_PROVIDER`
- `AI_API_KEY`
- `AI_MODEL`
- `AI_API_URL`
- `DEEPSEEK_API_KEY`
- `DEEPSEEK_MODEL`
- `DEEPSEEK_API_URL`
- `DOUBAO_API_KEY`
- `DOUBAO_ENDPOINT_ID`
- `DOUBAO_API_URL`
- `BOOHEE_BASE_URL`
- `BOOHEE_APP_ID`
- `BOOHEE_APP_KEY`

用途说明：

- `AI_PROVIDER`：当前 AI provider，默认 `deepseek`
- `AI_API_KEY` / `AI_MODEL` / `AI_API_URL`：通用 AI 对话配置
- `DEEPSEEK_*`：兼容 DeepSeek fallback
- `DOUBAO_*`：拍照识别食物热量
- `BOOHEE_*`：食物搜索

## 3. 启动后端

```bash
cd backend
npm run dev
```

如需监听模式：

```bash
npm run dev:watch
```

默认启动地址：

```text
http://localhost:5217
```

## 4. 前端如何连接后端

前端配置文件：

- [C:\Users\cheny\DevEcoStudioProjects\MyApplication\entry\src\main\ets\config\BackendConfig.ets](C:/Users/cheny/DevEcoStudioProjects/MyApplication/entry/src/main/ets/config/BackendConfig.ets)

模拟器默认值：

```text
http://10.0.2.2:5217/api
```

真机请改成电脑局域网 IP，例如：

```text
http://192.168.1.20:5217/api
```

注意：

- 真机和电脑要在同一个局域网
- 防火墙不要拦截 `5217` 端口

## 5. 当前接口

### 认证相关

- `POST /api/auth/register`
- `POST /api/auth/login`
- `GET /api/auth/me`
- `POST /api/auth/onboarding`
- `POST /api/auth/profile`
- `POST /api/auth/password`

### AI 与业务能力

- `POST /api/ai/chat`
- `POST /api/ai/weekly-report`
- `POST /api/ai/vision/food`
- `GET /api/foods/search`

## 6. 当前架构说明

现在项目已经改成“客户端 / 服务端分离”：

- 客户端不直接保存第三方 API Key
- 所有敏感密钥统一放到后端 `.env`
- 客户端只请求自己的后端

这样做的好处：

- 密钥不会暴露在安装包里
- 后续更换 provider 或调整接口时，只需要改后端
- 登录、AI、识图、食物库都更方便统一管理

## 7. 常见联调问题

### 1）点击演示账号后一直处理中

优先检查：

- 后端是否已执行 `npm run dev`
- `BackendConfig.ets` 地址是否正确
- 真机是否还在使用 `10.0.2.2`

### 2）真机请求不到后端

通常是以下原因：

- 没改成电脑局域网 IP
- 手机和电脑不在同一个网络
- 防火墙拦截了 `5217` 端口

### 3）后端启动时报 `EACCES`

请不要改回 `3100`。当前默认端口已经切到 `5217`。
