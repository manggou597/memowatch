import SpeechManager, { ASRResult } from './SpeechManager';

export interface StreamRiskSnapshot {
  timestamp: number;
  wordsPerMinute: number;   // 语速
  pauseFrequency: number;   // 停顿频率（基于空白/无输出）
  repetitionScore: number;  // 重复度评分（重复短语）
  inversionScore: number;   // 语序异常（粗略关键词匹配占位）
  compositeRisk: number;    // 综合风险 0-100（越高越风险）
}

class RiskAssessmentManager {
  private static instance: RiskAssessmentManager;
  private history: ASRResult[] = [];
  private snapshots: StreamRiskSnapshot[] = [];
  private lastTick: number = Date.now();

  static getInstance(): RiskAssessmentManager {
    if (!RiskAssessmentManager.instance) {
      RiskAssessmentManager.instance = new RiskAssessmentManager();
    }
    return RiskAssessmentManager.instance;
  }

  /**
   * 供外部在 ASR 回调中调用，输入识别结果，内部形成风险快照
   */
  ingest(asr: ASRResult): void {
    this.history.push(asr);
    const now = Date.now();

    // 计算语速: 最近30秒内的字数/分钟（简化：汉字数）
    const windowMs = 30000;
    const recent = this.history.filter(h => now - h.timestamp <= windowMs);
    const chars = recent.map(r => r.text).join('').length;
    const wordsPerMinute = Math.round((chars / (windowMs / 60000)));

    // 粗略停顿频率：最近30秒内空白或重复“嗯、啊”的条目占比
    const pauses = recent.filter(r => /(^\s*$)|([嗯啊]{1,3}$)/.test(r.text)).length;
    const pauseFrequency = recent.length > 0 ? Math.round((pauses / recent.length) * 100) : 0;

    // 重复度：最近短语重复计数（极简占位）
    const tokens = recent.map(r => r.text).join(' ').split(/\s+/);
    const last10 = tokens.slice(-10);
    const uniqueLast10 = new Set(last10);
    const repetitionScore = last10.length > 0 ? Math.round(((last10.length - uniqueLast10.size) / last10.length) * 100) : 0;

    // 语序异常：粗略检测关键倒装词（占位）
    const inversion = recent.filter(r => /(把.*给)|(被.*了)/.test(r.text)).length;
    const inversionScore = Math.min(100, inversion * 10);

    // 综合风险（占位线性组合，后续由后端大模型替代）
    // 风险升高因素：过低/过高语速、停顿频繁、重复高、倒装多
    let risk = 0;
    if (wordsPerMinute < 80 || wordsPerMinute > 220) risk += 25;
    risk += Math.min(25, Math.round(pauseFrequency * 0.25));
    risk += Math.min(25, Math.round(repetitionScore * 0.25));
    risk += Math.min(25, Math.round(inversionScore * 0.25));

    const snapshot: StreamRiskSnapshot = {
      timestamp: now,
      wordsPerMinute,
      pauseFrequency,
      repetitionScore,
      inversionScore,
      compositeRisk: Math.min(100, risk)
    };
    this.snapshots.push(snapshot);
  }

  getLatestSnapshot(): StreamRiskSnapshot | null {
    if (this.snapshots.length === 0) return null;
    return this.snapshots[this.snapshots.length - 1];
  }

  getHistory(limit: number = 20): StreamRiskSnapshot[] {
    return this.snapshots.slice(-limit);
  }
}

export default RiskAssessmentManager.getInstance();


