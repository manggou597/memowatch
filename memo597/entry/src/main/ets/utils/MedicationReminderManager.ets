/**
 * 用药提醒管理模块
 * 负责管理用药提醒的定时触发、震动和语音播报
 */

import { NetworkManager, ApiResponse } from './NetworkManager';

export interface MedicationReminder {
  id: string;              // 提醒ID
  medicationName: string;  // 药物名称
  quantity: string;        // 用药数量（如：1片、2粒等）
  time: string;           // 提醒时间（格式：HH:mm，如 "08:00"）
  enabled: boolean;       // 是否启用
  createdAt: number;      // 创建时间戳
}

export class MedicationReminderManager {
  private static instance: MedicationReminderManager;
  private reminders: MedicationReminder[] = [];
  private timers: Map<string, number> = new Map(); // 存储定时器ID
  private checkInterval: number | null = null; // 每分钟检查一次的定时器

  private constructor() {
    // 初始化时开始检查提醒
    this.startChecking();
    // 模拟从服务器接收的提醒数据（实际应该从API获取）
    this.loadRemindersFromServer();
  }

  public static getInstance(): MedicationReminderManager {
    if (!MedicationReminderManager.instance) {
      MedicationReminderManager.instance = new MedicationReminderManager();
    }
    return MedicationReminderManager.instance;
  }

  /**
   * 从服务器加载提醒数据（模拟）
   * TODO: 实际项目中应该从后端API获取
   */
  private loadRemindersFromServer(): void {
    // 模拟数据，实际应该从API获取
    // 示例：早上8点吃降压药1片，中午12点吃维生素2粒
    this.reminders = [
      {
        id: '1',
        medicationName: '降压药',
        quantity: '1片',
        time: '08:00',
        enabled: true,
        createdAt: Date.now()
      },
      {
        id: '2',
        medicationName: '维生素',
        quantity: '2粒',
        time: '12:00',
        enabled: true,
        createdAt: Date.now()
      }
    ];
    
    // 重新设置所有提醒
    this.scheduleAllReminders();
  }

  /**
   * 开始检查提醒
   */
  private startChecking(): void {
    // 每分钟检查一次是否有提醒需要触发
    this.checkInterval = setInterval(() => {
      this.checkAndTriggerReminders();
    }, 60000); // 60秒检查一次
    
    // 立即检查一次
    this.checkAndTriggerReminders();
  }

  /**
   * 检查并触发提醒
   */
  private checkAndTriggerReminders(): void {
    const now = new Date();
    const currentTime = `${now.getHours() < 10 ? '0' + now.getHours() : now.getHours()}:${now.getMinutes() < 10 ? '0' + now.getMinutes() : now.getMinutes()}`;
    
    this.reminders.forEach(reminder => {
      if (reminder.enabled && reminder.time === currentTime) {
        this.triggerReminder(reminder);
      }
    });
  }

  /**
   * 触发提醒
   */
  private triggerReminder(reminder: MedicationReminder): void {
    console.log(`[用药提醒] ${reminder.time} - ${reminder.medicationName} ${reminder.quantity}`);
    
    // 触发震动
    this.vibrate();
    
    // 触发语音播报
    this.speakReminder(reminder);
    
    // 通知UI更新（通过事件或回调）
    this.onReminderTriggered(reminder);
  }

  /**
   * 震动提醒
   */
  private vibrate(): void {
    // TODO: 使用 @ohos.vibrator 实现震动
    // 示例代码：
    // import vibrator from '@ohos.vibrator';
    // vibrator.startVibration({
    //   type: 'time',
    //   duration: 1000
    // }, {
    //   id: 0,
    //   usage: 'alarm'
    // });
    
    // 模拟震动日志
    console.log('[震动] 开始震动提醒');
  }

  /**
   * 语音播报提醒
   */
  private speakReminder(reminder: MedicationReminder): void {
    const text = `该吃药了，${reminder.medicationName}，${reminder.quantity}`;
    
    // TODO: 使用 @ohos.multimedia.audio 或 TTS API 实现语音播报
    // 示例代码：
    // import tts from '@ohos.multimedia.audio';
    // const ttsEngine = tts.getTtsEngine();
    // ttsEngine.speak(text, {
    //   language: 'zh-CN',
    //   speed: 1.0,
    //   volume: 1.0
    // });
    
    // 模拟语音播报日志
    console.log(`[语音播报] ${text}`);
  }

  /**
   * 提醒触发回调（用于通知UI）
   */
  private onReminderTriggered(reminder: MedicationReminder): void {
    // 可以通过事件总线或回调函数通知UI更新
    // 这里暂时使用日志
    console.log(`[UI通知] 显示提醒：${reminder.medicationName} ${reminder.quantity}`);
  }

  /**
   * 为所有提醒设置定时器
   */
  private scheduleAllReminders(): void {
    // 清除所有现有定时器
    this.timers.forEach((timerId) => {
      clearTimeout(timerId);
    });
    this.timers.clear();

    // 为每个启用的提醒设置定时器
    this.reminders.forEach(reminder => {
      if (reminder.enabled) {
        this.scheduleReminder(reminder);
      }
    });
  }

  /**
   * 为单个提醒设置定时器
   */
  private scheduleReminder(reminder: MedicationReminder): void {
    const timeParts = reminder.time.split(':');
    const hours = Number(timeParts[0]);
    const minutes = Number(timeParts[1]);
    const now = new Date();
    const targetTime = new Date();
    targetTime.setHours(hours, minutes, 0, 0);
    
    // 如果目标时间已过，设置为明天
    if (targetTime.getTime() <= now.getTime()) {
      targetTime.setDate(targetTime.getDate() + 1);
    }
    
    const delay = targetTime.getTime() - now.getTime();
    
    const timerId = setTimeout(() => {
      this.triggerReminder(reminder);
      // 每天重复
      this.scheduleReminder(reminder);
    }, delay);
    
    this.timers.set(reminder.id, timerId);
  }

  /**
   * 获取所有提醒
   */
  public getReminders(): MedicationReminder[] {
    return this.reminders;
  }

  /**
   * 添加提醒（从服务器同步）
   */
  public addReminder(reminder: MedicationReminder): void {
    this.reminders.push(reminder);
    if (reminder.enabled) {
      this.scheduleReminder(reminder);
    }
  }

  /**
   * 更新提醒
   */
  public updateReminder(reminder: MedicationReminder): void {
    const index = this.reminders.findIndex(r => r.id === reminder.id);
    if (index !== -1) {
      // 清除旧定时器
      const oldTimer = this.timers.get(reminder.id);
      if (oldTimer) {
        clearTimeout(oldTimer);
        this.timers.delete(reminder.id);
      }
      
      this.reminders[index] = reminder;
      if (reminder.enabled) {
        this.scheduleReminder(reminder);
      }
    }
  }

  /**
   * 删除提醒
   */
  public deleteReminder(id: string): void {
    const index = this.reminders.findIndex(r => r.id === id);
    if (index !== -1) {
      // 清除定时器
      const timerId = this.timers.get(id);
      if (timerId) {
        clearTimeout(timerId);
        this.timers.delete(id);
      }
      
      this.reminders.splice(index, 1);
    }
  }

  /**
   * 同步提醒数据（从服务器获取）
   */
  public async syncRemindersFromServer(deviceId?: string): Promise<void> {
    try {
      const networkManager = NetworkManager.getInstance();
      
      // 如果没有传入 deviceId，从 NetworkManager 获取
      const id = deviceId || networkManager.getDeviceId();
      const path = `/api/medication-reminders?deviceId=${encodeURIComponent(id)}`;
      
      const response: ApiResponse<MedicationReminder[]> = await networkManager.get<MedicationReminder[]>(path);
      
      if (response.code === 200 || response.data) {
        const data: MedicationReminder[] = Array.isArray(response.data) ? response.data : [];
        this.reminders = data.map((item: MedicationReminder) => {
          const reminder: MedicationReminder = {
            id: String(item.id || ''),
            medicationName: String(item.medicationName || ''),
            quantity: String(item.quantity || ''),
            time: String(item.time || ''),
            enabled: item.enabled !== undefined ? Boolean(item.enabled) : true,
            createdAt: Number(item.createdAt) || Date.now()
          };
          return reminder;
        });
        
        this.scheduleAllReminders();
        console.log('[同步] 用药提醒数据同步成功，共', this.reminders.length, '条');
      } else {
        console.error('[同步] 服务器返回错误:', response.message);
      }
    } catch (error) {
      console.error('[同步] 同步用药提醒数据失败:', error);
      // 如果同步失败，保持现有数据不变
    }
  }

  /**
   * 获取当前需要显示的提醒（即将到来的或正在提醒的）
   */
  public getCurrentReminder(): MedicationReminder | null {
    const now = new Date();
    const currentTime = `${now.getHours() < 10 ? '0' + now.getHours() : now.getHours()}:${now.getMinutes() < 10 ? '0' + now.getMinutes() : now.getMinutes()}`;
    
    // 查找当前时间的提醒
    return this.reminders.find(r => r.enabled && r.time === currentTime) || null;
  }

  /**
   * 获取下一个提醒
   */
  public getNextReminder(): MedicationReminder | null {
    const now = new Date();
    const currentMinutes = now.getHours() * 60 + now.getMinutes();
    
    let nextReminder: MedicationReminder | null = null;
    let minDiff = Infinity;
    
    this.reminders.forEach(reminder => {
      if (!reminder.enabled) return;
      
      const timeParts = reminder.time.split(':');
      const hours = Number(timeParts[0]);
      const minutes = Number(timeParts[1]);
      const reminderMinutes = hours * 60 + minutes;
      let diff = reminderMinutes - currentMinutes;
      
      // 如果时间已过，计算到明天的时间差
      if (diff < 0) {
        diff += 24 * 60;
      }
      
      if (diff < minDiff) {
        minDiff = diff;
        nextReminder = reminder;
      }
    });
    
    return nextReminder;
  }
}

export default MedicationReminderManager.getInstance();

