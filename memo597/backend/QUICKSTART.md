# 快速启动指南

## 📋 前置要求

- Node.js >= 14.0.0
- MySQL >= 5.7
- npm 或 yarn

## 🚀 5 步快速启动

### 第一步：安装依赖

```bash
cd memo597/backend
npm install
```

### 第二步：配置环境变量

创建 `.env` 文件（如果不存在）：

```bash
# Windows
copy .env.example .env

# Linux/Mac
cp .env.example .env
```

然后编辑 `.env` 文件，修改数据库配置：

```env
PORT=3000
NODE_ENV=development

DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=你的MySQL密码
DB_NAME=memowatch_db

JWT_SECRET=your_jwt_secret_key_change_in_production
CORS_ORIGIN=http://localhost:8080
```

### 第三步：创建数据库（如果不存在）

在 MySQL 中手动创建数据库（可选，脚本会自动创建）：

```sql
CREATE DATABASE IF NOT EXISTS memowatch_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

### 第四步：初始化数据库

运行初始化脚本创建所有表：

```bash
npm run init-db
```

如果看到以下输出，说明初始化成功：

```
📦 开始初始化数据库...
✅ 数据库连接成功
✅ 数据库 memowatch_db 创建成功
✅ 用药提醒表创建成功
✅ 健康数据表创建成功
✅ 定位数据表创建成功
✅ 设备绑定表创建成功
✅ 同步记录表创建成功

🎉 数据库初始化完成！
```

### 第五步：启动服务器

**开发模式**（推荐，自动重启）：
```bash
npm run dev
```

**生产模式**：
```bash
npm start
```

看到以下输出说明启动成功：

```
🚀 MemoWatch 后端服务器启动成功！
📡 服务器地址: http://localhost:3000
🔍 健康检查: http://localhost:3000/health
```

## ✅ 验证安装

在浏览器访问：`http://localhost:3000/health`

应该返回：

```json
{
  "status": "ok",
  "timestamp": "2024-01-01T00:00:00.000Z",
  "database": "connected"
}
```

## 🔗 连接小程序和手表端

### 小程序端配置

在微信小程序的"监护中心"页面，配置：

- **接口地址**: `http://localhost:3000`（开发环境）
  - 或 `https://your-domain.com`（生产环境）
- **设备ID**: 自动生成或扫描手表二维码获取

### 手表端配置

在手表端的网络配置中，设置：

- **服务器地址**: `http://your-server-ip:3000`（开发环境）
- **设备ID**: 从个人身份页面获取

## 🧪 测试 API

使用 curl 或 Postman 测试：

### 1. 创建用药提醒

```bash
curl -X POST http://localhost:3000/api/medication-reminders \
  -H "Content-Type: application/json" \
  -d '{
    "deviceId": "MemoWatch_test_123",
    "medicationName": "降压药",
    "quantity": "1片",
    "time": "08:00",
    "enabled": true
  }'
```

### 2. 获取提醒列表

```bash
curl "http://localhost:3000/api/medication-reminders?deviceId=MemoWatch_test_123"
```

### 3. 同步健康数据

```bash
curl -X POST http://localhost:3000/api/sync \
  -H "Content-Type: application/json" \
  -d '{
    "deviceId": "MemoWatch_test_123",
    "health": {
      "heartRate": 75,
      "steps": 5500,
      "calories": 220,
      "timestamp": 1234567890
    },
    "location": {
      "latitude": 39.9042,
      "longitude": 116.4074,
      "address": "北京市朝阳区",
      "timestamp": 1234567890
    },
    "syncTime": 1234567890
  }'
```

### 4. 获取实时数据

```bash
curl "http://localhost:3000/api/realtime?deviceId=MemoWatch_test_123"
```

## ⚠️ 常见问题

### 问题1: 数据库连接失败

**错误**: `ER_ACCESS_DENIED_ERROR` 或 `ECONNREFUSED`

**解决方法**:
1. 确认 MySQL 服务已启动
2. 检查 `.env` 中的数据库用户名和密码
3. 确认用户有创建数据库的权限

### 问题2: 端口被占用

**错误**: `EADDRINUSE: address already in use`

**解决方法**:
1. 修改 `.env` 中的 `PORT` 为其他端口（如 3001）
2. 或关闭占用 3000 端口的进程

### 问题3: 表已存在

这不是错误，脚本使用 `IF NOT EXISTS`，已存在的表不会被删除。

如需重建数据库：
```sql
DROP DATABASE memowatch_db;
```
然后重新运行 `npm run init-db`

## 📝 下一步

1. ✅ 后端服务器已启动
2. ⬜ 配置小程序端连接服务器
3. ⬜ 配置手表端连接服务器
4. ⬜ 测试数据同步功能

详细 API 文档请查看 `README.md`






















