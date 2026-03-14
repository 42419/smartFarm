import router from '@ohos.router';
import { CloudDBService } from '../service/CloudDBService1';
import { crop } from '../model/crop';
import { prompt } from '@kit.ArkUI';

// 作物列表项接口定义
interface CropItem {
  name: string;               // 作物名称
  health: string;             // 健康状态
  icon: Resource;             // 图标资源
  bgColor: ResourceColor;     // 背景颜色
  cropImg?: string;           // 作物图片路径
}

// 作物详情数据接口（用于页面间传递）
interface CropDataToPass {
  cropName: string;           // 作物名称
  plantDate: string;          // 种植日期
  harvestDate: string;        // 预计收获日期
  area: number;               // 种植面积
  current: number;            // 当前生长阶段
  total: number;              // 总生长阶段数
  height: string;             // 高度
  leafCount: string;          // 叶片数量
  health: string;             // 健康状态
  yield: string;              // 预计产量
  environmentAnalysis1: number; // 环境分析1
  environmentAnalysis2: number; // 环境分析2
  environmentAnalysis3: number; // 环境分析3
  environmentAnalysis4: number; // 环境分析4
  environmentAnalysis5: number; // 环境分析5
  desc1: string;              // 描述1
  recommendation1: string;    // 建议1
  desc2: string;              // 描述2
  recommendation2: string;    // 建议2
  cropImg: string;            // 作物图片
  taskTime1: string;          // 任务时间1
  taskTime2: string;          // 任务时间2
}

// 作物列表页面组件
@Entry
@Component
export struct ListPage {
  private tabsController: TabsController = new TabsController(); // 标签页控制器
  @State currentTabIndex: number = 0;  // 当前标签页索引
  @State cropItems: Array<CropItem> = []; // 所有作物项
  @State filteredCropItems: Array<CropItem> = []; // 过滤后的作物项
  @State searchKey: string = '';      // 搜索关键字
  @State isLoading: boolean = false;  // 加载状态
  @State showEditButtons: boolean = false; // 是否显示编辑按钮
  @State selectedCropIndex: number = -1; // 选中的作物索引

  // 默认图标映射
  private getDefaultIcon(cropName: string): Resource {
    const iconMap: Record<string, Resource> = {
      '黄瓜': $r('app.media.sun'),
      '西红柿': $r('app.media.sun'),
      '茄子': $r('app.media.sun'),
      '豆角': $r('app.media.sun'),
      '辣椒': $r('app.media.sun'),
      '西葫芦': $r('app.media.sun'),
      '丝瓜': $r('app.media.sun'),
      '菠菜': $r('app.media.sun'),
      '芹菜': $r('app.media.sun'),
    };
    return iconMap[cropName] || $r('app.media.l_cucumber');
  }

  // 将数据库数据转换为界面数据
  private convertCropData(cropData: crop[]): CropItem[] {
    return cropData.map(item => {
      let bgColor = $r('app.color.health_good_light'); // 默认颜色（良好）
      if (item.getHealth() === '优秀') {
        bgColor = $r('app.color.health_excellent_light'); // 绿色（优秀）
      } else if (item.getHealth() === '一般') {
        bgColor = $r('app.color.health_fair_light'); // 红色（一般）
      }

      const cropItem: CropItem = {
        name: item.getCropName(),
        health: item.getHealth(),
        icon: this.getDefaultIcon(item.getCropName()),
        bgColor: bgColor,
        cropImg: item.getCropImg()
      };
      return cropItem;
    });
  }

  // 页面加载时初始化数据库并查询数据
  async aboutToAppear() {
    const initSuccess = await CloudDBService.init(getContext(this));
    if (initSuccess) {
      this.queryCropList();
    } else {
      console.error('数据库初始化失败');
    }
  }

  // 页面显示时刷新数据（从编辑页返回时会触发）
  onPageShow() {
    console.log('[ListPage] 页面显示，刷新数据');
    // 每次页面显示时重新查询数据，确保显示最新内容
    this.queryCropList();
  }

  // 页面消失时关闭数据库连接
  async aboutToDisappear() {
  }

  // 查询作物列表
  async queryCropList() {
    this.isLoading = true;
    try {
      // 调用云数据库服务查询作物数据
      const result = await CloudDBService.queryCrop(this.searchKey.trim());
      // 将数据库数据转换为界面显示格式
      this.cropItems = this.convertCropData(result);
      // 应用当前标签页的过滤条件
      this.applyFilter();
      this.isLoading = false;
    } catch (err) {
      this.isLoading = false;
      console.error('查询失败：' + JSON.stringify(err));
    }
  }

  // 根据当前选中的标签页过滤数据
  applyFilter() {
    let filtered = this.cropItems;
    switch (this.currentTabIndex) {
      case 0: // 全部作物
        filtered = this.cropItems;
        break;
      case 1: // 健康状态优秀
        filtered = this.cropItems.filter(item => item.health === '优秀');
        break;
      case 2: // 健康状态良好
        filtered = this.cropItems.filter(item => item.health === '良好');
        break;
      case 3: // 健康状态一般
        filtered = this.cropItems.filter(item => item.health === '一般');
        break;
    }
    this.filteredCropItems = filtered;
  }

  build() {
    Stack() {
      Column() {
        Navigation() {
          Column() {
            // 搜索栏
            Row() {
              TextInput({ placeholder: '搜索作物名称', text: this.searchKey })
                .onChange((value: string) => {
                  this.searchKey = value;
                })
                .width('65%')
                .height(40)
                .borderRadius(20)
                .padding({ left: 20 })
                .backgroundColor($r('app.color.background_gray'))
                .margin({ right: 10 })
                .onSubmit(() => {
                  this.queryCropList();
                })

              Button('搜索')
                .width('18%')
                .height(40)
                .borderRadius(20)
                .backgroundColor($r('app.color.secondary'))
                .clickEffect({ level: ClickEffectLevel.HEAVY })
                .onClick(() => {
                  this.queryCropList();
                })

              // 设置按钮
              Button({ type: ButtonType.Circle }) {
                Image($r('app.media.ic_share1'))
                  .width(20)
                  .height(20)
                  .fillColor($r('app.color.text_secondary'))
              }
              .width(40)
              .height(40)
              .backgroundColor($r('app.color.page_background'))
              .margin({ left: 8 })
              .onClick(() => {
                this.showEditButtons = !this.showEditButtons;
                if (!this.showEditButtons) {
                  this.selectedCropIndex = -1;
                }
              })
            }
            .width('100%')
            .padding(15)
            .justifyContent(FlexAlign.Center)

            // 标签页内容
            Tabs({ controller: this.tabsController, index: this.currentTabIndex }) {
              TabContent() {
                if (this.isLoading) {
                  this.buildLoadingView()
                } else {
                  Scroll() {
                    Column() {
                      this.buildCropGrid(this.cropItems.filter(item => true), 0) // 全部
                    }
                    .width('100%')
                    .alignItems(HorizontalAlign.Center)
                  }
                  .width('100%')
                  .layoutWeight(1)
                  .scrollable(this.cropItems.filter(item => true).length > 5 ? ScrollDirection.Vertical :
                    ScrollDirection.None)
                  .scrollBar(BarState.Off)
                  .edgeEffect(EdgeEffect.Spring)
                  .align(Alignment.Top)
                }
              }.tabBar(this.buildTabBar('全部', 0))
              .backgroundColor($r('app.color.card_background_light'))

              TabContent() {
                if (this.isLoading) {
                  this.buildLoadingView()
                } else {
                  Scroll() {
                    Column() {
                      this.buildCropGrid(this.cropItems.filter(item => item.health === '优秀'), 1) // 优秀
                    }
                    .width('100%')
                    .alignItems(HorizontalAlign.Center)
                  }
                  .width('100%')
                  .layoutWeight(1)
                  .scrollable(this.cropItems.filter(item => item.health === '优秀').length > 5 ?
                    ScrollDirection.Vertical : ScrollDirection.None)
                  .scrollBar(BarState.Off)
                  .edgeEffect(EdgeEffect.Spring)
                  .align(Alignment.Top)
                }
              }.tabBar(this.buildTabBar('优秀', 1))
              .backgroundColor($r('app.color.card_background_light'))

              TabContent() {
                if (this.isLoading) {
                  this.buildLoadingView()
                } else {
                  Scroll() {
                    Column() {
                      this.buildCropGrid(this.cropItems.filter(item => item.health === '良好'), 2) // 良好
                    }
                    .width('100%')
                    .alignItems(HorizontalAlign.Center)
                  }
                  .width('100%')
                  .layoutWeight(1)
                  .scrollable(this.cropItems.filter(item => item.health === '良好').length > 5 ?
                    ScrollDirection.Vertical : ScrollDirection.None)
                  .scrollBar(BarState.Off)
                  .edgeEffect(EdgeEffect.Spring)
                  .align(Alignment.Top)
                }
              }.tabBar(this.buildTabBar('良好', 2))
              .backgroundColor($r('app.color.card_background_light'))

              TabContent() {
                if (this.isLoading) {
                  this.buildLoadingView()
                } else {
                  Scroll() {
                    Column() {
                      this.buildCropGrid(this.cropItems.filter(item => item.health === '一般'), 3) // 一般
                    }
                    .width('100%')
                    .alignItems(HorizontalAlign.Center)
                  }
                  .width('100%')
                  .layoutWeight(1)
                  .scrollable(this.cropItems.filter(item => item.health === '一般').length > 5 ?
                    ScrollDirection.Vertical : ScrollDirection.None)
                  .scrollBar(BarState.Off)
                  .edgeEffect(EdgeEffect.Spring)
                  .align(Alignment.Top)
                }
              }.tabBar(this.buildTabBar('一般', 3))
              .backgroundColor($r('app.color.card_background_light'))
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
              color: $r('app.color.border_light'),
              startMargin: 16,
              endMargin: 16
            })
            .backgroundColor($r('app.color.card_background_light'))
          }
        }
        .title('作物列表')
        .titleMode(NavigationTitleMode.Mini)
        .navBarPosition(NavBarPosition.End)
        .hideBackButton(true)
        .backgroundColor($r('app.color.card_background_light'))
        .width('100%')
        .height('100%')
      }
      .backgroundColor($r('app.color.page_background'))
      .width('100%')
      .height('100%')

      // 悬浮添加按钮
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
      .position({ x: '78%', y: '87%' })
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
        router.pushUrl({
          url: 'pages/Addcrop'
        })
      })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  buildCropGrid(items: Array<CropItem>, tabIndex: number) {
    if (items.length === 0) {
      Column() {
        Text('暂无数据')
          .fontSize(16)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 50 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    } else {
      Grid() {
        ForEach(items, (item: CropItem, index?: number) => {
          GridItem() {
            Row() {
              // 左侧图片 - 优先显示数据库中的图片，否则显示默认图标
              if (item.cropImg) {
                Image(item.cropImg)
                  .width(60)
                  .height(60)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(8)
                  .margin({ right: 16 })
                  .alt('图片加载中...');
              } else {
                Image(item.icon)
                  .width(60)
                  .height(60)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(8)
                  .margin({ right: 16 });
              }

              // 右侧作物信息
              Column({ space: 8 }) {
                Text(item.name)
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis });

                Text('健康状态：' + item.health)
                  .fontSize(14)
                  .fontColor(this.getHealthColor(item.health))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis });
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              .justifyContent(FlexAlign.Center)

              // 操作按钮区域
              if (this.showEditButtons) {
                Column({ space: 4 }) {
                  Button('修改')
                    .width(60)
                    .height(28)
                    .fontSize(14)
                    .backgroundColor('#4CAF50')
                    .onClick(() => {
                      console.info(`修改 ${item.name}`);
                      this.editCrop(item.name);
                    })

                  Button('删除')
                    .width(60)
                    .height(28)
                    .fontSize(14)
                    .backgroundColor('#F44336')
                    .onClick(() => {
                      console.info(`删除 ${item.name}`);
                      this.deleteCrop(item.name);
                    })
                }
                .margin({ left: 8 })
                .opacity(this.selectedCropIndex === index ? 1 : 0.7)
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor(item.bgColor)
            .borderRadius(12)
            .shadow({
              radius: 8,
              color: $r('app.color.shadow_light'),
              offsetX: 0,
              offsetY: 2,
            })
            .animation({
              duration: 200,
              curve: Curve.EaseInOut,
            })
            .onClick(async (): Promise<void> => {
              if (this.showEditButtons) {
                this.selectedCropIndex = index || 0;
              } else {
                try {
                  const cropList = await CloudDBService.queryCrop(item.name);
                  if (cropList.length > 0) {
                    const originalCrop = cropList[0];
                    const cropDataToPass: CropDataToPass = {
                      cropName: originalCrop.getCropName() || '',
                      plantDate: originalCrop.getPlantDate() || '',
                      harvestDate: originalCrop.getHarvestDate() || '',
                      area: originalCrop.getArea() || 0,
                      current: originalCrop.getCurrent() || 0,
                      total: originalCrop.getTotal() || 0,
                      height: originalCrop.getHeight() || '',
                      leafCount: originalCrop.getLeafCount() || '',
                      health: originalCrop.getHealth() || '良好',
                      yield: originalCrop.getYield() || '',
                      environmentAnalysis1: originalCrop.getEnvironmentAnalysis1() || 0,
                      environmentAnalysis2: originalCrop.getEnvironmentAnalysis2() || 0,
                      environmentAnalysis3: originalCrop.getEnvironmentAnalysis3() || 0,
                      environmentAnalysis4: originalCrop.getEnvironmentAnalysis4() || 0,
                      environmentAnalysis5: originalCrop.getEnvironmentAnalysis5() || 0,
                      desc1: originalCrop.getDesc1() || '',
                      recommendation1: originalCrop.getRecommendation1() || '',
                      desc2: originalCrop.getDesc2() || '',
                      recommendation2: originalCrop.getRecommendation2() || '',
                      cropImg: originalCrop.getCropImg() || 'app.media.p_wheat',
                      taskTime1: originalCrop.getTaskTime1() || '今日',
                      taskTime2: originalCrop.getTaskTime2() || '3天后'
                    };

                    // 验证解构后的数据
                    console.log('ListPage 解构后的纯数据:', JSON.stringify(cropDataToPass));
                    const serializedData = JSON.stringify(cropDataToPass);
                    console.log('最终传递的序列化数据:', serializedData);

                    router.pushUrl({
                      url: 'pages/ProfilePage',
                      params: { cropData: serializedData }
                    }).then(() => {
                      console.log('跳转到详情页成功，已传递完整 cropData');
                    }).catch((err: Error) => {
                      console.error('跳转失败:', err.message);
                    });
                  }
                } catch (err) {
                  console.error('查询作物数据失败:', (err as Error).message);
                }
              }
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
      .padding({
        left: 16,
        right: 16,
        top: 16,
        bottom: 16
      })
      .width('100%');
    }
  }

  @Builder
  buildLoadingView() {
    Column() {
      LoadingProgress()
        .width(60)
        .height(60)
        .color('#4CAF50')
        .margin({ top: 50 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildTabBar(title: string, index: number) {
    Column() {
      Text(title)
        .fontSize(15)
        .fontWeight(this.currentTabIndex === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.currentTabIndex === index ? $r('app.color.success') : $r('app.color.text_hint'))
        .padding({ bottom: 8 })

      if (this.currentTabIndex === index) {
        Divider()
          .strokeWidth(2)
          .color($r('app.color.success'))
          .width(20)
          .borderRadius(1)
      }
    }
    .width('100%')
    .height(50)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.tabsController.changeIndex(index);
    })
  }

  private getHealthColor(health: string): string {
    switch (health) {
      case '优秀':
        return '#4CAF50';
      case '良好':
        return '#FF9800';
      case '一般':
        return '#F44336';
      default:
        return '#757575';
    }
  }

  // 修改作物
  private async editCrop(cropName: string): Promise<void> {
    console.log(`[ListPage] 开始编辑作物: ${cropName}`);

    try {
      await router.pushUrl({
        url: 'pages/Editcrop',
        params: {
          cropName: cropName
        }
      });
      console.log(`[ListPage] 跳转成功`);
    } catch (error) {
      console.error(`[ListPage] 路由跳转失败: ${JSON.stringify(error)}`);
      prompt.showToast({ message: '跳转失败' });
    }
  }

  // 删除作物
  private async deleteCrop(cropName: string): Promise<void> {
    console.info(`准备删除作物: ${cropName}`);

    // 显示确认对话框
    AlertDialog.show({
      title: '确认删除',
      message: `确定要删除作物"${cropName}"吗？\n此操作不可恢复。`,
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
          console.log('用户取消删除操作');
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#F44336',
        action: () => {
          console.log('用户确认删除，开始执行删除操作');
          this.executeDelete(cropName);
        }
      }
    });
  }

  // 执行删除操作
  private async executeDelete(cropName: string): Promise<void> {
    console.info(`正在删除作物: ${cropName}`);
    this.isLoading = true;
    try {
      const success = await CloudDBService.deleteCrop(cropName);
      if (success) {
        await this.queryCropList(); // 刷新作物列表
        this.showToastMessage(`作物 ${cropName} 删除成功`);
        console.log(`作物 ${cropName} 删除成功`);
      } else {
        this.showToastMessage(`作物 ${cropName} 删除失败`);
        console.error(`作物 ${cropName} 删除失败`);
      }
    } catch (err) {
      this.showToastMessage('删除作物失败: ' + JSON.stringify(err));
      console.error('删除作物失败:', JSON.stringify(err));
    } finally {
      this.isLoading = false;
    }
  }

  // Toast提示方法
  private showToastMessage(message: string) {
    prompt.showToast({
      message: message,
      duration: 2000
    });
  }
}
