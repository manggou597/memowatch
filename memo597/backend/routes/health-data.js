const express = require('express');
const router = express.Router();
const { pool } = require('../config/database');
const { body, validationResult, query } = require('express-validator');

/**
 * POST /api/sync
 * 同步健康数据和定位数据（手表端上传）
 */
router.post('/sync', [
  body('deviceId').notEmpty().withMessage('deviceId 不能为空'),
  body('health').isObject().withMessage('health 必须是对象'),
  body('health.heartRate').isInt({ min: 0, max: 300 }).withMessage('心率必须在 0-300 之间'),
  body('location').isObject().withMessage('location 必须是对象'),
  body('location.latitude').isFloat({ min: -90, max: 90 }).withMessage('纬度必须在 -90 到 90 之间'),
  body('location.longitude').isFloat({ min: -180, max: 180 }).withMessage('经度必须在 -180 到 180 之间'),
  body('syncTime').isInt().withMessage('syncTime 必须是整数')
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

    const { deviceId, health, location, syncTime } = req.body;
    const now = Date.now();

    // 开始事务
    const connection = await pool.getConnection();
    await connection.beginTransaction();

    try {
      // 插入健康数据
      if (health) {
        await connection.query(
          `INSERT INTO health_data 
           (device_id, heart_rate, stress, blood_oxygen, steps, calories, sleep_hours, timestamp, created_at)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
          [
            deviceId,
            health.heartRate || null,
            health.stress || null,
            health.bloodOxygen || null,
            health.steps || 0,
            health.calories || 0,
            health.sleepHours || 0,
            health.timestamp || now,
            now
          ]
        );
      }

      // 插入定位数据
      if (location) {
        await connection.query(
          `INSERT INTO location_data 
           (device_id, latitude, longitude, address, timestamp, created_at)
           VALUES (?, ?, ?, ?, ?, ?)`,
          [
            deviceId,
            location.latitude,
            location.longitude,
            location.address || null,
            location.timestamp || now,
            now
          ]
        );
      }

      // 更新同步记录
      await connection.query(
        `INSERT INTO sync_records (device_id, last_health_sync, last_location_sync, updated_at)
         VALUES (?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE
         last_health_sync = VALUES(last_health_sync),
         last_location_sync = VALUES(last_location_sync),
         updated_at = VALUES(updated_at)`,
        [
          deviceId,
          health ? (health.timestamp || now) : null,
          location ? (location.timestamp || now) : null,
          now
        ]
      );

      // 提交事务
      await connection.commit();

      res.json({
        code: 200,
        message: '同步成功',
        data: {
          deviceId,
          syncTime: now
        }
      });
    } catch (error) {
      // 回滚事务
      await connection.rollback();
      throw error;
    } finally {
      connection.release();
    }
  } catch (error) {
    console.error('同步健康数据失败:', error);
    res.status(500).json({
      code: 500,
      message: '服务器内部错误',
      data: null
    });
  }
});

/**
 * GET /api/realtime
 * 获取实时健康数据（小程序端查询）
 * Query: deviceId (必需)
 */
router.get('/realtime', [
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

    // 获取最新的健康数据
    const [healthRows] = await pool.query(
      `SELECT * FROM health_data 
       WHERE device_id = ? 
       ORDER BY timestamp DESC 
       LIMIT 1`,
      [deviceId]
    );

    // 获取最新的定位数据
    const [locationRows] = await pool.query(
      `SELECT * FROM location_data 
       WHERE device_id = ? 
       ORDER BY timestamp DESC 
       LIMIT 1`,
      [deviceId]
    );

    const health = healthRows[0] || null;
    const location = locationRows[0] || null;

    // 格式化返回数据
    const result = {
      deviceId,
      health: health ? {
        heartRate: health.heart_rate,
        stress: health.stress || null,
        bloodOxygen: health.blood_oxygen || null,
        timestamp: health.timestamp,
        steps: health.steps,
        calories: health.calories,
        sleepHours: health.sleep_hours
      } : null,
      location: location ? {
        latitude: parseFloat(location.latitude),
        longitude: parseFloat(location.longitude),
        timestamp: location.timestamp,
        address: location.address
      } : null,
      syncTime: health ? health.timestamp : (location ? location.timestamp : Date.now())
    };

    res.json({
      code: 200,
      message: '获取成功',
      data: result
    });
  } catch (error) {
    console.error('获取实时数据失败:', error);
    res.status(500).json({
      code: 500,
      message: '服务器内部错误',
      data: null
    });
  }
});

/**
 * GET /api/health-history
 * 获取健康数据历史（可选功能）
 * Query: deviceId, startTime, endTime, limit
 */
router.get('/health-history', [
  query('deviceId').notEmpty().withMessage('deviceId 不能为空'),
  query('startTime').optional().isInt(),
  query('endTime').optional().isInt(),
  query('limit').optional().isInt({ min: 1, max: 100 })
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

    const { deviceId, startTime, endTime, limit = 50 } = req.query;

    let query = 'SELECT * FROM health_data WHERE device_id = ?';
    const values = [deviceId];

    if (startTime) {
      query += ' AND timestamp >= ?';
      values.push(startTime);
    }
    if (endTime) {
      query += ' AND timestamp <= ?';
      values.push(endTime);
    }

    query += ' ORDER BY timestamp DESC LIMIT ?';
    values.push(parseInt(limit));

    const [rows] = await pool.query(query, values);

    const result = rows.map(row => ({
      heartRate: row.heart_rate,
      steps: row.steps,
      calories: row.calories,
      sleepHours: row.sleep_hours,
      timestamp: row.timestamp
    }));

    res.json({
      code: 200,
      message: '获取成功',
      data: result
    });
  } catch (error) {
    console.error('获取健康历史数据失败:', error);
    res.status(500).json({
      code: 500,
      message: '服务器内部错误',
      data: null
    });
  }
});

module.exports = router;








