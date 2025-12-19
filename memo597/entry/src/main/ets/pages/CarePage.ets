import { HealthDataManager, HealthData, LocationData } from '../utils/HealthDataManager';

@Component
export struct CarePage {
  @State isPhoneConnected: boolean = false; // 手机连接状态
  @State currentHeartRate: number = 0; // 当前心率
  @State currentStress: number = 0; // 当前压力值
  @State currentBloodOxygen: number = 0; // 当前血氧
  @State currentLocation: string = '未获取'; // 当前位置
  @State lastSyncTime: string = '从未同步'; // 最后同步时间
  private healthDataManager: HealthDataManager = HealthDataManager.getInstance();
  private updateTimer: number | null = null;

  aboutToAppear(): void {
    // 页面出现时开始更新数据
    this.startDataUpdate();
    // 初始化连接状态
    this.isPhoneConnected = this.healthDataManager.getConnected();
  }

  aboutToDisappear(): void {
    // 页面消失时停止更新
    this.stopDataUpdate();
  }

  /**
   * 开始数据更新
   */
  private startDataUpdate(): void {
    // 立即更新一次
    this.updateHealthData();
    // 每2秒更新一次数据
    this.updateTimer = setInterval(() => {
      this.updateHealthData();
    }, 2000);
  }

  /**
   * 停止数据更新
   */
  private stopDataUpdate(): void {
    if (this.updateTimer) {
      clearInterval(this.updateTimer);
      this.updateTimer = null;
    }
  }

  /**
   * 更新健康数据
   */
  private updateHealthData(): void {
    const healthData: HealthData | null = this.healthDataManager.getHealthData();
    const locationData: LocationData | null = this.healthDataManager.getLocationData();
    
    if (healthData) {
      this.currentHeartRate = healthData.heartRate;
      this.currentStress = healthData.stress || 0;
      this.currentBloodOxygen = healthData.bloodOxygen || 0;
    }
    
    if (locationData) {
      // 优先显示地址，如果没有地址才显示经纬度
      this.currentLocation = locationData.address || '未获取';
    }
    
    // 如果已连接，更新同步时间
    if (this.isPhoneConnected) {
      const now = new Date();
      const hours = now.getHours() < 10 ? `0${now.getHours()}` : `${now.getHours()}`;
      const minutes = now.getMinutes() < 10 ? `0${now.getMinutes()}` : `${now.getMinutes()}`;
      const seconds = now.getSeconds() < 10 ? `0${now.getSeconds()}` : `${now.getSeconds()}`;
      this.lastSyncTime = `${hours}:${minutes}:${seconds}`;
    }
  }

  build() {
    Scroll() {
      Column() {
        // 页面标题
        Text('远程关怀')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)
          .margin({ bottom: 8 })

        // 功能项列表
        Column() {
          // 手机互联设置项
          this.buildPhoneConnectionItem()
          
          // 分隔线
          Divider()
            .color('#333333')
            .margin({ top: 8, bottom: 8 })
          
          // 实时数据显示（仅在连接时显示）
          if (this.isPhoneConnected) {
            this.buildRealTimeDataItem()
          }
        }
        .width('100%')
        .padding({ left: 12, right: 12 })
        
        // 底部空白区域，确保最后一行内容完整显示
        Blank()
          .height(40)
      }
      .width('100%')
      .padding({ top: 6, bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Auto)
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  buildPhoneConnectionItem() {
    Row() {
      Column() {
        Text('手机互联')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Start)
        
        Text(this.isPhoneConnected ? '已连接小程序' : '未连接')
          .fontSize(10)
          .opacity(0.6)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 连接状态指示器和开关
      Row() {
        // 状态指示点
        Column() {
          Blank()
        }
        .width(6)
        .height(6)
        .borderRadius(3)
        .backgroundColor(this.isPhoneConnected ? '#00FF00' : '#666666')
        .margin({ right: 6 })
        
        // 连接/断开按钮
        Text(this.isPhoneConnected ? '断开' : '连接')
          .fontSize(12)
          .fontColor(this.isPhoneConnected ? '#FF6B6B' : '#4ECDC4')
      }
      .onClick(() => {
        this.toggleConnection();
      })
    }
    .width('100%')
    .height(50)
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .padding({ left: 10, right: 10 })
    .borderRadius(8)
    .backgroundColor('#1A1A1A')
  }

  /**
   * 切换连接状态
   */
  private toggleConnection(): void {
    this.isPhoneConnected = !this.isPhoneConnected;
    // 更新数据管理器中的连接状态
    this.healthDataManager.setConnected(this.isPhoneConnected);
    
    if (this.isPhoneConnected) {
      // 连接时立即更新一次数据
      this.updateHealthData();
      // 更新最后同步时间
      const now = new Date();
      const hours = now.getHours() < 10 ? `0${now.getHours()}` : `${now.getHours()}`;
      const minutes = now.getMinutes() < 10 ? `0${now.getMinutes()}` : `${now.getMinutes()}`;
      const seconds = now.getSeconds() < 10 ? `0${now.getSeconds()}` : `${now.getSeconds()}`;
      this.lastSyncTime = `${hours}:${minutes}:${seconds}`;
    } else {
      // 断开连接
      this.lastSyncTime = '已断开';
    }
  }

  @Builder
  buildRealTimeDataItem() {
    Column() {
      // 标题
      Row() {
        Text('实时数据')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Start)
        
        Blank()
        
        // 同步状态
        Text('同步中...')
          .fontSize(10)
          .fontColor('#4ECDC4')
          .opacity(0.8)
      }
      .width('100%')
      .height(30)
      .padding({ left: 10, right: 10 })

      // 心率数据
      Row() {
        Text('心率')
          .fontSize(12)
          .opacity(0.8)
        Blank()
        Text(`${this.currentHeartRate} bpm`)
          .fontSize(12)
          .fontColor('#FF6B6B')
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .height(26)
      .padding({ left: 10, right: 10 })
      .margin({ top: 4 })

      // 压力数据
      Row() {
        Text('压力')
          .fontSize(12)
          .opacity(0.8)
        Blank()
        Text(`${this.currentStress}`)
          .fontSize(12)
          .fontColor('#f4a259')
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .height(26)
      .padding({ left: 10, right: 10 })
      .margin({ top: 3 })

      // 血氧数据
      Row() {
        Text('血氧')
          .fontSize(12)
          .opacity(0.8)
        Blank()
        Text(`${this.currentBloodOxygen}%`)
          .fontSize(12)
          .fontColor('#4ECDC4')
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .height(26)
      .padding({ left: 10, right: 10 })
      .margin({ top: 3 })

      // 定位数据
      Row() {
        Text('位置')
          .fontSize(12)
          .opacity(0.8)
        Blank()
        Text(this.currentLocation)
          .fontSize(10)
          .fontColor('#4ECDC4')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .constraintSize({ maxWidth: '60%' })
      }
      .width('100%')
      .height(26)
      .padding({ left: 10, right: 10 })
      .margin({ top: 3 })

      // 最后同步时间
      Row() {
        Text('同步时间')
          .fontSize(10)
          .opacity(0.6)
        Blank()
        Text(this.lastSyncTime)
          .fontSize(10)
          .opacity(0.6)
          .fontWeight(FontWeight.Normal)
      }
      .width('100%')
      .height(28)
      .padding({ left: 10, right: 10, bottom: 4 })
      .margin({ top: 3, bottom: 8 })
    }
    .width('100%')
    .padding({ top: 8, bottom: 12 })
    .borderRadius(8)
    .backgroundColor('#1A1A1A')
  }
}
