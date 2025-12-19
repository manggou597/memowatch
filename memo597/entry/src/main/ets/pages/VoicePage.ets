import SpeechManager from '../utils/SpeechManager';
import RiskAssessmentManager from '../utils/RiskAssessmentManager';
import AIService, { TestQuestion, TestResultSummary } from '../utils/AIService';

interface DialogMessage {
  role: 'user' | 'ai';
  text: string;
  time: number;
}

@Component
export struct VoicePage {
  // 语音监测 & 历史
  @State dialogHistory: DialogMessage[] = []
  @State monitoring: boolean = false
  @State risk: string = '—'
  @State autoMonitor: boolean = false

  // 测试评估
  @State inTest: boolean = false
  @State currentQuestion: TestQuestion | null = null
  @State answers: Map<string, string> = new Map<string, string>()
  @State testResult: TestResultSummary | null = null

  // 统一按钮字体大小
  private buttonFontSize: number = 14

  private speech = SpeechManager
  private riskMgr = RiskAssessmentManager
  private ai = AIService

  aboutToAppear(): void {
    // 读取自动监测设置并按需启动
    const saved = AppStorage.Get<boolean>('voice_auto_monitor')
    this.autoMonitor = saved ?? false
    if (this.autoMonitor && !this.monitoring) {
      this.onToggleMonitor()
    }
  }

  aboutToDisappear(): void {
    if (this.monitoring) {
      this.speech.stopRecognition()
      this.monitoring = false
    }
  }

  build() {
    Scroll() {
      Column() {
        // 标题
        Text('语音监测')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)
          .margin({ bottom: 8 })

        // 语音监测卡片
        this.buildVoiceMonitorCard()

        // 分隔
        Divider().color('#333333').margin({ top: 10, bottom: 10 })

        // 阿尔兹海默症测试评估卡片
        this.buildTestAssessCard()

        Blank().height(30)
      }
      .width('100%')
      .padding({ left: 12, right: 12, bottom: 16, top: 6 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Auto)
  }

  // 语音监测卡片：按钮（历史对话 / 播报建议）+ 自动监测开关
  @Builder
  buildVoiceMonitorCard() {
    Column() {
      // 自动监测开关
      Row() {
        Text('自动监测')
          .fontSize(14)
        Blank()
        Toggle({ type: ToggleType.Switch, isOn: this.autoMonitor })
          .onChange((value: boolean) => {
            this.autoMonitor = value
            AppStorage.SetOrCreate('voice_auto_monitor', value)
            if (value && !this.monitoring) {
              this.onToggleMonitor()
            } else if (!value && this.monitoring) {
              this.onToggleMonitor()
            }
          })
      }
      .width('100%')
      .height(28)

      // 最新快照
      Text(`最新：${this.risk}`)
        .fontSize(12)
        .opacity(0.8)
        .margin({ top: 4, bottom: 6 })

      // 两个按钮纵向排列（去掉开启监测）
      Column() {
        Button('历史对话')
          .type(ButtonType.Capsule)
          .width(120)
          .fontSize(this.buttonFontSize)
          .onClick(() => this.showHistory())

        Button('播报建议')
          .type(ButtonType.Capsule)
          .width(120)
          .fontSize(this.buttonFontSize)
          .margin({ top: 8 })
          .onClick(() => this.onSpeakAdvice())
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)

      // 历史预览（最近一条）
      if (this.dialogHistory.length > 0) {
        Text(`最近: ${this.dialogHistory[this.dialogHistory.length - 1].text}`)
          .fontSize(11)
          .opacity(0.6)
          .margin({ top: 8 })
      }
    }
    .width('100%')
    .padding({ top: 8, bottom: 8, left: 10, right: 10 })
    .borderRadius(8)
    .backgroundColor('#1A1A1A')
  }

  // 测试评估卡片（恢复）
  @Builder
  buildTestAssessCard() {
    Column() {
      // 标题
      Text('阿尔兹海默症测试评估')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .margin({ bottom: 6 })

      // 开始/结束按钮置于标题下方并居中，宽度与其它按钮一致
      Column() {
        Button(this.inTest ? '结束' : '开始')
          .type(ButtonType.Capsule)
          .fontSize(this.buttonFontSize)
          .width(120)
          .onClick(() => this.onToggleTest())
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)

      if (this.testResult) {
        Text(`评分：${this.testResult.score}，风险：${this.testResult.riskLevel}`)
          .fontSize(13)
          .margin({ top: 6 })
        Text(this.testResult.advice)
          .fontSize(12)
          .opacity(0.8)
          .margin({ top: 4 })
      } else if (this.inTest) {
        if (this.currentQuestion) {
          Text(this.currentQuestion.text)
            .fontSize(14)
            .margin({ top: 6, bottom: 6 })

          Row() {
            Button('录音作答')
              .type(ButtonType.Capsule)
              .fontSize(this.buttonFontSize)
              .onClick(() => this.answerByVoice())
            Blank()
            Button('下一题')
              .type(ButtonType.Capsule)
              .fontSize(this.buttonFontSize)
              .onClick(() => this.nextQuestion())
          }
          .width('100%')
        } else {
          Text('准备下一题...')
            .fontSize(12)
            .opacity(0.7)
            .margin({ top: 6 })
        }
      } else {
        Text('说明：测试包含记忆/定向/注意/语言等环节，由 AI 评分')
          .fontSize(12)
          .opacity(0.7)
          .margin({ top: 6 })
      }
    }
    .width('100%')
    .padding({ top: 8, bottom: 8, left: 10, right: 10 })
    .borderRadius(8)
    .backgroundColor('#1A1A1A')
  }

  private onToggleMonitor() {
    if (this.monitoring) {
      this.speech.stopRecognition()
      this.monitoring = false
      return
    }
    this.monitoring = true
    this.speech.startRecognition((res) => {
      // 记录历史
      if (res.text) {
        const msg: DialogMessage = { role: 'user', text: res.text, time: res.timestamp }
        this.dialogHistory.push(msg)
      }
      // 风险快照
      this.riskMgr.ingest(res)
      const snap = this.riskMgr.getLatestSnapshot()
      if (snap) this.risk = `语速${snap.wordsPerMinute}/停顿${snap.pauseFrequency}%/风险${snap.compositeRisk}`
    })
  }

  // 测试评估逻辑（恢复）
  private async onToggleTest() {
    if (this.inTest) {
      // 提交
      this.inTest = false
      this.currentQuestion = null
      const payload: Record<string, string> = this.mapToObject(this.answers)
      this.testResult = await this.ai.submitTest(payload)
      return
    }
    // 开始
    this.answers = new Map<string, string>()
    this.testResult = null
    this.inTest = true
    this.currentQuestion = await this.ai.startTest()
  }

  private answerByVoice() {
    // 识别一条最终文本作为答案
    let captured = ''
    this.speech.startRecognition((res) => {
      if (res.isFinal) {
        captured = res.text
        if (this.currentQuestion) {
          const qid = this.currentQuestion.id
          this.answers.set(qid, captured)
        }
        this.speech.stopRecognition()
      }
    })
  }

  private async nextQuestion() {
    if (!this.currentQuestion) return
    const next = await this.ai.nextTest(this.currentQuestion.id)
    if (next) {
      this.currentQuestion = next
    } else {
      // 题目结束：提交
      this.inTest = false
      const payload: Record<string, string> = this.mapToObject(this.answers)
      this.testResult = await this.ai.submitTest(payload)
    }
  }

  private mapToObject(m: Map<string, string>): Record<string, string> {
    const obj: Record<string, string> = {} as Record<string, string>
    m.forEach((v, k) => { obj[k] = v })
    return obj
  }

  private onSpeakAdvice() {
    const snap = this.riskMgr.getLatestSnapshot()
    if (!snap) return
    const advice = snap.compositeRisk >= 80 ? '风险较高，建议尽快专业筛查。' : snap.compositeRisk >= 60 ? '风险中等，建议持续观察与规律作息。' : '风险较低，保持良好习惯。'
    this.speech.speak(advice)
  }

  private showHistory() {
    const last = this.dialogHistory.slice(-6).map(m => m.text).join(' | ')
    AlertDialog.show({
      message: last.length > 0 ? last : '暂无历史对话',
      primaryButton: { value: '关闭', action: () => {} }
    })
  }
}


