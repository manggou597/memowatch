# MemoWatch 后端服务器

MemoWatch 健康管理应用的后端 API 服务器，基于 Node.js + Express + MySQL 开发。

## 📋 功能特性

- ✅ 用药提醒管理（CRUD）
- ✅ 健康数据同步（心率、步数、卡路里、睡眠）
- ✅ 定位数据同步（GPS 位置、地址）
- ✅ 设备绑定管理（老人信息）
- ✅ 实时数据查询
- ✅ 数据验证和安全防护

## 🚀 快速开始

### 1. 安装依赖

```bash
cd memo597/backend
npm install
```

### 2. 配置环境变量

复制 `.env.example` 为 `.env` 并修改配置：

```bash
cp .env.example .env
```

编辑 `.env` 文件，配置数据库连接：

```env
PORT=3000
NODE_ENV=development

DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_password
DB_NAME=memowatch_db

CORS_ORIGIN=http://localhost:8080
```

### 3. 初始化数据库

确保 MySQL 服务已启动，然后运行：

```bash
npm run init-db
```

这会自动创建数据库和所有必需的表。

### 4. 启动服务器

**开发模式**（自动重启）：
```bash
npm run dev
```

**生产模式**：
```bash
npm start
```

服务器将在 `http://localhost:3000` 启动。

## 📚 API 文档

### 健康检查

```
GET /health
```

检查服务器和数据库连接状态。

### 用药提醒管理

#### 获取提醒列表
```
GET /api/medication-reminders?deviceId=xxx
```

#### 创建提醒
```
POST /api/medication-reminders
Body: {
  "deviceId": "MemoWatch_xxx",
  "medicationName": "降压药",
  "quantity": "1片",
  "time": "08:00",
  "enabled": true
}
```

#### 更新提醒
```
PUT /api/medication-reminders/:id
Body: {
  "deviceId": "MemoWatch_xxx",
  "medicationName": "降压药",
  "quantity": "2片",
  "time": "09:00",
  "enabled": true
}
```

#### 删除提醒
```
DELETE /api/medication-reminders/:id?deviceId=xxx
```

#### 启用/禁用提醒
```
PUT /api/medication-reminders/:id/enabled
Body: {
  "deviceId": "MemoWatch_xxx",
  "enabled": false
}
```

### 健康数据

#### 同步数据（手表端上传）
```
POST /api/sync
Body: {
  "deviceId": "MemoWatch_xxx",
  "health": {
    "heartRate": 75,
    "steps": 5500,
    "calories": 220,
    "sleepHours": 8,
    "timestamp": 1234567890
  },
  "location": {
    "latitude": 39.9042,
    "longitude": 116.4074,
    "address": "北京市朝阳区",
    "timestamp": 1234567890
  },
  "syncTime": 1234567890
}
```

#### 获取实时数据（小程序端查询）
```
GET /api/realtime?deviceId=xxx
```

#### 获取健康历史数据
```
GET /api/health-history?deviceId=xxx&startTime=xxx&endTime=xxx&limit=50
```

### 设备管理

#### 绑定设备
```
POST /api/devices/bind
Body: {
  "deviceId": "MemoWatch_xxx",
  "elderName": "张三",
  "elderAge": 75,
  "emergencyContact": "13800138000"
}
```

#### 获取设备信息
```
GET /api/devices/info?deviceId=xxx
```

## 🗄️ 数据库结构

### medication_reminders（用药提醒表）
- `id`: 提醒ID
- `device_id`: 设备ID
- `medication_name`: 药物名称
- `quantity`: 用药量
- `time`: 提醒时间（HH:mm）
- `enabled`: 是否启用
- `created_at`: 创建时间
- `updated_at`: 更新时间

### health_data（健康数据表）
- `id`: 数据ID
- `device_id`: 设备ID
- `heart_rate`: 心率
- `steps`: 步数
- `calories`: 卡路里
- `sleep_hours`: 睡眠时长
- `timestamp`: 数据时间戳
- `created_at`: 创建时间

### location_data（定位数据表）
- `id`: 数据ID
- `device_id`: 设备ID
- `latitude`: 纬度
- `longitude`: 经度
- `address`: 地址
- `timestamp`: 数据时间戳
- `created_at`: 创建时间

### device_bindings（设备绑定表）
- `id`: 绑定ID
- `device_id`: 设备ID（唯一）
- `elder_name`: 老人姓名
- `elder_age`: 老人年龄
- `emergency_contact`: 紧急联系人
- `bind_time`: 绑定时间
- `created_at`: 创建时间
- `updated_at`: 更新时间

### sync_records（同步记录表）
- `id`: 记录ID
- `device_id`: 设备ID（唯一）
- `last_health_sync`: 最后健康数据同步时间
- `last_location_sync`: 最后定位数据同步时间
- `last_reminder_sync`: 最后提醒同步时间
- `updated_at`: 更新时间

## 🔒 安全建议

1. **生产环境配置**：
   - 修改 `JWT_SECRET` 为强随机字符串
   - 使用 HTTPS
   - 限制 CORS 源
   - 启用数据库 SSL

2. **数据安全**：
   - 定期备份数据库
   - 敏感数据加密存储
   - 实施访问频率限制

3. **监控和日志**：
   - 配置日志收集
   - 监控服务器性能
   - 设置异常告警

## 🛠️ 开发工具

- **nodemon**: 开发时自动重启服务器
- **morgan**: HTTP 请求日志
- **helmet**: 安全头设置
- **express-validator**: 数据验证

## 📝 注意事项

1. 确保 MySQL 版本 >= 5.7
2. 首次运行前必须执行 `npm run init-db`
3. 生产环境请修改 `.env` 中的敏感信息
4. 建议使用 PM2 管理生产环境进程

## 🐛 常见问题

### 数据库连接失败
- 检查 MySQL 服务是否启动
- 验证 `.env` 中的数据库配置
- 确认数据库用户有足够权限

### 端口被占用
- 修改 `.env` 中的 `PORT` 配置
- 或关闭占用端口的进程

### 表已存在错误
- 这是正常情况，脚本使用 `CREATE TABLE IF NOT EXISTS`
- 如需重建，先手动删除数据库

## 📞 技术支持

如有问题，请查看：
- 项目文档：`项目梳理与数据传输方案.md`
- API 实现指南：`memo597/entry/src/main/ets/utils/API_IMPLEMENTATION.md`

