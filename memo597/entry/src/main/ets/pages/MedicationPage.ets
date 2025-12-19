import { MedicationReminderManager, MedicationReminder } from '../utils/MedicationReminderManager';

@Component
export struct MedicationPage {
  @State reminders: MedicationReminder[] = [];
  @State currentReminder: MedicationReminder | null = null;
  @State nextReminder: MedicationReminder | null = null;
  private reminderManager: MedicationReminderManager = MedicationReminderManager.getInstance();
  private updateTimer: number | null = null;

  aboutToAppear(): void {
    this.loadReminders();
    this.startUpdating();
    // 从服务器同步提醒数据
    this.reminderManager.syncRemindersFromServer().then(() => {
      this.loadReminders();
    });
  }

  aboutToDisappear(): void {
    this.stopUpdating();
  }

  /**
   * 加载提醒数据
   */
  private loadReminders(): void {
    this.reminders = this.reminderManager.getReminders();
    this.currentReminder = this.reminderManager.getCurrentReminder();
    this.nextReminder = this.reminderManager.getNextReminder();
  }

  /**
   * 开始更新数据
   */
  private startUpdating(): void {
    // 每分钟更新一次，检查是否有新的提醒
    this.updateTimer = setInterval(() => {
      this.loadReminders();
    }, 60000); // 60秒更新一次
  }

  /**
   * 停止更新
   */
  private stopUpdating(): void {
    if (this.updateTimer) {
      clearInterval(this.updateTimer);
      this.updateTimer = null;
    }
  }

  build() {
    Scroll() {
      Column() {
        // 页面标题
        Text('用药提醒')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)
          .margin({ bottom: 12 })

        // 当前提醒（如果有）
        if (this.currentReminder) {
          this.buildCurrentReminderCard()
          
          Divider()
            .color('#333333')
            .margin({ top: 10, bottom: 10 })
        }

        // 下一个提醒
        if (this.nextReminder) {
          this.buildNextReminderCard()
          
          Divider()
            .color('#333333')
            .margin({ top: 10, bottom: 10 })
        }

        // 所有提醒列表
        if (this.reminders.length > 0) {
          Text('所有提醒')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .textAlign(TextAlign.Start)
            .margin({ top: 8, bottom: 8, left: 12 })
          
          ForEach(this.reminders, (reminder: MedicationReminder) => {
            this.buildReminderItem(reminder)
          })
        } else {
          // 无提醒时的提示
          Column() {
            Text('暂无用药提醒')
              .fontSize(14)
              .opacity(0.6)
              .margin({ top: 20 })
            Text('家人可在小程序端设置提醒')
              .fontSize(12)
              .opacity(0.5)
              .margin({ top: 8 })
          }
          .width('100%')
          .height(100)
          .justifyContent(FlexAlign.Center)
        }

        // 底部空白区域
        Blank()
          .height(30)
      }
      .width('100%')
      .padding({ top: 6, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Auto)
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  buildCurrentReminderCard() {
    Column() {
      Row() {
        Text('🔔 当前提醒')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF6B6B')
        Blank()
        Text('进行中')
          .fontSize(11)
          .fontColor('#FF6B6B')
          .opacity(0.8)
      }
      .width('100%')
      .height(30)
      .padding({ left: 10, right: 10 })

      Row() {
        Text('药物')
          .fontSize(13)
          .opacity(0.8)
        Blank()
        Text(this.currentReminder!.medicationName)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
      }
      .width('100%')
      .height(28)
      .padding({ left: 10, right: 10 })
      .margin({ top: 6 })

      Row() {
        Text('数量')
          .fontSize(13)
          .opacity(0.8)
        Blank()
        Text(this.currentReminder!.quantity)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
      }
      .width('100%')
      .height(28)
      .padding({ left: 10, right: 10 })
      .margin({ top: 4 })

      Row() {
        Text('时间')
          .fontSize(13)
          .opacity(0.8)
        Blank()
        Text(this.currentReminder!.time)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
      }
      .width('100%')
      .height(28)
      .padding({ left: 10, right: 10 })
      .margin({ top: 4 })
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .borderRadius(8)
    .backgroundColor('#2A1A1A')
    .border({
      width: 1,
      color: '#FF6B6B',
      style: BorderStyle.Solid
    })
    .margin({ left: 12, right: 12 })
  }

  @Builder
  buildNextReminderCard() {
    Column() {
      Row() {
        Text('⏰ 下一个提醒')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
        Blank()
        Text(this.nextReminder!.time)
          .fontSize(12)
          .fontColor('#4ECDC4')
      }
      .width('100%')
      .height(30)
      .padding({ left: 10, right: 10 })

      Row() {
        Text('药物')
          .fontSize(12)
          .opacity(0.8)
        Blank()
        Text(this.nextReminder!.medicationName)
          .fontSize(13)
      }
      .width('100%')
      .height(26)
      .padding({ left: 10, right: 10 })
      .margin({ top: 4 })

      Row() {
        Text('数量')
          .fontSize(12)
          .opacity(0.8)
        Blank()
        Text(this.nextReminder!.quantity)
          .fontSize(13)
      }
      .width('100%')
      .height(26)
      .padding({ left: 10, right: 10 })
      .margin({ top: 3 })
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
    .borderRadius(8)
    .backgroundColor('#1A1A1A')
    .margin({ left: 12, right: 12 })
  }

  @Builder
  buildReminderItem(reminder: MedicationReminder) {
    Row() {
      Column() {
        Text(reminder.medicationName)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Start)
        
        Text(`${reminder.quantity} · ${reminder.time}`)
          .fontSize(11)
          .opacity(0.6)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 状态指示
      Column() {
        Blank()
      }
      .width(6)
      .height(6)
      .borderRadius(3)
      .backgroundColor(reminder.enabled ? '#00FF00' : '#666666')
    }
    .width('100%')
    .height(50)
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .padding({ left: 12, right: 12 })
    .margin({ bottom: 6 })
    .borderRadius(8)
    .backgroundColor('#1A1A1A')
  }
}
