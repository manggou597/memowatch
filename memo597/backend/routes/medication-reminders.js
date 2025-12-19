const express = require('express');
const router = express.Router();
const { pool } = require('../config/database');
const { body, validationResult, query } = require('express-validator');

/**
 * GET /api/medication-reminders
 * 获取用药提醒列表
 * Query: deviceId (必需)
 */
router.get('/', [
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
      'SELECT * FROM medication_reminders WHERE device_id = ? ORDER BY time ASC, created_at DESC',
      [deviceId]
    );

    res.json({
      code: 200,
      message: '获取成功',
      data: rows
    });
  } catch (error) {
    console.error('获取用药提醒失败:', error);
    res.status(500).json({
      code: 500,
      message: '服务器内部错误',
      data: null
    });
  }
});

/**
 * POST /api/medication-reminders
 * 创建用药提醒
 */
router.post('/', [
  body('deviceId').notEmpty().withMessage('deviceId 不能为空'),
  body('medicationName').notEmpty().withMessage('药物名称不能为空'),
  body('quantity').notEmpty().withMessage('用药量不能为空'),
  body('time').matches(/^([01]?[0-9]|2[0-3]):[0-5][0-9]$/).withMessage('时间格式不正确（HH:mm）'),
  body('enabled').optional().isBoolean()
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

    const {
      deviceId,
      medicationName,
      quantity,
      time,
      enabled = true
    } = req.body;

    const id = `reminder_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
    const now = Date.now();

    await pool.query(
      `INSERT INTO medication_reminders 
       (id, device_id, medication_name, quantity, time, enabled, created_at, updated_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [id, deviceId, medicationName, quantity, time, enabled ? 1 : 0, now, now]
    );

    const [rows] = await pool.query(
      'SELECT * FROM medication_reminders WHERE id = ?',
      [id]
    );

    res.status(201).json({
      code: 201,
      message: '创建成功',
      data: rows[0]
    });
  } catch (error) {
    console.error('创建用药提醒失败:', error);
    res.status(500).json({
      code: 500,
      message: '服务器内部错误',
      data: null
    });
  }
});

/**
 * PUT /api/medication-reminders/:id
 * 更新用药提醒
 */
router.put('/:id', [
  body('deviceId').notEmpty().withMessage('deviceId 不能为空'),
  body('medicationName').optional().notEmpty(),
  body('quantity').optional().notEmpty(),
  body('time').optional().matches(/^([01]?[0-9]|2[0-3]):[0-5][0-9]$/),
  body('enabled').optional().isBoolean()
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

    const { id } = req.params;
    const { deviceId, medicationName, quantity, time, enabled } = req.body;

    // 检查提醒是否存在且属于该设备
    const [existing] = await pool.query(
      'SELECT * FROM medication_reminders WHERE id = ? AND device_id = ?',
      [id, deviceId]
    );

    if (existing.length === 0) {
      return res.status(404).json({
        code: 404,
        message: '用药提醒不存在或无权限访问',
        data: null
      });
    }

    // 构建更新字段
    const updates = [];
    const values = [];

    if (medicationName !== undefined) {
      updates.push('medication_name = ?');
      values.push(medicationName);
    }
    if (quantity !== undefined) {
      updates.push('quantity = ?');
      values.push(quantity);
    }
    if (time !== undefined) {
      updates.push('time = ?');
      values.push(time);
    }
    if (enabled !== undefined) {
      updates.push('enabled = ?');
      values.push(enabled ? 1 : 0);
    }

    if (updates.length === 0) {
      return res.status(400).json({
        code: 400,
        message: '没有需要更新的字段',
        data: null
      });
    }

    updates.push('updated_at = ?');
    values.push(Date.now());
    values.push(id, deviceId);

    await pool.query(
      `UPDATE medication_reminders SET ${updates.join(', ')} 
       WHERE id = ? AND device_id = ?`,
      values
    );

    const [rows] = await pool.query(
      'SELECT * FROM medication_reminders WHERE id = ?',
      [id]
    );

    res.json({
      code: 200,
      message: '更新成功',
      data: rows[0]
    });
  } catch (error) {
    console.error('更新用药提醒失败:', error);
    res.status(500).json({
      code: 500,
      message: '服务器内部错误',
      data: null
    });
  }
});

/**
 * DELETE /api/medication-reminders/:id
 * 删除用药提醒
 * Query: deviceId (必需)
 */
router.delete('/:id', [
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

    const { id } = req.params;
    const { deviceId } = req.query;

    // 检查提醒是否存在且属于该设备
    const [existing] = await pool.query(
      'SELECT * FROM medication_reminders WHERE id = ? AND device_id = ?',
      [id, deviceId]
    );

    if (existing.length === 0) {
      return res.status(404).json({
        code: 404,
        message: '用药提醒不存在或无权限访问',
        data: null
      });
    }

    await pool.query(
      'DELETE FROM medication_reminders WHERE id = ? AND device_id = ?',
      [id, deviceId]
    );

    res.json({
      code: 200,
      message: '删除成功',
      data: { id }
    });
  } catch (error) {
    console.error('删除用药提醒失败:', error);
    res.status(500).json({
      code: 500,
      message: '服务器内部错误',
      data: null
    });
  }
});

/**
 * PUT /api/medication-reminders/:id/enabled
 * 启用/禁用用药提醒
 */
router.put('/:id/enabled', [
  body('deviceId').notEmpty().withMessage('deviceId 不能为空'),
  body('enabled').isBoolean().withMessage('enabled 必须是布尔值')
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

    const { id } = req.params;
    const { deviceId, enabled } = req.body;

    // 检查提醒是否存在且属于该设备
    const [existing] = await pool.query(
      'SELECT * FROM medication_reminders WHERE id = ? AND device_id = ?',
      [id, deviceId]
    );

    if (existing.length === 0) {
      return res.status(404).json({
        code: 404,
        message: '用药提醒不存在或无权限访问',
        data: null
      });
    }

    await pool.query(
      'UPDATE medication_reminders SET enabled = ?, updated_at = ? WHERE id = ? AND device_id = ?',
      [enabled ? 1 : 0, Date.now(), id, deviceId]
    );

    res.json({
      code: 200,
      message: '更新成功',
      data: { id, enabled }
    });
  } catch (error) {
    console.error('更新提醒状态失败:', error);
    res.status(500).json({
      code: 500,
      message: '服务器内部错误',
      data: null
    });
  }
});

module.exports = router;























