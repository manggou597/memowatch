/**
 * 数据库初始化脚本
 * 创建数据库和表结构
 */

const mysql = require('mysql2/promise');
require('dotenv').config();

const DB_CONFIG = {
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 3306,
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  multipleStatements: true
};

const DB_NAME = process.env.DB_NAME || 'memowatch_db';

async function initDatabase() {
  let connection;
  
  try {
    console.log('📦 开始初始化数据库...');
    
    // 连接数据库（不指定数据库名）
    connection = await mysql.createConnection(DB_CONFIG);
    console.log('✅ 数据库连接成功');

    // 创建数据库
    await connection.query(`CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`);
    console.log(`✅ 数据库 ${DB_NAME} 创建成功`);

    // 切换到目标数据库
    await connection.query(`USE \`${DB_NAME}\``);

    // 创建用药提醒表
    await connection.query(`
      CREATE TABLE IF NOT EXISTS medication_reminders (
        id VARCHAR(50) PRIMARY KEY,
        device_id VARCHAR(100) NOT NULL,
        medication_name VARCHAR(200) NOT NULL,
        quantity VARCHAR(50) NOT NULL,
        time VARCHAR(10) NOT NULL,
        enabled TINYINT(1) DEFAULT 1,
        created_at BIGINT NOT NULL,
        updated_at BIGINT NOT NULL,
        INDEX idx_device_id (device_id),
        INDEX idx_enabled (enabled),
        INDEX idx_time (time)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);
    console.log('✅ 用药提醒表创建成功');

    // 创建健康数据表
    await connection.query(`
      CREATE TABLE IF NOT EXISTS health_data (
        id INT AUTO_INCREMENT PRIMARY KEY,
        device_id VARCHAR(100) NOT NULL,
        heart_rate INT,
        stress INT,
        blood_oxygen INT,
        steps INT DEFAULT 0,
        calories INT DEFAULT 0,
        sleep_hours DECIMAL(4,2) DEFAULT 0,
        timestamp BIGINT NOT NULL,
        created_at BIGINT NOT NULL,
        INDEX idx_device_id (device_id),
        INDEX idx_timestamp (timestamp)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);
    console.log('✅ 健康数据表创建成功');
    
    // 如果表已存在，添加新字段（用于升级现有数据库）
    try {
      // 检查并添加 stress 字段
      const [stressColumns] = await connection.query(`
        SELECT COLUMN_NAME 
        FROM INFORMATION_SCHEMA.COLUMNS 
        WHERE TABLE_SCHEMA = ? AND TABLE_NAME = 'health_data' AND COLUMN_NAME = 'stress'
      `, [DB_NAME]);
      if (stressColumns.length === 0) {
        await connection.query(`ALTER TABLE health_data ADD COLUMN stress INT AFTER heart_rate`);
        console.log('✅ 已添加 stress 字段');
      }
      
      // 检查并添加 blood_oxygen 字段
      const [bloodOxygenColumns] = await connection.query(`
        SELECT COLUMN_NAME 
        FROM INFORMATION_SCHEMA.COLUMNS 
        WHERE TABLE_SCHEMA = ? AND TABLE_NAME = 'health_data' AND COLUMN_NAME = 'blood_oxygen'
      `, [DB_NAME]);
      if (bloodOxygenColumns.length === 0) {
        await connection.query(`ALTER TABLE health_data ADD COLUMN blood_oxygen INT AFTER stress`);
        console.log('✅ 已添加 blood_oxygen 字段');
      }
    } catch (error) {
      console.warn('⚠️ 更新健康数据表字段时出现警告:', error.message);
    }

    // 创建定位数据表
    await connection.query(`
      CREATE TABLE IF NOT EXISTS location_data (
        id INT AUTO_INCREMENT PRIMARY KEY,
        device_id VARCHAR(100) NOT NULL,
        latitude DECIMAL(10, 8) NOT NULL,
        longitude DECIMAL(11, 8) NOT NULL,
        address VARCHAR(500),
        timestamp BIGINT NOT NULL,
        created_at BIGINT NOT NULL,
        INDEX idx_device_id (device_id),
        INDEX idx_timestamp (timestamp),
        INDEX idx_location (latitude, longitude)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);
    console.log('✅ 定位数据表创建成功');

    // 创建设备绑定表
    await connection.query(`
      CREATE TABLE IF NOT EXISTS device_bindings (
        id INT AUTO_INCREMENT PRIMARY KEY,
        device_id VARCHAR(100) UNIQUE NOT NULL,
        elder_name VARCHAR(100),
        elder_age INT,
        emergency_contact VARCHAR(20),
        bind_time BIGINT NOT NULL,
        created_at BIGINT NOT NULL,
        updated_at BIGINT NOT NULL,
        INDEX idx_device_id (device_id)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);
    console.log('✅ 设备绑定表创建成功');

    // 创建同步记录表（用于记录最后同步时间）
    await connection.query(`
      CREATE TABLE IF NOT EXISTS sync_records (
        id INT AUTO_INCREMENT PRIMARY KEY,
        device_id VARCHAR(100) UNIQUE NOT NULL,
        last_health_sync BIGINT,
        last_location_sync BIGINT,
        last_reminder_sync BIGINT,
        updated_at BIGINT NOT NULL,
        INDEX idx_device_id (device_id)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);
    console.log('✅ 同步记录表创建成功');

    console.log('\n🎉 数据库初始化完成！');
    console.log(`📊 数据库名称: ${DB_NAME}`);
    
  } catch (error) {
    console.error('❌ 数据库初始化失败:', error);
    process.exit(1);
  } finally {
    if (connection) {
      await connection.end();
    }
  }
}

// 运行初始化
if (require.main === module) {
  initDatabase();
}

module.exports = { initDatabase };








