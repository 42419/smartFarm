import router from '@ohos.router';

@Entry
@Component
export struct DataDashboardPage {//数据看板
  @State temperature: number = 25.5;
  @State humidity: number = 65;
  @State lightIntensity: number = 850;
  @State soilMoisture: number = 45;
  @State co2Level: number = 420;
  @State phLevel: number = 6.8;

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

        Text('数据看板')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('刷新')
          .fontSize(16)
          .fontColor('#007AFF')
          .onClick(() => {
            // 刷新数据
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column({ space: 16 }) {
          // 实时数据卡片
          Column() {
            Text('实时环境数据')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 })

            Grid() {
              GridItem() {
                Column({ space: 8 }) {
                  Image($r('app.media.guangzhao'))
                    .width(32)
                    .height(32)

                  Text('温度')
                    .fontSize(14)
                    .fontColor('#666666')

                  Text(`${this.temperature}°C`)
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#333333')
                }
                .width('100%')
                .height(100)
                .padding(12)
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
                .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
              }

              GridItem() {
                Column({ space: 8 }) {
                  Image($r('app.media.humid_icon'))
                    .width(32)
                    .height(32)

                  Text('湿度')
                    .fontSize(14)
                    .fontColor('#666666')

                  Text(`${this.humidity}%`)
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#333333')
                }
                .width('100%')
                .height(100)
                .padding(12)
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
                .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
              }

              GridItem() {
                Column({ space: 8 }) {
                  Image($r('app.media.light'))
                    .width(32)
                    .height(32)

                  Text('光照强度')
                    .fontSize(14)
                    .fontColor('#666666')

                  Text(`${this.lightIntensity}lux`)
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#333333')
                }
                .width('100%')
                .height(100)
                .padding(12)
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
                .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
              }

              GridItem() {
                Column({ space: 8 }) {
                  Image($r('app.media.cycle_icon'))
                    .width(32)
                    .height(32)

                  Text('土壤湿度')
                    .fontSize(14)
                    .fontColor('#666666')

                  Text(`${this.soilMoisture}%`)
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#333333')
                }
                .width('100%')
                .height(100)
                .padding(12)
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
                .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
              }

              GridItem() {
                Column({ space: 8 }) {
                  Image($r('app.media.leaf'))
                    .width(32)
                    .height(32)

                  Text('CO₂浓度')
                    .fontSize(14)
                    .fontColor('#666666')

                  Text(`${this.co2Level}ppm`)
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#333333')
                }
                .width('100%')
                .height(100)
                .padding(12)
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
                .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
              }

              GridItem() {
                Column({ space: 8 }) {
                  Image($r('app.media.area_icon'))
                    .width(32)
                    .height(32)

                  Text('pH值')
                    .fontSize(14)
                    .fontColor('#666666')

                  Text(`${this.phLevel}`)
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#333333')
                }
                .width('100%')
                .height(100)
                .padding(12)
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
                .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
              }
            }
            .columnsTemplate('1fr 1fr 1fr')
            .rowsGap(12)
            .columnsGap(12)
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#F5F5F5')
          .borderRadius(12)

          // 设备状态
          Column() {
            Text('设备状态')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 })

            Column({ space: 12 }) {
              Row() {
                Text('智能灌溉系统')
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                Row({ space: 4 }) {
                  Circle({ width: 8, height: 8 })
                    .fill('#34C759')

                  Text('运行中')
                    .fontSize(14)
                    .fontColor('#34C759')
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)

              Row() {
                Text('环境监测器')
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                Row({ space: 4 }) {
                  Circle({ width: 8, height: 8 })
                    .fill('#34C759')

                  Text('运行中')
                    .fontSize(14)
                    .fontColor('#34C759')
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)

              Row() {
                Text('智能补光灯')
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                Row({ space: 4 }) {
                  Circle({ width: 8, height: 8 })
                    .fill('#FF3B30')

                  Text('已关闭')
                    .fontSize(14)
                    .fontColor('#FF3B30')
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#F5F5F5')
          .borderRadius(12)

          // 告警信息
          Column() {
            Text('告警信息')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 })

            Row() {
              Row({ space: 8 }) {
                Image($r('app.media.baojing_on'))
                  .width(20)
                  .height(20)

                Column({ space: 4 }) {
                  Text('土壤湿度过低')
                    .fontSize(16)
                    .fontColor('#333333')

                  Text('温室A区域土壤湿度低于40%，建议增加灌溉')
                    .fontSize(14)
                    .fontColor('#666666')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
              }

              Text('10分钟前')
                .fontSize(12)
                .fontColor('#999999')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#F5F5F5')
          .borderRadius(12)
        }
        .padding({ left: 16, right: 16, top: 16, bottom: 16 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }
}