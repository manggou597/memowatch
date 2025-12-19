// 个人身份页面 - 显示设备ID和二维码
import { QRCodeGenerator } from '../utils/QRCodeGenerator';
import { NetworkManager } from '../utils/NetworkManager';

// 定义二维码数据接口
interface QRData {
  deviceId: string;
  type: string;
  timestamp: number;
}

// 老人信息接口
interface ElderInfo {
  elder_name: string;
  elder_age: number;
  emergency_contact: string;
  bind_time?: number;
}

@Component
export struct IdentityPage {
  @State deviceId: string = 'MemoWatch_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9);
  @State qrCodeData: string = '';
  @State elderName: string = '未设置';
  @State elderAge: string = '—';
  @State emergencyContact: string = '未设置';
  @State isLoading: boolean = true;
  private canvasRenderingContext: CanvasRenderingContext2D = new CanvasRenderingContext2D();
  private networkManager: NetworkManager = NetworkManager.getInstance();

  aboutToAppear(): void {
    // 从本地存储或全局配置加载deviceId
    this.loadDeviceId();
    // 生成二维码数据
    this.generateQRCodeData();
    // 加载老人信息
    this.loadElderInfo();
  }

  /**
   * 加载设备ID
   */
  private loadDeviceId(): void {
    // TODO: 从Preferences或AppStorage读取deviceId
    // 如果不存在，使用当前生成的deviceId
    // 这里先使用生成的deviceId
  }

  /**
   * 从服务器加载老人信息
   */
  private loadElderInfo(): void {
    this.isLoading = true;
    this.networkManager.get<Record<string, Object | string | number | boolean | null>>(`/api/devices/info?deviceId=${this.deviceId}`)
      .then((response) => {
        if (response.code === 200 && response.data) {
          const data = response.data as Record<string, Object | string | number | boolean | null>;
          this.elderName = (data.elder_name as string) || '未设置';
          this.elderAge = data.elder_age ? `${data.elder_age}` : '—';
          this.emergencyContact = (data.emergency_contact as string) || '未设置';
        } else if (response.code === 404) {
          // 设备未绑定，使用默认值
          this.elderName = '未设置';
          this.elderAge = '—';
          this.emergencyContact = '未设置';
        }
        this.isLoading = false;
      })
      .catch(() => {
        // 请求失败，使用默认值
        this.elderName = '未设置';
        this.elderAge = '—';
        this.emergencyContact = '未设置';
        this.isLoading = false;
      });
  }

  /**
   * 生成二维码数据（JSON格式）
   */
  private generateQRCodeData(): void {
    const qrData: QRData = {
      deviceId: this.deviceId,
      type: 'MemoWatch',
      timestamp: Date.now()
    };
    this.qrCodeData = JSON.stringify(qrData);
  }

  /**
   * Canvas渲染完成回调
   */
  private onReady(): void {
    if (this.canvasRenderingContext) {
      this.drawQRCode();
    }
  }

  /**
   * 绘制二维码
   */
  private drawQRCode(): void {
    if (this.canvasRenderingContext && this.qrCodeData) {
      // 清除画布
      this.canvasRenderingContext.clearRect(0, 0, 200, 200);
      
      // 绘制二维码（居中，大小120x120）
      const canvasSize = 200;
      const qrSize = 120;
      const x = (canvasSize - qrSize) / 2;
      const y = (canvasSize - qrSize) / 2;
      
      QRCodeGenerator.drawQRCode(this.canvasRenderingContext, this.qrCodeData, x, y, qrSize, 5);
    }
  }

  build() {
    Scroll() {
      Column() {
        // 页面标题
        Text('个人身份')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)
          .margin({ bottom: 12 })

        // 老人信息显示
        Column() {
          Text('老人信息')
            .fontSize(14)
            .opacity(0.8)
            .margin({ bottom: 12 })

          // 姓名
          Row() {
            Text('姓名')
              .fontSize(12)
              .opacity(0.7)
              .width(60)
            Text(this.elderName)
              .fontSize(13)
              .fontColor('#4ECDC4')
              .layoutWeight(1)
              .textAlign(TextAlign.End)
          }
          .width('100%')
          .margin({ bottom: 8 })

          // 年龄
          Row() {
            Text('年龄')
              .fontSize(12)
              .opacity(0.7)
              .width(60)
            Text(this.elderAge)
              .fontSize(13)
              .fontColor('#4ECDC4')
              .layoutWeight(1)
              .textAlign(TextAlign.End)
          }
          .width('100%')
          .margin({ bottom: 8 })

          // 紧急联系人
          Row() {
            Text('紧急联系人')
              .fontSize(12)
              .opacity(0.7)
              .width(60)
            Text(this.emergencyContact)
              .fontSize(13)
              .fontColor('#4ECDC4')
              .layoutWeight(1)
              .textAlign(TextAlign.End)
          }
          .width('100%')
        }
        .width('100%')
        .padding({ top: 12, bottom: 12, left: 12, right: 12 })
        .borderRadius(8)
        .backgroundColor('#1A1A1A')
        .margin({ bottom: 16 })

        // 设备ID显示
        Column() {
          Text('设备ID')
            .fontSize(14)
            .opacity(0.8)
            .margin({ bottom: 8 })
          
          Text(this.deviceId)
            .fontSize(12)
            .fontColor('#4ECDC4')
            .textAlign(TextAlign.Center)
            .padding({ left: 8, right: 8 })
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .padding({ top: 12, bottom: 12, left: 12, right: 12 })
        .borderRadius(8)
        .backgroundColor('#1A1A1A')
        .margin({ bottom: 16 })

        // 二维码显示区域
        Column() {
          Text('扫描二维码绑定')
            .fontSize(14)
            .opacity(0.8)
            .margin({ bottom: 12 })

          // 二维码Canvas区域
          Canvas(this.canvasRenderingContext)
            .width(200)
            .height(200)
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .margin({ bottom: 12 })
            .onReady(() => {
              this.onReady();
            })

          // 二维码数据（用于调试）
          Text('二维码数据:')
            .fontSize(10)
            .opacity(0.6)
            .margin({ bottom: 4 })
          
          Text(this.qrCodeData)
            .fontSize(8)
            .fontColor('#4ECDC4')
            .textAlign(TextAlign.Center)
            .padding({ left: 8, right: 8 })
            .maxLines(3)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .padding({ top: 12, bottom: 12, left: 12, right: 12 })
        .borderRadius(8)
        .backgroundColor('#1A1A1A')

        // 底部提示
        Blank()
          .height(40)
        
        Text('在小程序监护中心扫描此二维码')
          .fontSize(10)
          .opacity(0.5)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .padding({ top: 6, bottom: 30, left: 12, right: 12 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Auto)
    .edgeEffect(EdgeEffect.Spring)
  }
}

