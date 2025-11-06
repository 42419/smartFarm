import router from '@ohos.router';
import { CropDataService, CropItem } from '../model/CropData';

@Entry
@Component
export struct ListPage {
  @State currentTabIndex: number = 0;
  @State currentCropList: Array<CropItem> = [];
  @State refreshTrigger: number = 0; // 用于强制刷新
  private cropDataService: CropDataService = CropDataService.getInstance();

  aboutToAppear(): void {
    // 初始化数据
    this.updateCropList();
  }

  // 更新当前显示的作物列表
  private updateCropList(): void {
    // 根据当前Tab索引获取新数据
    let sourceList: Array<CropItem> = [];
    switch (this.currentTabIndex) {
      case 0:
        sourceList = this.cropDataService.getAllCrops();
        break;
      case 1:
        sourceList = this.cropDataService.getCropsByFilter({ health: '优秀' });
        break;
      case 2:
        sourceList = this.cropDataService.getCropsByFilter({ health: '良好' });
        break;
      case 3:
        sourceList = this.cropDataService.getCropsByFilter({ health: '差' });
        break;
      default:
        sourceList = this.cropDataService.getAllCrops();
    }

    // 直接重新赋值整个数组，强制触发状态更新
    this.currentCropList = sourceList.slice();

    console.log(`更新作物列表: Tab ${this.currentTabIndex}, 数量: ${this.currentCropList.length}`);
  }

  // 切换Tab
  private switchTab(index: number): void {
    console.log(`切换到Tab: ${index}`);
    this.currentTabIndex = index;
    this.updateCropList();
    // 强制触发UI刷新
    this.refreshTrigger = (this.refreshTrigger + 1) % 1000;
  }

  // 获取当前Tab的数据
  private getCurrentTabData(): Array<CropItem> {
    switch (this.currentTabIndex) {
      case 0:
        return this.cropDataService.getAllCrops();
      case 1:
        return this.cropDataService.getCropsByFilter({ health: '优秀' });
      case 2:
        return this.cropDataService.getCropsByFilter({ health: '良好' });
      case 3:
        return this.cropDataService.getCropsByFilter({ health: '差' });
      default:
        return this.cropDataService.getAllCrops();
    }
  }

  build() {
    Stack() {
      Column() {
        // 导航栏
        Navigation() {
          Column() {
            // 自定义Tab栏
            Row({ space: 0 }) {
              this.buildCustomTab('全部', 0)
              this.buildCustomTab('优秀', 1)
              this.buildCustomTab('良好', 2)
              this.buildCustomTab('差', 3)
            }
            .width('100%')
            .height(56)
            .backgroundColor(Color.White)
            .border({
              width: { bottom: 0.5 },
              color: '#EEEEEE'
            })

            // 内容区域
            Scroll() {
              if (this.currentTabIndex === 0) {
                this.buildCropGrid(this.cropDataService.getAllCrops())
              } else if (this.currentTabIndex === 1) {
                this.buildCropGrid(this.cropDataService.getCropsByFilter({ health: '优秀' }))
              } else if (this.currentTabIndex === 2) {
                this.buildCropGrid(this.cropDataService.getCropsByFilter({ health: '良好' }))
              } else if (this.currentTabIndex === 3) {
                this.buildCropGrid(this.cropDataService.getCropsByFilter({ health: '差' }))
              } else {
                this.buildCropGrid(this.cropDataService.getAllCrops())
              }
            }
            .width('100%')
            .layoutWeight(1)
            .scrollBar(BarState.Off)
            .edgeEffect(EdgeEffect.Spring)
          }
          .width('100%')
          .height('100%')
        }
        .title('作物列表')
        .titleMode(NavigationTitleMode.Mini)
        .navBarPosition(NavBarPosition.End)
        .hideBackButton(true)
        .backgroundColor(Color.White)
        .width('100%')
        .height('100%')
      }
      .backgroundColor('#F5F5F5')
      .width('100%')
      .height('100%')

      // 悬浮操作按钮
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.l_add'))
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .fillColor('#FFFFFF');
      }
      .width(56)
      .height(56)
      .backgroundColor('#00C853')
      .position({ x: '80%', y: '85%' })
      .shadow({
        radius: 12,
        color: '#40000000',
        offsetX: 0,
        offsetY: 4,
      })
      .animation({
        duration: 200,
        curve: Curve.EaseInOut,
      })
      .onClick(() => {
        console.info('点击了添加农场设备按钮');
      })
    }
    .width('100%')
    .height('100%')
  }


  @Builder buildCropGrid(items: Array<CropItem>) {
    Grid() {
      ForEach(items, (item: CropItem, index?: number) => {
        GridItem() {
          Row() {
            // 左侧图片
            Image(item.icon)
              .width(60)
              .height(60)
              .objectFit(ImageFit.Cover)
              .borderRadius(8)
              .margin({ right: 16 });

            // 右侧作物信息
            Column({ space: 8 }) {
              Text(item.name)
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis });

              Text('健康状态：'+item.health)
                .fontSize(14)
                .fontColor(this.getHealthColor(item.health))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis });
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .justifyContent(FlexAlign.Center)
          }
          .width('100%')
          .padding(16)
          .backgroundColor(item.bgColor)
          .borderRadius(12)
          .shadow({
            radius: 8,
            color: '#1A000000',
            offsetX: 0,
            offsetY: 2,
          })
          .animation({
            duration: 200,
            curve: Curve.EaseInOut,
          })
          .onClick(() => {
            console.info(`点击了 ${item.name}`);
            router.pushUrl({
              url: 'pages/ProfilePage',
              params: {
                name: item.name,
                health: item.health
              }
            }).catch((err: Error) => {
              console.error('跳转到详情页面失败:', err);
            });
          })
        }
        .animation({
          duration: 300,
          curve: Curve.EaseInOut,
          delay: index ? index * 50 : 0,
        });
      });
    }
    .columnsTemplate('1fr')
    .rowsGap(12)
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .width('100%');
  }

  @Builder buildCustomTab(title: string, index: number) {
    Column({ space: 4 }) {
      // 文字内容
      Text(title)
        .fontSize(this.currentTabIndex === index ? 16 : 15)
        .fontWeight(this.currentTabIndex === index ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.currentTabIndex === index ? '#2E7D32' : '#757575');

      // 简单的下划线指示器
      if (this.currentTabIndex === index) {
        Divider()
          .strokeWidth(3)
          .color('#4CAF50')
          .width(40)
          .borderRadius(1.5);
      }
    }
    .layoutWeight(1)
    .height(56)
    .justifyContent(FlexAlign.Center)
    .padding({ top: 8, bottom: 8 })
    .backgroundColor(this.currentTabIndex === index ? '#E8F5E9' : Color.Transparent)
    .borderRadius(12)
    .onClick(() => {
      this.switchTab(index);
    })
  }

  private getHealthColor(health: string): string {
    switch (health) {
      case '优秀':
        return '#4CAF50';
      case '良好':
        return '#FF9800';
      case '差':
        return '#F44336';
      default:
        return '#757575';
    }
  }
}
