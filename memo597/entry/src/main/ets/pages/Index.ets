import { VoicePage } from './VoicePage';
import { TherapyPage } from './TherapyPage';
import { MedicationPage } from './MedicationPage';
import { CarePage } from './CarePage';
import { IdentityPage } from './IdentityPage';

interface CrownEventLike {
  delta?: number;
  offset?: number;
  value?: number;
}

@Entry
@Component
struct Index {
  private titles: string[] = ['语音监测', '心理疗愈', '用药提醒', '远程关怀', '个人身份'];
  @State currentIndex: number = 0;
  private controller: SwiperController = new SwiperController();
  @State activeMenu: number | undefined = undefined; // 未选中时为主菜单

  @Builder
  buildSubPage() {
    // 使用水平 Swiper 实现左右滑动返回
    Column() {
      // 水平滑动容器
      Swiper() {
        // 左侧空白页（滑动到此页返回）
        Column() {
          Blank()
        }
        .width('100%')
        .height('100%')

        // 中间页面：实际内容
        Column() {
          if (this.activeMenu === 0) {
            VoicePage()
          } else if (this.activeMenu === 1) {
            TherapyPage()
          } else if (this.activeMenu === 2) {
            MedicationPage()
          } else if (this.activeMenu === 3) {
            CarePage()
          } else {
            IdentityPage()
          }
        }
        .width('100%')
        .height('100%')

        // 右侧空白页（滑动到此页返回）
        Column() {
          Blank()
        }
        .width('100%')
        .height('100%')
      }
      .cachedCount(1)
      .index(1) // 默认显示中间页面
      .indicator(false) // 隐藏指示器
      .onChange((index: number) => {
        // 滑动到左侧(0)或右侧(2)页面时返回主菜单
        if (index === 0 || index === 2) {
          this.activeMenu = undefined;
        }
      })
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  buildMainMenu() {
    Column() {
      // 垂直切屏主菜单（一次一屏）
      Swiper(this.controller) {
        ForEach(this.titles, (title: string, index?: number) => {
          Column() {
            // 顶部应用名
            Text('MemoWatch')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .opacity(0.9)
              .textAlign(TextAlign.Center)
              .margin({ bottom: 12 })
            
            // 主标题
            Text(title)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .textAlign(TextAlign.Center)
              .maxLines(2)
              .onClick(() => this.openByIndex(index ?? 0))
          }
          .height('100%')
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .padding(16) // 圆屏安全边距
        })
      }
      .vertical(true)
      .loop(false)
      .index(this.currentIndex)
      .onChange((idx: number) => this.currentIndex = idx)
      .height('100%')
      // 表冠滚动控制：正向向下、反向向上
      .onDigitalCrown((event: CrownEvent) => {
        const e = event as CrownEventLike;
        const step: number = (e.delta ?? e.offset ?? e.value ?? 0);
        if (step !== 0) {
          if (step > 0 && this.currentIndex < this.titles.length - 1) {
            this.controller.showNext();
          } else if (step < 0 && this.currentIndex > 0) {
            this.controller.showPrevious();
          }
        }
      })
    }
    .height('100%')
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    // 单一根容器：根据 activeMenu 条件渲染不同内容
    Column() {
      if (this.activeMenu !== undefined) {
        this.buildSubPage()
      } else {
        this.buildMainMenu()
      }
    }
    .height('100%')
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  private openByIndex(index: number) {
    this.activeMenu = index;
  }

}