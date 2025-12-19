const express = require('express');
const router = express.Router();
const { pool } = require('../config/database');
const { body, validationResult, query } = require('express-validator');

/**
 * POST /api/devices/bind
 * 绑定设备（保存老人信息）
 */
router.post('/bind', [
  body('deviceId').notEmpty().withMessage('deviceId 不能为空'),
  body('elderName').notEmpty().withMessage('老人姓名不能为空'),
  body('elderAge').isInt({ min: 0, max: 150 }).withMessage('年龄必须在 0-150 之间'),
  body('emergencyContact').matches(/^1[3-9]\d{9}$/).withMessage('紧急联系人电话格式不正确')
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        code: 400,
        message: errors.array()[0].msg,
        data: null
      });
    }

    const { deviceId, elderName, elderAge, emergencyContact } = req.body;
    const now = Date.now();
    const bindTime = now;

    await pool.query(
      `INSERT INTO device_bindings 
       (device_id, elder_name, elder_age, emergency_contact, bind_time, created_at, updated_at)
       VALUES (?, ?, ?, ?, ?, ?, ?)
       ON DUPLICATE KEY UPDATE
       elder_name = VALUES(elder_name),
       elder_age = VALUES(elder_age),
       emergency_contact = VALUES(emergency_contact),
       updated_at = VALUES(updated_at)`,
      [deviceId, elderName, elderAge, emergencyContact, bindTime, now, now]
    );

    const [rows] = await pool.query(
      'SELECT * FROM device_bindings WHERE device_id = ?',
      [deviceId]
    );

    res.status(201).json({
      code: 201,
      message: '绑定成功',
      data: rows[0]
    });
  } catch (error) {
    console.error('绑定设备失败:', error);
    res.status(500).json({
      code: 500,
      message: '服务器内部错误',
      data: null
    });
  }
});

/**
 * GET /api/devices/info
 * 获取设备信息
 * Query: deviceId (必需)
 */
router.get('/info', [
  query('deviceId').notEmpty().withMessage('deviceId 不能为空')
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        code: 400,
        message: errors.array()[0].msg,
        data: null
      });
    }

    const { deviceId } = req.query;

    const [rows] = await pool.query(
      'SELECT * FROM device_bindings WHERE device_id = ?',
      [deviceId]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        code: 404,
        message: '设备未绑定',
        data: null
      });
    }

    res.json({
      code: 200,
      message: '获取成功',
      data: rows[0]
    });
  } catch (error) {
    console.error('获取设备信息失败:', error);
    res.status(500).json({
      code: 500,
      message: '服务器内部错误',
      data: null
    });
  }
});

module.exports = router;























