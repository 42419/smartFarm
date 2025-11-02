import router from '@ohos.router';

interface CropItem {
  name: string;
  health: string;
  icon: Resource;
  bgColor: ResourceColor;
}

@Entry
@Component
export struct ListPage {
  private tabsController: TabsController = new TabsController();
  @State currentTabIndex: number = 0;

  private cropItems: Array<CropItem> = [
    {
      name: '黄瓜',
      health: '良好',
      icon: $r('app.media.l_cucumber'),
      bgColor: '#FFF3E0',
    },
    {
      name: '西红柿',
      health: '优秀',
      icon: $r('app.media.l_tomato'),
      bgColor: '#E8F5E9',
    },
    {
      name: '茄子',
      health: '良好',
      icon: $r('app.media.l_eggplant'),
      bgColor: '#FFF3E0',
    },
    {
      name: '豆角',
      health: '优秀',
      icon: $r('app.media.l_beans'),
      bgColor: '#E8F5E9',
    },
    {
      name: '辣椒',
      health: '良好',
      icon: $r('app.media.l_pepper'),
      bgColor: '#FFF3E0',//FFEBEE
    },
    {
      name: '西葫芦',
      health: '良好',
      icon: $r('app.media.l_zucchini'),
      bgColor: '#FFF3E0',
    },
    {
      name: '丝瓜',
      health: '优秀',
      icon: $r('app.media.l_towelgourd'),
      bgColor: '#E8F5E9',
    },
    {
      name: '菠菜',
      health: '良好',
      icon: $r('app.media.l_spinach'),
      bgColor: '#FFF3E0',
    },
    {
      name: '芹菜',
      health: '优秀',
      icon: $r('app.media.l_celery'),
      bgColor: '#E8F5E9',
    },
  ];

  build() {
    Stack() {
      Column() {
        Navigation() {
          Tabs({ controller: this.tabsController, index: this.currentTabIndex }) {
            TabContent() {
              this.buildCropGrid(this.cropItems)
            }.tabBar(this.buildTabBar('全部', 0))
            .backgroundColor('#FFFFFF')
            TabContent() {
              this.buildCropGrid(this.cropItems.filter(item => item.health === '优秀'))
            }.tabBar(this.buildTabBar('优秀', 1))
            .backgroundColor('#FFFFFF')
            TabContent() {
              this.buildCropGrid(this.cropItems.filter(item => item.health === '良好'))
            }.tabBar(this.buildTabBar('良好', 2))
            .backgroundColor('#FFFFFF')
            TabContent() {
              this.buildCropGrid(this.cropItems.filter(item => item.health === '差'))
            }.tabBar(this.buildTabBar('差', 3))
            .backgroundColor('#FFFFFF')//FFEBEE
          }
          .barMode(BarMode.Fixed)
          .barPosition(BarPosition.Start)
          .animationDuration(300)
          .onChange((index: number) => {
            this.currentTabIndex = index;
          })
          .scrollable(true)
          .barOverlap(false)
          .divider({
            strokeWidth: 0.5,
            color: '#EEEEEE',
            startMargin: 16,
            endMargin: 16
          })
          .backgroundColor(Color.White)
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

  @Builder buildTabBar(title: string, index: number) {
    Column({ space: 6 }) {
      Text(title)
        .fontSize(this.currentTabIndex === index ? 16 : 14)
        .fontWeight(this.currentTabIndex === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.currentTabIndex === index ? '#4CAF50' : '#666666')
        .animation({
          duration: 200,
          curve: Curve.EaseInOut,
        })
        .scale({
          x: this.currentTabIndex === index ? 1.05 : 1.0,
          y: this.currentTabIndex === index ? 1.05 : 1.0
        })
        .animation({
          duration: 200,
          curve: Curve.EaseInOut,
        });

      // 使用透明度和宽度变化控制指示器显示
      Divider()
        .strokeWidth(4)
        .color('#4CAF50')
        .width(this.currentTabIndex === index ? 30 : 0)
        .borderRadius(2)
        .opacity(this.currentTabIndex === index ? 1 : 0)
        .shadow({
          radius: 4,
          color: '#804CAF50',
          offsetX: 0,
          offsetY: 1
        })
        .animation({
          duration: 300,
          curve: Curve.EaseInOut,
        });
    }
    .width('100%')
    .height(56)
    .justifyContent(FlexAlign.Center)
    .padding({ top: 8, bottom: 8 })
    .backgroundColor(this.currentTabIndex === index ? '#F1F8E9' : Color.Transparent)
    .borderRadius({ topLeft: 8, topRight: 8 })
    .animation({
      duration: 300,
      curve: Curve.EaseInOut,
    })
    .onClick(() => {
      this.tabsController.changeIndex(index);
    })
    .gesture(
      TapGesture()
        .onAction(() => {
          // 点击时的缩放反馈
          animateTo({
            duration: 100,
            curve: Curve.EaseInOut,
          }, () => {
            // 点击反馈动画
          });
        })
    )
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