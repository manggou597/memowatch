const express = require('express');
const router = express.Router();
const multer = require('multer');
const FormData = require('form-data');
const axios = require('axios');
const { body, validationResult } = require('express-validator');

// 配置 multer 用于接收音频文件
const upload = multer({
  storage: multer.memoryStorage(),  // 存储在内存中
  limits: {
    fileSize: 10 * 1024 * 1024,  // 最大 10MB
  },
  fileFilter: (req, file, cb) => {
    // 允许的音频格式
    const allowedMimes = ['audio/wav', 'audio/mpeg', 'audio/mp3', 'audio/m4a', 'audio/x-m4a'];
    if (allowedMimes.includes(file.mimetype)) {
      cb(null, true);
    } else {
      cb(new Error('不支持的音频格式，请上传 wav/mp3/m4a 格式'));
    }
  }
});

// AI 服务地址（从环境变量读取，默认本地）
const AI_SERVICE_URL = process.env.AI_SERVICE_URL || 'http://localhost:5000';

/**
 * POST /api/voice-analysis
 * 上传音频文件，调用 AI 服务进行风险分析
 */
router.post('/voice-analysis', 
  upload.single('audio'),  // 接收单个文件，字段名为 'audio'
  [
    body('deviceId').notEmpty().withMessage('deviceId 不能为空'),
  ],
  async (req, res) => {
    try {
      // 验证参数
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({
          code: 400,
          message: errors.array()[0].msg,
          data: null
        });
      }

      // 检查文件
      if (!req.file) {
        return res.status(400).json({
          code: 400,
          message: '未上传音频文件',
          data: null
        });
      }

      const { deviceId } = req.body;

      // 创建 FormData 发送到 AI 服务
      const formData = new FormData();
      formData.append('file', req.file.buffer, {
        filename: req.file.originalname || 'audio.wav',
        contentType: req.file.mimetype
      });

      // 调用 AI 服务
      const aiResponse = await axios.post(
        `${AI_SERVICE_URL}/predict`,
        formData,
        {
          headers: {
            ...formData.getHeaders(),
          },
          timeout: 30000  // 30秒超时
        }
      );

      // 返回结果
      res.json({
        code: 200,
        message: '分析成功',
        data: {
          ...aiResponse.data.data,
          deviceId: deviceId,
          analyzedAt: new Date().toISOString()
        }
      });

    } catch (error) {
      console.error('❌ 语音分析失败:', error.message);
      
      // 处理 AI 服务错误
      if (error.response) {
        return res.status(error.response.status).json({
          code: error.response.status,
          message: error.response.data?.message || 'AI 服务错误',
          data: null
        });
      }
      
      // 处理网络错误
      if (error.code === 'ECONNREFUSED') {
        return res.status(503).json({
          code: 503,
          message: 'AI 服务不可用，请检查服务是否启动',
          data: null
        });
      }

      res.status(500).json({
        code: 500,
        message: `分析失败: ${error.message}`,
        data: null
      });
    }
  }
);

/**
 * GET /api/voice-analysis/health
 * 检查 AI 服务健康状态
 */
router.get('/voice-analysis/health', async (req, res) => {
  try {
    const response = await axios.get(`${AI_SERVICE_URL}/health`, {
      timeout: 5000
    });
    
    res.json({
      code: 200,
      message: 'AI 服务正常',
      data: response.data
    });
  } catch (error) {
    res.status(503).json({
      code: 503,
      message: 'AI 服务不可用',
      data: null
    });
  }
});

module.exports = router;





