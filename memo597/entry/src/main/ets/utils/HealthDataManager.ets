/**
 * 健康数据管理模块
 * 负责收集和管理用户的健康数据，包括心率、定位等信息
 */

import { NetworkManager, ApiResponse } from './NetworkManager';

export interface LocationData {
  latitude: number;  // 纬度
  longitude: number; // 经度
  timestamp: number; // 时间戳
  address?: string;  // 地址信息
}

export interface HealthData {
  heartRate: number;      // 心率 (bpm)
  stress?: number;         // 压力值 (0-100)
  bloodOxygen?: number;   // 血氧饱和度 (%)
  timestamp: number;      // 时间戳
  steps?: number;         // 步数
  calories?: number;      // 卡路里
  sleepHours?: number;    // 睡眠时长
}

export interface SyncData {
  location: LocationData;
  health: HealthData;
  deviceId: string;
  syncTime: number;
}

// 用于网络请求的健康数据结构
interface SyncHealthData {
  heartRate: number;
  stress?: number;
  bloodOxygen?: number;
  timestamp: number;
  steps?: number;
  calories?: number;
  sleepHours?: number;
}

// 用于网络请求的定位数据结构
interface SyncLocationData {
  latitude: number;
  longitude: number;
  timestamp: number;
  address?: string;
}

// 用于网络请求的数据结构
interface SyncRequestData {
  deviceId: string;
  health: SyncHealthData;
  location: SyncLocationData;
  syncTime: number;
}

export class HealthDataManager {
  private static instance: HealthDataManager;
  private locationData: LocationData | null = null;
  private healthData: HealthData | null = null;
  private syncInterval: number = 30000; // 30秒同步一次
  private syncTimer: number | null = null;
  private isConnected: boolean = false;
  private deviceId: string = 'MemoWatch_' + Date.now();

  private constructor() {
    // 初始化
    this.startDataCollection();
  }

  public static getInstance(): HealthDataManager {
    if (!HealthDataManager.instance) {
      HealthDataManager.instance = new HealthDataManager();
    }
    return HealthDataManager.instance;
  }

  /**
   * 开始数据收集
   */
  private startDataCollection(): void {
    // 模拟定时收集健康数据
    setInterval(() => {
      this.collectHealthData();
      this.collectLocationData();
    }, 5000); // 每5秒收集一次数据
  }

  /**
   * 收集健康数据（模拟）
   */
  private collectHealthData(): void {
    // 模拟心率数据：正常心率范围 60-100 bpm
    const heartRate = Math.floor(Math.random() * 40) + 60;
    // 模拟压力值：0-100，正常范围 20-60
    const stress = Math.floor(Math.random() * 40) + 20;
    // 模拟血氧饱和度：正常范围 95-100%
    const bloodOxygen = Math.floor(Math.random() * 5) + 95;
    
    this.healthData = {
      heartRate: heartRate,
      stress: stress,
      bloodOxygen: bloodOxygen,
      timestamp: Date.now(),
      steps: Math.floor(Math.random() * 100) + 5000, // 模拟步数
      calories: Math.floor(Math.random() * 50) + 200, // 模拟卡路里
      sleepHours: Math.floor(Math.random() * 3) + 7   // 模拟睡眠时长
    };
  }

  /**
   * 收集定位数据（模拟）
   */
  private collectLocationData(): void {
    // 模拟定位数据（示例坐标：北京市中心）
    this.locationData = {
      latitude: 39.9042 + (Math.random() - 0.5) * 0.01,  // 纬度
      longitude: 116.4074 + (Math.random() - 0.5) * 0.01, // 经度
      timestamp: Date.now(),
      address: '北京市朝阳区' // 模拟地址
    };
  }

  /**
   * 获取当前健康数据
   */
  public getHealthData(): HealthData | null {
    return this.healthData;
  }

  /**
   * 获取当前定位数据
   */
  public getLocationData(): LocationData | null {
    return this.locationData;
  }

  /**
   * 开始同步数据到小程序
   */
  public startSync(): void {
    if (this.isConnected && !this.syncTimer) {
      this.syncTimer = setInterval(() => {
        this.syncToMiniProgram();
      }, this.syncInterval);
      // 立即同步一次
      this.syncToMiniProgram();
    }
  }

  /**
   * 停止同步数据
   */
  public stopSync(): void {
    if (this.syncTimer) {
      clearInterval(this.syncTimer);
      this.syncTimer = null;
    }
  }

  /**
   * 同步数据到小程序
   */
  private syncToMiniProgram(): void {
    if (!this.locationData || !this.healthData) {
      return;
    }

    const syncData: SyncData = {
      location: this.locationData,
      health: this.healthData,
      deviceId: this.deviceId,
      syncTime: Date.now()
    };

    // TODO: 实际项目中这里应该调用HTTP API将数据发送到后端服务器
    // 后端服务器再推送到微信小程序
    console.log('同步数据到小程序:', JSON.stringify(syncData));
    
    // 模拟API调用
    this.sendDataToServer(syncData);
  }

  /**
   * 发送数据到服务器
   */
  private sendDataToServer(data: SyncData): void {
    // 使用 NetworkManager 发送数据
    const networkManager = NetworkManager.getInstance();
    
    // 将 SyncData 转换为 SyncRequestData 类型
    const healthObj: SyncHealthData = {
      heartRate: data.health.heartRate,
      stress: data.health.stress || 0,
      bloodOxygen: data.health.bloodOxygen || 0,
      timestamp: data.health.timestamp,
      steps: data.health.steps || 0,
      calories: data.health.calories || 0,
      sleepHours: data.health.sleepHours || 0
    };
    
    const locationObj: SyncLocationData = {
      latitude: data.location.latitude,
      longitude: data.location.longitude,
      timestamp: data.location.timestamp,
      address: data.location.address || ''
    };
    
    const requestData: SyncRequestData = {
      deviceId: data.deviceId,
      health: healthObj,
      location: locationObj,
      syncTime: data.syncTime
    };
    
    // 将对象转换为 Record 类型以符合 API 要求
    // 使用 JSON 序列化/反序列化来创建符合 Record 类型的对象
    const requestJson: string = JSON.stringify(requestData);
    const requestRecord: Record<string, Object | string | number | boolean | null> = JSON.parse(requestJson) as Record<string, Object | string | number | boolean | null>;
    
    networkManager.post<Record<string, Object | string | number | boolean | null>>('/api/sync', requestRecord)
      .then((response: ApiResponse<Record<string, Object | string | number | boolean | null>>) => {
        console.log(`[${new Date().toLocaleTimeString()}] 数据已同步到服务器`);
        console.log(`  定位: 纬度 ${data.location.latitude.toFixed(4)}, 经度 ${data.location.longitude.toFixed(4)}`);
        console.log(`  心率: ${data.health.heartRate} bpm`);
        console.log(`  步数: ${data.health.steps}`);
      })
      .catch((error: Object) => {
        const errorMsg: string = error.toString();
        console.error('数据同步失败:', errorMsg);
        // TODO: 实现数据缓存，网络恢复后重试
      });
  }

  /**
   * 设置连接状态
   */
  public setConnected(connected: boolean): void {
    this.isConnected = connected;
    if (connected) {
      this.startSync();
    } else {
      this.stopSync();
    }
  }

  /**
   * 获取连接状态
   */
  public getConnected(): boolean {
    return this.isConnected;
  }

  /**
   * 设置同步间隔（毫秒）
   */
  public setSyncInterval(interval: number): void {
    this.syncInterval = interval;
    if (this.isConnected) {
      this.stopSync();
      this.startSync();
    }
  }
}

// 导出单例实例
export default HealthDataManager.getInstance();

