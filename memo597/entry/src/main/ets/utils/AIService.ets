/**
 * AIService: 大模型/后端服务占位接口
 * - freeDialog: 自由对话
 * - startTest / nextTest / submitTest: 测试题流程（阿尔兹海默症筛查）
 * 实际接入请参考文档，替换为 HTTP/WebSocket 到你们的 AI 服务。
 */

export interface DialogTurn {
  userText?: string;
  aiText?: string;
  timestamp: number;
}

export interface TestQuestion {
  id: string;
  type: 'memory' | 'orientation' | 'language' | 'attention';
  text: string;
  options?: string[]; // 可选题目
}

export interface TestResultSummary {
  score: number;        // 0-100
  riskLevel: 'low' | 'medium' | 'high';
  advice: string;
}

class AIService {
  private static instance: AIService;

  static getInstance(): AIService {
    if (!AIService.instance) {
      AIService.instance = new AIService();
    }
    return AIService.instance;
  }

  /** 自由对话：传入用户文本，返回 AI 回复（占位） */
  async freeDialog(userText: string): Promise<string> {
    // TODO: 调用后端大模型接口
    // 这里做个简单示例：
    if (userText.includes('日期') || userText.includes('今天')) {
      const d = new Date();
      return `今天是${d.getFullYear()}年${d.getMonth() + 1}月${d.getDate()}日`;
    }
    return '我在这里陪您聊天，也可以为您做阿尔兹海默症风险测试，要开始吗？';
  }

  /** 开始测试：返回第一题（占位） */
  async startTest(): Promise<TestQuestion> {
    return {
      id: 'q1',
      type: 'memory',
      text: '请复述：苹果、桌子、蓝色（稍后我会问您）',
    };
  }

  /** 下一题：根据上一题 ID 返回下一题（占位） */
  async nextTest(prevId: string): Promise<TestQuestion | null> {
    switch (prevId) {
      case 'q1':
        return { id: 'q2', type: 'orientation', text: '请说出今天是星期几？' };
      case 'q2':
        return { id: 'q3', type: 'attention', text: '请从100开始每次减去7，连续说三个结果。' };
      case 'q3':
        return { id: 'q4', type: 'language', text: '请复述刚才的三个词：苹果、桌子、蓝色。' };
      default:
        return null; // 结束
    }
  }

  /** 提交测试答案，返回评分与建议（占位） */
  async submitTest(answers: Record<string, string>): Promise<TestResultSummary> {
    // 简单占位打分逻辑：答题数量与关键词命中
    let score = 60;
    if (answers['q2'] && /一|二|三|四|五|六|日|天/.test(answers['q2'])) score += 10;
    if (answers['q3'] && /93|86|79/.test(answers['q3'])) score += 15;
    if (answers['q4'] && /(苹果).*(桌子).*(蓝色)/.test(answers['q4'])) score += 15;
    if (score > 100) score = 100;

    const riskLevel = score >= 80 ? 'low' : score >= 65 ? 'medium' : 'high';
    const advice = riskLevel === 'low' ? '目前风险较低，保持良好作息和运动。' :
                   riskLevel === 'medium' ? '建议持续观察并定期复测，如有异常请咨询医生。' :
                   '存在较高风险，建议尽快进行专业筛查与就医咨询。';

    return { score, riskLevel, advice };
  }
}

export default AIService.getInstance();


