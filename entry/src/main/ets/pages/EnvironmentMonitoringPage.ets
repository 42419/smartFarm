import router from '@ohos.router';

interface HistoryData {
  time: string;
  value: number;
}

interface AlertRecord {
  time: string;
  type: string;
  location: string;
  status: string;
}

@Entry
@Component
export struct EnvironmentMonitoringPage {//环境监测
  @State selectedTab: number = 0;
  @State temperatureHistory: Array<HistoryData> = [
    { time: '08:00', value: 22.5 },
    { time: '10:00', value: 24.8 },
    { time: '12:00', value: 26.2 },
    { time: '14:00', value: 27.5 },
    { time: '16:00', value: 25.8 },
    { time: '18:00', value: 23.5 }
  ];

  @State humidityHistory: Array<HistoryData> = [
    { time: '08:00', value: 68 },
    { time: '10:00', value: 65 },
    { time: '12:00', value: 62 },
    { time: '14:00', value: 60 },
    { time: '16:00', value: 63 },
    { time: '18:00', value: 67 }
  ];

  @State lightHistory: Array<HistoryData> = [
    { time: '08:00', value: 450 },
    { time: '10:00', value: 750 },
    { time: '12:00', value: 950 },
    { time: '14:00', value: 850 },
    { time: '16:00', value: 650 },
    { time: '18:00', value: 350 }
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

        Text('环境监测')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('报告')
          .fontSize(16)
          .fontColor('#007AFF')
          .onClick(() => {
            // 生成报告功能
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 选项卡
      Row({ space: 0 }) {
        Text('实时数据')
          .fontSize(16)
          .fontColor(this.selectedTab === 0 ? '#007AFF' : '#666666')
          .padding({ left: 20, right: 20, top: 12, bottom: 12 })
          .onClick(() => {
            this.selectedTab = 0;
          })

        Text('历史趋势')
          .fontSize(16)
          .fontColor(this.selectedTab === 1 ? '#007AFF' : '#666666')
          .padding({ left: 20, right: 20, top: 12, bottom: 12 })
          .onClick(() => {
            this.selectedTab = 1;
          })

        Text('告警记录')
          .fontSize(16)
          .fontColor(this.selectedTab === 2 ? '#007AFF' : '#666666')
          .padding({ left: 20, right: 20, top: 12, bottom: 12 })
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
        // 实时数据
        Scroll(){
          Column({ space: 16 }) {
            // 当前环境参数
            Column({ space: 12 }) {
              Text('当前环境参数')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              Column({ space: 12 }) {
                Row() {
                  Row({ space: 8 }) {
                    Image($r('app.media.guangzhao'))
                      .width(24)
                      .height(24)

                    Column({ space: 4 }) {
                      Text('温度')
                        .fontSize(14)
                        .fontColor('#666666')

                      Text('26.5°C')
                        .fontSize(20)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#333333')
                    }
                  }
                  .layoutWeight(1)

                  Row({ space: 8 }) {
                    Image($r('app.media.humid_icon'))
                      .width(24)
                      .height(24)

                    Column({ space: 4 }) {
                      Text('湿度')
                        .fontSize(14)
                        .fontColor('#666666')

                      Text('65%')
                        .fontSize(20)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#333333')
                    }
                  }
                  .layoutWeight(1)
                }

                Row() {
                  Row({ space: 8 }) {
                    Image($r('app.media.light'))
                      .width(24)
                      .height(24)

                    Column({ space: 4 }) {
                      Text('光照强度')
                        .fontSize(14)
                        .fontColor('#666666')

                      Text('850lux')
                        .fontSize(20)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#333333')
                    }
                  }
                  .layoutWeight(1)

                  Row({ space: 8 }) {
                    Image($r('app.media.cycle_icon'))
                      .width(24)
                      .height(24)

                    Column({ space: 4 }) {
                      Text('土壤湿度')
                        .fontSize(14)
                        .fontColor('#666666')

                      Text('45%')
                        .fontSize(20)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#333333')
                    }
                  }
                  .layoutWeight(1)
                }

                Row() {
                  Row({ space: 8 }) {
                    Image($r('app.media.leaf'))
                      .width(24)
                      .height(24)

                    Column({ space: 4 }) {
                      Text('CO₂浓度')
                        .fontSize(14)
                        .fontColor('#666666')

                      Text('420ppm')
                        .fontSize(20)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#333333')
                    }
                  }
                  .layoutWeight(1)

                  Row({ space: 8 }) {
                    Image($r('app.media.area_icon'))
                      .width(24)
                      .height(24)

                    Column({ space: 4 }) {
                      Text('pH值')
                        .fontSize(14)
                        .fontColor('#666666')

                      Text('6.8')
                        .fontSize(20)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#333333')
                    }
                  }
                  .layoutWeight(1)
                }
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })

            // 区域监测
            Column({ space: 12 }) {
              Text('区域监测')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              Column({ space: 12 }) {
                Row() {
                  Text('温室A')
                    .fontSize(16)
                    .fontColor('#333333')
                    .layoutWeight(1)

                  Row({ space: 4 }) {
                    Circle({ width: 8, height: 8 })
                      .fill('#34C759')

                    Text('正常')
                      .fontSize(14)
                      .fontColor('#34C759')
                  }
                }
                .width('100%')
                .padding(16)
                .backgroundColor('#F8F8F8')
                .borderRadius(8)

                Row() {
                  Text('温室B')
                    .fontSize(16)
                    .fontColor('#333333')
                    .layoutWeight(1)

                  Row({ space: 4 }) {
                    Circle({ width: 8, height: 8 })
                      .fill('#FF9500')

                    Text('警告')
                      .fontSize(14)
                      .fontColor('#FF9500')
                  }
                }
                .width('100%')
                .padding(16)
                .backgroundColor('#F8F8F8')
                .borderRadius(8)

                Row() {
                  Text('温室C')
                    .fontSize(16)
                    .fontColor('#333333')
                    .layoutWeight(1)

                  Row({ space: 4 }) {
                    Circle({ width: 8, height: 8 })
                      .fill('#34C759')

                    Text('正常')
                      .fontSize(14)
                      .fontColor('#34C759')
                  }
                }
                .width('100%')
                .padding(16)
                .backgroundColor('#F8F8F8')
                .borderRadius(8)
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
          }
          .width('100%')
          .padding(16)
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      } else if (this.selectedTab === 1) {
        // 历史趋势
        Scroll() { // 👈 包裹整个内容的 Scroll 容器
          Column({ space: 16 }) {
            Text('历史趋势图')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)

            // 这里应该集成图表组件，目前用简单文本代替
            Column({ space: 8 }) {
              Text('温度趋势')
                .fontSize(16)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              ForEach(this.temperatureHistory, (item: HistoryData) => {
                Row() {
                  Text(item.time)
                    .fontSize(14)
                    .fontColor('#666666')
                    .width(60)

                  Text(`${item.value}°C`)
                    .fontSize(14)
                    .fontColor('#333333')
                    .layoutWeight(1)
                }
                .width('100%')
              })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
          }
          .width('100%')
          .padding(16)
        }
        .scrollBar(BarState.Off) // ✅ 正确：这是 Scroll 的方法！
        .width('100%')
        .layoutWeight(1)
      } else {
        // 告警记录
        Scroll(){
          Column({ space: 12 }) {
            ForEach([
              { time: '2024-11-06 14:30', type: '温度过高', location: '温室B', status: '未处理' },
              { time: '2024-11-06 12:15', type: '湿度过低', location: '温室A', status: '已处理' },
              { time: '2024-11-06 09:45', type: '光照不足', location: '温室C', status: '已处理' },
              { time: '2024-11-05 16:20', type: 'CO₂浓度异常', location: '温室B', status: '已处理' }
            ], (alert: AlertRecord) => {
              Row() {
                Column({ space: 4 }) {
                  Text(alert.type)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')

                  Row({ space: 16 }) {
                    Text(alert.location)
                      .fontSize(14)
                      .fontColor('#666666')

                    Text(alert.time)
                      .fontSize(14)
                      .fontColor('#666666')
                  }
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Text(alert.status)
                  .fontSize(14)
                  .fontColor(alert.status === '已处理' ? '#34C759' : '#FF9500')
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor(alert.status === '已处理' ? '#E8F5E8' : '#FFF4E6')
                  .borderRadius(4)
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
            })
          }
          .width('100%')
          .padding(16)
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }
}