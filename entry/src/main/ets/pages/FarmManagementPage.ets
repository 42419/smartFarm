import router from '@ohos.router';

interface FarmInfo {
  name: string;
  area: number;
  location: string;
  owner: string;
  establishedDate: string;
  greenhouseCount: number;
  cropTypes: string[];
}

interface GreenhouseInfo {
  id: string;
  name: string;
  area: number;
  currentCrop: string;
  plantingDate: string;
  expectedHarvest: string;
  status: string;
  temperature: number;
  humidity: number;
}

interface CropInfo {
  id: string;
  name: string;
  position: string;
  phone: string;
  joinDate: string;
  responsibilities: string[];
}

@Entry
@Component
export struct FarmManagementPage { //农场管理
  @State selectedTab: number = 0;
  @State farmInfo: FarmInfo = {
    name: '星露谷农场',
    area: 5.2,
    location: '江苏省苏州市',
    owner: '张农场主',
    establishedDate: '2020-03-15',
    greenhouseCount: 3,
    cropTypes: ['芹菜', '黄瓜', '茄子', '辣椒', '菠菜', '丝瓜', '豆角', '西红柿', '西葫芦']
  };
  @State greenhouseList: Array<GreenhouseInfo> = [
    {
      id: '1',
      name: '温室A',
      area: 1.8,
      currentCrop: '西红柿',
      plantingDate: '2024-09-15',
      expectedHarvest: '2024-12-15',
      status: '生长期',
      temperature: 26.5,
      humidity: 65
    },
    {
      id: '2',
      name: '温室B',
      area: 1.5,
      currentCrop: '黄瓜',
      plantingDate: '2024-10-01',
      expectedHarvest: '2024-12-01',
      status: '结果期',
      temperature: 25.8,
      humidity: 70
    },
    {
      id: '3',
      name: '温室C',
      area: 1.9,
      currentCrop: '茄子',
      plantingDate: '2024-09-20',
      expectedHarvest: '2024-12-20',
      status: '开花期',
      temperature: 27.2,
      humidity: 62
    }
  ];
  @State staffList: Array<CropInfo> = [
    {
      id: '1',
      name: '张农',
      position: '农场主管',
      phone: '138****5678',
      joinDate: '2020-03-15',
      responsibilities: ['农场整体管理', '生产计划制定', '人员调度']
    },
    {
      id: '2',
      name: '李农',
      position: '技术员',
      phone: '139****1234',
      joinDate: '2021-06-20',
      responsibilities: ['设备维护', '病虫害监测', '技术指导']
    },
    {
      id: '3',
      name: '王农',
      position: '种植员',
      phone: '137****9876',
      joinDate: '2022-01-10',
      responsibilities: ['日常种植管理', '灌溉作业', '采收工作']
    }
  ];

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .onClick(() => {
            router.back();
          })

        Text('农场管理')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 选项卡
      Row({ space: 0 }) {
        Text('农场概览')
          .fontSize(16)
          .fontColor(this.selectedTab === 0 ? '#007AFF' : '#666666')
          .padding({
            left: 20,
            right: 20,
            top: 12,
            bottom: 12
          })
          .onClick(() => {
            this.selectedTab = 0;
          })

        Text('温室管理')
          .fontSize(16)
          .fontColor(this.selectedTab === 1 ? '#007AFF' : '#666666')
          .padding({
            left: 20,
            right: 20,
            top: 12,
            bottom: 12
          })
          .onClick(() => {
            this.selectedTab = 1;
          })

        Text('人员管理')
          .fontSize(16)
          .fontColor(this.selectedTab === 2 ? '#007AFF' : '#666666')
          .padding({
            left: 20,
            right: 20,
            top: 12,
            bottom: 12
          })
          .onClick(() => {
            this.selectedTab = 2;
          })
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .margin({ left: 16, right: 16, top: 16 })

      // 内容区域
      if (this.selectedTab === 0) {
        // 农场概览
        Scroll() {
          Column({ space: 16 }) {
            // 农场基本信息
            Column({ space: 12 }) {
              Text('基本信息')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              Column({ space: 8 }) {
                Row() {
                  Text('农场名称')
                    .fontSize(14)
                    .fontColor('#666666')
                    .width(80)

                  Text(this.farmInfo.name)
                    .fontSize(16)
                    .fontColor('#333333')
                    .layoutWeight(1)
                }
                .width('100%')

                Row() {
                  Text('农场面积')
                    .fontSize(14)
                    .fontColor('#666666')
                    .width(80)

                  Text(`${this.farmInfo.area} 亩`)
                    .fontSize(16)
                    .fontColor('#333333')
                    .layoutWeight(1)
                }
                .width('100%')

                Row() {
                  Text('所在位置')
                    .fontSize(14)
                    .fontColor('#666666')
                    .width(80)

                  Text(this.farmInfo.location)
                    .fontSize(16)
                    .fontColor('#333333')
                    .layoutWeight(1)
                }
                .width('100%')

                Row() {
                  Text('农场主')
                    .fontSize(14)
                    .fontColor('#666666')
                    .width(80)

                  Text(this.farmInfo.owner)
                    .fontSize(16)
                    .fontColor('#333333')
                    .layoutWeight(1)
                }
                .width('100%')

                Row() {
                  Text('成立时间')
                    .fontSize(14)
                    .fontColor('#666666')
                    .width(80)

                  Text(this.farmInfo.establishedDate)
                    .fontSize(16)
                    .fontColor('#333333')
                    .layoutWeight(1)
                }
                .width('100%')
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .shadow({
              radius: 4,
              color: 0x0F000000,
              offsetX: 0,
              offsetY: 1
            })

            // 农场统计
            Column({ space: 12 }) {
              Text('农场统计')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              Column({ space: 30 }) {
                Row({ space: 30 }) {
                  Column({ space: 4 }) {
                    Text(`${this.farmInfo.greenhouseCount}`)
                      .fontSize(24)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333333')

                    Text('温室数量')
                      .fontSize(14)
                      .fontColor('#666666')
                  }
                  .width('33%')
                  .height(80)
                  .padding(12)
                  .backgroundColor('#F5F5F5')
                  .borderRadius(8)
                  .justifyContent(FlexAlign.Center)

                  Column({ space: 4 }) {
                    Text(`${this.farmInfo.cropTypes.length}`)
                      .fontSize(24)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333333')

                    Text('作物种类')
                      .fontSize(14)
                      .fontColor('#666666')
                  }
                  .width('33%')
                  .height(80)
                  .padding(12)
                  .backgroundColor('#F5F5F5')
                  .borderRadius(8)
                  .justifyContent(FlexAlign.Center)
                }

                Row({ space: 30 }) {
                  Column({ space: 4 }) {
                    Text(`${this.staffList.length}`)
                      .fontSize(24)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333333')

                    Text('工作人员')
                      .fontSize(14)
                      .fontColor('#666666')
                  }
                  .width('33%')
                  .height(80)
                  .padding(12)
                  .backgroundColor('#F5F5F5')
                  .borderRadius(8)
                  .justifyContent(FlexAlign.Center)

                  Column({ space: 4 }) {
                    Text('3')
                      .fontSize(24)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333333')

                    Text('设备数量')
                      .fontSize(14)
                      .fontColor('#666666')
                  }
                  .width('33%')
                  .height(80)
                  .padding(12)
                  .backgroundColor('#F5F5F5')
                  .borderRadius(8)
                  .justifyContent(FlexAlign.Center)
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .shadow({
                radius: 4,
                color: 0x0F000000,
                offsetX: 0,
                offsetY: 1
              })
            }


            // 种植作物
            Column({ space: 12 }) {
              Text('种植作物')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(this.farmInfo.cropTypes, (crop: string) => {
                  Text(crop)
                    .fontSize(14)
                    .fontColor('#333333')
                    .padding({
                      left: 12,
                      right: 12,
                      top: 6,
                      bottom: 6
                    })
                    .margin({
                      left: 6,
                      right: 6,
                      top: 10,
                      bottom: 10
                    })
                    .backgroundColor('#E6F3FF')
                    .borderRadius(16)
                })
              }
              .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .shadow({
              radius: 4,
              color: 0x0F000000,
              offsetX: 0,
              offsetY: 1
            })
          }
          .width('100%')
          .padding(16)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      } else if (this.selectedTab === 1) {
        // 温室管理
        List({ space: 12 }) {
          ForEach(this.greenhouseList, (greenhouse: GreenhouseInfo) => {
            ListItem() {
              Column({ space: 12 }) {
                Row() {
                  Text(greenhouse.name)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .layoutWeight(1)

                  Text(greenhouse.status)
                    .fontSize(14)
                    .fontColor('#007AFF')
                    .padding({
                      left: 8,
                      right: 8,
                      top: 4,
                      bottom: 4
                    })
                    .backgroundColor('#E6F3FF')
                    .borderRadius(4)
                }

                Row({ space: 16 }) {
                  Row({ space: 4 }) {
                    Text('🌱')
                      .fontSize(14)

                    Text(greenhouse.currentCrop)
                      .fontSize(14)
                      .fontColor('#666666')
                  }

                  Row({ space: 4 }) {
                    Text('📐')
                      .fontSize(14)

                    Text(`${greenhouse.area}亩`)
                      .fontSize(14)
                      .fontColor('#666666')
                  }

                  Row({ space: 4 }) {
                    Text('🌡️')
                      .fontSize(14)

                    Text(`${greenhouse.temperature}°C`)
                      .fontSize(14)
                      .fontColor('#666666')
                  }

                  Row({ space: 4 }) {
                    Text('💧')
                      .fontSize(14)

                    Text(`${greenhouse.humidity}%`)
                      .fontSize(14)
                      .fontColor('#666666')
                  }
                }

                Row({ space: 16 }) {
                  Text(`种植日期: ${greenhouse.plantingDate}`)
                    .fontSize(14)
                    .fontColor('#666666')

                  Text(`预计采收: ${greenhouse.expectedHarvest}`)
                    .fontSize(14)
                    .fontColor('#666666')
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .shadow({
                radius: 4,
                color: 0x0F000000,
                offsetX: 0,
                offsetY: 1
              })
              .onClick(() => {
              })
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 16 })
        .scrollBar(BarState.Off)
      } else {
        // 人员管理
        List({ space: 12 }) {
          ForEach(this.staffList, (staff: CropInfo) => {
            ListItem() {
              Column({ space: 12 }) {
                Row() {
                  Text(staff.name)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .layoutWeight(1)

                  Text(staff.position)
                    .fontSize(14)
                    .fontColor('#007AFF')
                    .padding({
                      left: 8,
                      right: 8,
                      top: 4,
                      bottom: 4
                    })
                    .backgroundColor('#E6F3FF')
                    .borderRadius(4)
                }

                Text(`📱 ${staff.phone}`)
                  .fontSize(14)
                  .fontColor('#666666')

                Text(`入职时间: ${staff.joinDate}`)
                  .fontSize(14)
                  .fontColor('#666666')

                Text('主要职责:')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)

                ForEach(staff.responsibilities, (responsibility: string) => {
                  Text(`• ${responsibility}`)
                    .fontSize(14)
                    .fontColor('#666666')
                    .alignSelf(ItemAlign.Start)
                })
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .shadow({
                radius: 4,
                color: 0x0F000000,
                offsetX: 0,
                offsetY: 1
              })
              .onClick(() => {
              })
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 16 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }
}