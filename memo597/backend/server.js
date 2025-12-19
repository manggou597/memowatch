const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
require('dotenv').config();

const { testConnection } = require('./config/database');
const errorHandler = require('./middleware/error-handler');

// 路由
const medicationRemindersRoutes = require('./routes/medication-reminders');
const healthDataRoutes = require('./routes/health-data');
const devicesRoutes = require('./routes/devices');
const voiceAnalysisRoutes = require('./routes/voice-analysis');

const app = express();
const PORT = process.env.PORT || 3000;

// 中间件
app.use(helmet()); // 安全头
app.use(morgan('dev')); // 日志
app.use(cors({
  origin: process.env.CORS_ORIGIN || '*',
  credentials: true
}));
app.use(express.json({ limit: '10mb' })); // JSON 解析
app.use(express.urlencoded({ extended: true, limit: '10mb' })); // URL 编码解析

// 健康检查
app.get('/health', async (req, res) => {
  const dbConnected = await testConnection();
  res.json({
    status: 'ok',
    timestamp: new Date().toISOString(),
    database: dbConnected ? 'connected' : 'disconnected'
  });
});

// API 路由
app.use('/api/medication-reminders', medicationRemindersRoutes);
app.use('/api', healthDataRoutes); // /api/sync 和 /api/realtime
app.use('/api/devices', devicesRoutes);
app.use('/api', voiceAnalysisRoutes); // /api/voice-analysis

// 404 处理
app.use((req, res) => {
  res.status(404).json({
    code: 404,
    message: '接口不存在',
    data: null
  });
});

// 错误处理中间件（必须放在最后）
app.use(errorHandler);

// 启动服务器
async function startServer() {
  try {
    // 测试数据库连接
    const dbConnected = await testConnection();
    if (!dbConnected) {
      console.warn('⚠️  警告: 数据库未连接，部分功能可能无法使用');
    }

    app.listen(PORT, () => {
      console.log('\n🚀 MemoWatch 后端服务器启动成功！');
      console.log(`📡 服务器地址: http://localhost:${PORT}`);
      console.log(`🔍 健康检查: http://localhost:${PORT}/health`);
      console.log(`📚 API 文档:`);
      console.log(`   - 用药提醒: http://localhost:${PORT}/api/medication-reminders`);
      console.log(`   - 健康数据: http://localhost:${PORT}/api/realtime`);
      console.log(`   - 设备管理: http://localhost:${PORT}/api/devices`);
      console.log(`   - 语音分析: http://localhost:${PORT}/api/voice-analysis`);
      console.log(`\n💡 提示: 请确保已运行 npm run init-db 初始化数据库\n`);
    });
  } catch (error) {
    console.error('❌ 服务器启动失败:', error);
    process.exit(1);
  }
}

startServer();

module.exports = app;



















