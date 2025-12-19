/**
 * 心理疗愈模块管理器
 * 管理呼吸调节与微运动训练的计划、频次与提醒
 */

export interface BaseRoutine {
  id: string;
  title: string;
  description: string;
  durationMinutes: number;      // 单次时长（分钟）
  times: string[];              // 每日计划时间（HH:mm）
  enabled: boolean;
  completedAt: number[];        // 历史完成时间戳
}

export interface BreathingRoutine extends BaseRoutine {
  inhaleSeconds: number;        // 吸气时长
  holdSeconds: number;          // 屏息时长
  exhaleSeconds: number;        // 呼气时长
  cadenceLabel: string;         // 呼吸节奏标识（如 4-2-4）
}

export interface MicroMovementRoutine extends BaseRoutine {
  repetitions: number;          // 每次重复次数
  targetBodyPart: string;       // 目标部位
  holdSeconds: number;          // 单次保持时长
}

export interface SessionInfo {
  routineId: string;
  routineTitle: string;
  scheduledTime: string;
  remainingMinutes: number;
  isTomorrow: boolean;
}

export interface RoutineDailyProgress {
  completedToday: number;
  targetTotal: number;
}

type RoutineType = 'breathing' | 'movement';

export class TherapyManager {
  private static instance: TherapyManager;
  private breathingRoutines: BreathingRoutine[] = [];
  private movementRoutines: MicroMovementRoutine[] = [];
  private checkTimer: number | null = null;

  private constructor() {
    this.loadDefaultPlans();
    this.startBackgroundCheck();
  }

  public static getInstance(): TherapyManager {
    if (!TherapyManager.instance) {
      TherapyManager.instance = new TherapyManager();
    }
    return TherapyManager.instance;
  }

  /**
   * 模拟从服务器加载默认计划
   */
  private loadDefaultPlans(): void {
    const now = Date.now();
    this.breathingRoutines = [
      {
        id: 'breath-morning',
        title: '晨间腹式呼吸',
        description: '醒来后进行 5 分钟腹式呼吸，稳定一整天的情绪与心率。',
        durationMinutes: 5,
        times: ['08:00', '14:00', '20:30'],
        enabled: true,
        completedAt: [],
        inhaleSeconds: 4,
        holdSeconds: 2,
        exhaleSeconds: 4,
        cadenceLabel: '4-2-4'
      },
      {
        id: 'breath-evening',
        title: '睡前方块呼吸',
        description: '睡前进行 4-4-4-4 的方块呼吸，帮助放松入睡。',
        durationMinutes: 6,
        times: ['21:30'],
        enabled: true,
        completedAt: [],
        inhaleSeconds: 4,
        holdSeconds: 4,
        exhaleSeconds: 4,
        cadenceLabel: '4-4-4-4'
      }
    ];

    this.movementRoutines = [
      {
        id: 'movement-neck',
        title: '颈肩放松环绕',
        description: '缓慢转动颈部，放松僵硬肌肉，预防头晕。',
        durationMinutes: 4,
        times: ['09:30', '16:00'],
        enabled: true,
        completedAt: [],
        repetitions: 6,
        targetBodyPart: '颈肩',
        holdSeconds: 2
      },
      {
        id: 'movement-ankle',
        title: '踝关节泵',
        description: '坐姿抬腿勾伸踝关节，促进下肢血液循环。',
        durationMinutes: 3,
        times: ['11:30', '19:00'],
        enabled: true,
        completedAt: [],
        repetitions: 10,
        targetBodyPart: '下肢',
        holdSeconds: 1
      }
    ];

    // 初始化完成记录，假设用户首次打开时已完成部分训练
    this.breathingRoutines[0].completedAt.push(now - 3600 * 1000);
  }

  /**
   * 背景检查：每分钟校验是否到达计划时间
   */
  private startBackgroundCheck(): void {
    if (this.checkTimer) {
      clearInterval(this.checkTimer);
      this.checkTimer = null;
    }
    this.checkTimer = setInterval(() => {
      this.checkDueSessions();
    }, 60000);
    this.checkDueSessions();
  }

  private checkDueSessions(): void {
    const currentTime = this.buildTimeString(new Date());
    this.breathingRoutines.forEach(routine => {
      if (routine.enabled && routine.times.indexOf(currentTime) !== -1) {
        this.onSessionDue('breathing', routine);
      }
    });
    this.movementRoutines.forEach(routine => {
      if (routine.enabled && routine.times.indexOf(currentTime) !== -1) {
        this.onSessionDue('movement', routine);
      }
    });
  }

  private onSessionDue(type: RoutineType, routine: BaseRoutine): void {
    console.log(`[心理疗愈提醒] ${routine.title} (${type === 'breathing' ? '呼吸调节' : '微运动'}) 时间到`);
    // TODO: 集成华为手表振动或语音提醒能力
  }

  private buildTimeString(date: Date): string {
    const hours = date.getHours() < 10 ? `0${date.getHours()}` : `${date.getHours()}`;
    const minutes = date.getMinutes() < 10 ? `0${date.getMinutes()}` : `${date.getMinutes()}`;
    return `${hours}:${minutes}`;
  }

  private calculateNextSession(routine: BaseRoutine): SessionInfo | null {
    if (!routine.enabled || routine.times.length === 0) {
      return null;
    }

    const now = new Date();
    let minDiff = Number.MAX_VALUE;
    let selectedTime = routine.times[0];
    let occursTomorrow = false;

    routine.times.forEach(timeStr => {
      const nextDate = this.getNextDateForTime(timeStr);
      const diff = nextDate.getTime() - now.getTime();
      if (diff < minDiff) {
        minDiff = diff;
        selectedTime = timeStr;
        occursTomorrow = !this.isSameDay(now, nextDate);
      }
    });

    const remainingMinutes = Math.max(0, Math.round(minDiff / 60000));
    return {
      routineId: routine.id,
      routineTitle: routine.title,
      scheduledTime: selectedTime,
      remainingMinutes,
      isTomorrow: occursTomorrow
    };
  }

  private getNextDateForTime(timeStr: string): Date {
    const parts = timeStr.split(':');
    const hourStr = parts.length > 0 ? parts[0] : '0';
    const minuteStr = parts.length > 1 ? parts[1] : '0';
    const target = new Date();
    target.setHours(Number(hourStr), Number(minuteStr), 0, 0);
    if (target.getTime() <= Date.now()) {
      target.setDate(target.getDate() + 1);
    }
    return target;
  }

  private isSameDay(a: Date, b: Date): boolean {
    return a.getFullYear() === b.getFullYear() &&
      a.getMonth() === b.getMonth() &&
      a.getDate() === b.getDate();
  }

  private clipHistory(routine: BaseRoutine): void {
    if (routine.completedAt.length > 50) {
      routine.completedAt = routine.completedAt.slice(-50);
    }
  }

  private buildDailyProgress(routine: BaseRoutine): RoutineDailyProgress {
    const today = new Date();
    const completedToday = routine.completedAt.filter(timestamp => {
      const recordDate = new Date(timestamp);
      return this.isSameDay(today, recordDate);
    }).length;
    return {
      completedToday,
      targetTotal: routine.times.length
    };
  }

  public getBreathingRoutines(): BreathingRoutine[] {
    return this.breathingRoutines;
  }

  public getMicroMovementRoutines(): MicroMovementRoutine[] {
    return this.movementRoutines;
  }

  public getNextBreathingSession(): SessionInfo | null {
    return this.getNextSessionFromList(this.breathingRoutines);
  }

  public getNextMovementSession(): SessionInfo | null {
    return this.getNextSessionFromList(this.movementRoutines);
  }

  public getNextSessionForBreathingRoutine(id: string): SessionInfo | null {
    const routine = this.breathingRoutines.find(item => item.id === id);
    return routine ? this.calculateNextSession(routine) : null;
  }

  public getNextSessionForMovementRoutine(id: string): SessionInfo | null {
    const routine = this.movementRoutines.find(item => item.id === id);
    return routine ? this.calculateNextSession(routine) : null;
  }

  public markBreathingCompleted(id: string): void {
    const routine = this.breathingRoutines.find(item => item.id === id);
    if (routine) {
      routine.completedAt.push(Date.now());
      this.clipHistory(routine);
    }
  }

  public markMovementCompleted(id: string): void {
    const routine = this.movementRoutines.find(item => item.id === id);
    if (routine) {
      routine.completedAt.push(Date.now());
      this.clipHistory(routine);
    }
  }

  public getBreathingProgress(id: string): RoutineDailyProgress | null {
    const routine = this.breathingRoutines.find(item => item.id === id);
    return routine ? this.buildDailyProgress(routine) : null;
  }

  public getMovementProgress(id: string): RoutineDailyProgress | null {
    const routine = this.movementRoutines.find(item => item.id === id);
    return routine ? this.buildDailyProgress(routine) : null;
  }

  private getNextSessionFromList<T extends BaseRoutine>(list: T[]): SessionInfo | null {
    let closestSession: SessionInfo | null = null;
    list.forEach(routine => {
      const session = this.calculateNextSession(routine);
      if (!session) {
        return;
      }
      if (!closestSession || session.remainingMinutes < closestSession.remainingMinutes) {
        closestSession = session;
      }
    });
    return closestSession;
  }
}

export default TherapyManager.getInstance();


