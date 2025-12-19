import therapyManagerInstance, {
  BreathingRoutine,
  MicroMovementRoutine,
  TherapyManager
} from '../utils/TherapyManager';
import speechManager from '../utils/SpeechManager';

@Component
export struct TherapyPage {
  @State breathingRoutines: BreathingRoutine[] = [];
  @State movementRoutines: MicroMovementRoutine[] = [];
  @State isTraining: boolean = false;
  @State trainingType: 'breathing' | 'movement' | null = null;
  @State currentRoutine: BreathingRoutine | MicroMovementRoutine | null = null;

  private therapyManager: TherapyManager = therapyManagerInstance;
  private speech = speechManager;
  private trainingTimer: number | null = null;
  private breathCycleTimer: number | null = null;
  private currentBreathStep: 'inhale' | 'hold' | 'exhale' | null = null;
  private movementStepTimer: number | null = null;
  private currentMovementStep: number = 0;

  aboutToAppear(): void {
    this.refreshData();
  }

  private refreshData(): void {
    this.breathingRoutines = this.therapyManager.getBreathingRoutines().slice();
    this.movementRoutines = this.therapyManager.getMicroMovementRoutines().slice();
  }

  private startBreathingTraining(routine: BreathingRoutine): void {
    if (this.isTraining) return;
    
    this.isTraining = true;
    this.trainingType = 'breathing';
    this.currentRoutine = routine;
    this.currentBreathStep = null;

    // 开始语音指导
    this.speech.speak(`开始${routine.title}，训练时长${routine.durationMinutes}分钟，请跟随我的指导进行呼吸练习。`);
    
    // 设置总训练时长
    const totalDuration = routine.durationMinutes * 60 * 1000;
    this.trainingTimer = setTimeout(() => {
      if (this.isTraining) {
        this.completeTraining();
      }
    }, totalDuration);
    
    // 延迟后开始第一个呼吸周期
    setTimeout(() => {
      this.startBreathCycle(routine);
    }, 3000);
  }

  private startBreathCycle(routine: BreathingRoutine): void {
    if (!this.isTraining || this.trainingType !== 'breathing') return;

    // 吸气阶段
    this.currentBreathStep = 'inhale';
    this.speech.speak('请慢慢吸气');
    
    setTimeout(() => {
      if (!this.isTraining) return;
      // 屏息阶段
      this.currentBreathStep = 'hold';
      this.speech.speak('屏住呼吸');
      
      setTimeout(() => {
        if (!this.isTraining) return;
        // 呼气阶段
        this.currentBreathStep = 'exhale';
        this.speech.speak('慢慢呼气');
        
        setTimeout(() => {
          if (!this.isTraining) return;
          // 继续下一个周期
          this.startBreathCycle(routine);
        }, routine.exhaleSeconds * 1000);
      }, routine.holdSeconds * 1000);
    }, routine.inhaleSeconds * 1000);
  }

  private startMovementTraining(routine: MicroMovementRoutine): void {
    if (this.isTraining) return;
    
    this.isTraining = true;
    this.trainingType = 'movement';
    this.currentRoutine = routine;
    this.currentMovementStep = 0;

    // 开始语音指导
    this.speech.speak(`开始${routine.title}，请跟随我的指导进行动作练习。`);
    
    // 延迟后开始第一个动作
    setTimeout(() => {
      this.startMovementStep(routine);
    }, 3000);
  }

  private startMovementStep(routine: MicroMovementRoutine): void {
    if (!this.isTraining || this.trainingType !== 'movement') return;

    this.currentMovementStep++;
    
    if (this.currentMovementStep > routine.repetitions) {
      // 完成所有动作
      this.completeTraining();
      return;
    }

    // 播报动作指导
    this.speech.speak(`第${this.currentMovementStep}次，请${routine.description}，保持${routine.holdSeconds}秒`);
    
    // 等待保持时间后继续下一个动作
    setTimeout(() => {
      if (this.isTraining) {
        this.startMovementStep(routine);
      }
    }, (routine.holdSeconds + 2) * 1000); // 保持时间 + 2秒缓冲
  }

  private completeTraining(): void {
    this.stopTraining();
    
    if (this.trainingType === 'breathing' && this.currentRoutine) {
      this.therapyManager.markBreathingCompleted((this.currentRoutine as BreathingRoutine).id);
      this.speech.speak('呼吸练习完成，您做得很好！');
    } else if (this.trainingType === 'movement' && this.currentRoutine) {
      this.therapyManager.markMovementCompleted((this.currentRoutine as MicroMovementRoutine).id);
      this.speech.speak('动作练习完成，您做得很好！');
    }
    
    this.refreshData();
  }

  private stopTraining(): void {
    this.isTraining = false;
    this.trainingType = null;
    this.currentRoutine = null;
    this.currentBreathStep = null;
    this.currentMovementStep = 0;
    
    if (this.trainingTimer) {
      clearTimeout(this.trainingTimer);
      this.trainingTimer = null;
    }
    if (this.breathCycleTimer) {
      clearTimeout(this.breathCycleTimer);
      this.breathCycleTimer = null;
    }
    if (this.movementStepTimer) {
      clearTimeout(this.movementStepTimer);
      this.movementStepTimer = null;
    }
  }

  build() {
    if (this.isTraining) {
      // 训练状态页面
      this.buildTrainingPage()
    } else {
      // 训练选择页面
      this.buildSelectionPage()
    }
  }

  @Builder
  buildSelectionPage() {
    Scroll() {
      Column() {
        // 标题
        Text('心理疗愈')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)
          .margin({ top: 16, bottom: 8 })

        Text('跟随语音指导完成训练')
          .fontSize(14)
          .opacity(0.7)
          .textAlign(TextAlign.Center)
          .margin({ bottom: 20 })

        // 呼吸训练区域
        Column() {
          Text('呼吸练习')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .margin({ bottom: 6 })

          ForEach(this.breathingRoutines,
            (routine: BreathingRoutine) => this.buildBreathingButton(routine),
            (routine: BreathingRoutine) => routine.id)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ left: 16, right: 16, top: 16, bottom: 16 })
        .margin({ bottom: 20 })
        .borderRadius(12)
        .backgroundColor($r('app.color.card_background'))

        // 运动训练区域
        Column() {
          Text('姿势练习')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .margin({ bottom: 6 })

          ForEach(this.movementRoutines,
            (routine: MicroMovementRoutine) => this.buildMovementButton(routine),
            (routine: MicroMovementRoutine) => routine.id)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ left: 16, right: 16, top: 16, bottom: 16 })
        .margin({ bottom: 20 })
        .borderRadius(12)
        .backgroundColor($r('app.color.card_background'))

        Blank().height(30)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  buildTrainingPage() {
    // 使用 Swiper 处理左右滑动返回
    Swiper() {
      // 左侧空白页（滑动到此页返回选择页面）
      Column() {
        Blank()
      }
      .width('100%')
      .height('100%')

      // 中间页面：训练内容
      Column() {
        // 标题
        Text(this.trainingType === 'breathing' ? '呼吸练习' : '姿势练习')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)
          .margin({ top: 20, bottom: 8 })

        // 训练状态显示
        if (this.trainingType === 'breathing' && this.currentBreathStep) {
          Column() {
            Text(this.getBreathStepText())
              .fontSize(32)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.breathing_text_color'))
              .margin({ bottom: 8 })

            Text('请跟随语音指导进行')
              .fontSize(16)
              .opacity(0.7)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.trainingType === 'movement') {
          Column() {
            Text(`第 ${this.currentMovementStep} 次`)
              .fontSize(32)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.movement_text_color'))
              .margin({ bottom: 8 })

            if (this.currentRoutine) {
              Text((this.currentRoutine as MicroMovementRoutine).description)
                .fontSize(15)
                .opacity(0.8)
                .textAlign(TextAlign.Center)
                .maxLines(4)
                .lineHeight(20)
                .margin({ bottom: 8, left: 12, right: 12 })
            }
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        }

        // 结束训练按钮
        Button('结束训练')
          .type(ButtonType.Capsule)
          .fontSize(16)
          .constraintSize({ maxWidth: 180 })
          .width('80%')
          .height(50)
          .backgroundColor($r('app.color.button_stop_background'))
          .fontColor($r('app.color.button_text_white'))
          .margin({ top: 4, bottom: 20 })
          .onClick(() => {
            this.stopTraining();
            this.speech.speak('训练已结束');
          })
      }
      .width('100%')
      .height('100%')
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      // 右侧空白页（滑动到此页返回选择页面）
      Column() {
        Blank()
      }
      .width('100%')
      .height('100%')
    }
    .cachedCount(1)
    .index(1)
    .indicator(false)
    .onChange((index: number) => {
      // 滑动到左侧(0)或右侧(2)页面时返回选择页面
      if (index === 0 || index === 2) {
        this.stopTraining();
        this.speech.speak('训练已结束');
      }
    })
    .width('100%')
    .height('100%')
  }

  private getBreathStepText(): string {
    switch (this.currentBreathStep) {
      case 'inhale':
        return '吸气中...';
      case 'hold':
        return '屏息中...';
      case 'exhale':
        return '呼气中...';
      default:
        return '准备中...';
    }
  }

  @Builder
  private buildBreathingButton(routine: BreathingRoutine) {
    Button(routine.title)
      .type(ButtonType.Capsule)
      .fontSize(18)
      .width('100%')
      .height(60)
      .backgroundColor($r('app.color.button_breathing_background'))
      .fontColor($r('app.color.button_text_white'))
      .margin({ bottom: 6 })
      .enabled(!this.isTraining)
      .onClick(() => this.startBreathingTraining(routine))
  }

  @Builder
  private buildMovementButton(routine: MicroMovementRoutine) {
    Button(routine.title)
      .type(ButtonType.Capsule)
      .fontSize(18)
      .width('100%')
      .height(60)
      .backgroundColor($r('app.color.button_movement_background'))
      .fontColor($r('app.color.button_text_white'))
      .margin({ bottom: 6 })
      .enabled(!this.isTraining)
      .onClick(() => this.startMovementTraining(routine))
  }
}
