import router from '@ohos.router';

interface Consumable {
  id: string;
  name: string;
  type: string;
  remainingAmount: number;
  unit: string;
  lastReplaced: string;
  status: string;
}

@Entry
@Component
export struct DeviceConsumablesPage { //设备耗材
  @State consumablesList: Array<Consumable> = [
    {
      id: '1',
      name: '灌溉滤芯',
      type: '过滤耗材',
      remainingAmount: 75,
      unit: '%',
      lastReplaced: '2025-10-28',
      status: '正常'
    },
    {
      id: '2',
      name: '营养液A',
      type: '营养液',
      remainingAmount: 45,
      unit: 'L',
      lastReplaced: '2025-11-05',
      status: '需补充'
    },
    {
      id: '3',
      name: '营养液B',
      type: '营养液',
      remainingAmount: 60,
      unit: 'L',
      lastReplaced: '2025-10-22',
      status: '正常'
    },
    {
      id: '4',
      name: '照明系统',
      type: '照明设备',
      remainingAmount: 25.5,
      unit: '度',
      lastReplaced: '2025-10-15',
      status: '正常'
    },
    {
      id: '5',
      name: '温湿度传感器',
      type: '传感器',
      remainingAmount: 85,
      unit: '%',
      lastReplaced: '2025-11-10',
      status: '正常'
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

        Text('设备耗材')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('补充')
          .fontSize(16)
          .fontColor('#333333')
          .onClick(() => {
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 耗材列表
      List({ space: 12 }) {
        ForEach(this.consumablesList, (consumable: Consumable) => {
          ListItem() {
            Column({ space: 12 }) {
              Row() {
                Text(consumable.name)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
                  .layoutWeight(1)

                Text(consumable.status)
                  .fontSize(14)
                  .fontColor(consumable.status === '正常' ? '#34C759' : '#FF9500')
                  .padding({
                    left: 8,
                    right: 8,
                    top: 4,
                    bottom: 4
                  })
                  .backgroundColor(consumable.status === '正常' ? '#E8F5E8' : '#FFF4E6')
                  .borderRadius(4)
              }

              Row({ space: 16 }) {
                Text(consumable.type)
                  .fontSize(14)
                  .fontColor('#666666')

                Text(`上次更换: ${consumable.lastReplaced}`)
                  .fontSize(14)
                  .fontColor('#666666')
              }

              Row() {
                Text(consumable.name === '照明系统' ? '耗电量' : '剩余量')
                  .fontSize(14)
                  .fontColor('#666666')
                  .layoutWeight(1)

                Row() {
                  Text(`${consumable.remainingAmount}${consumable.unit}`)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(consumable.remainingAmount < 50 ? '#FF9500' : '#333333')

                  if (consumable.name === '照明系统') {
                    Text('(本月)')
                      .fontSize(12)
                      .fontColor('#999999')
                      .margin({ left: 4 })
                  }

                  Progress({
                    value: consumable.name === '照明系统' ? Math.min(consumable.remainingAmount, 100) : consumable.remainingAmount,
                    total: 100,
                    type: ProgressType.Linear
                  })
                    .width(100)
                    .height(6)
                    .color(consumable.remainingAmount < 50 ? '#FF9500' : '#34C759')
                    .backgroundColor('#E0E0E0')
                    .margin({ left: 8 })
                }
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
      .height('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16, top: 16 })
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }
}