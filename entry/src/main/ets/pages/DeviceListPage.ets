import router from '@ohos.router';

interface Device {
  id: string;
  name: string;
  type: string;
  status: string;
  location: string;
}

@Entry
@Component
export struct DeviceListPage { //设备列表
  @State deviceList: Array<Device> = [
    {
      id: '1',
      name: '智能灌溉系统',
      type: '灌溉设备',
      status: '运行中',
      location: '温室A'
    },
    {
      id: '2',
      name: '环境监测器',
      type: '监测设备',
      status: '运行中',
      location: '温室B'
    },
    {
      id: '3',
      name: '智能补光灯',
      type: '照明设备',
      status: '已关闭',
      location: '温室C'
    },
    {
      id: '4',
      name: '温湿度控制器',
      type: '控制设备',
      status: '运行中',
      location: '温室A'
    },
    {
      id: '5',
      name: '通风系统',
      type: '通风设备',
      status: '维护中',
      location: '温室B'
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

        Text('设备列表')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('添加')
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

      // 设备列表
      List({ space: 12 }) {
        ForEach(this.deviceList, (device: Device) => {
          ListItem() {
            Row() {
              Column({ space: 8 }) {
                Text(device.name)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')

                Row({ space: 16 }) {
                  Text(device.type)
                    .fontSize(14)
                    .fontColor('#666666')

                  Text(device.location)
                    .fontSize(14)
                    .fontColor('#666666')
                }
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              Column({ space: 4 }) {
                Text(device.status)
                  .fontSize(14)
                  .fontColor(device.status === '运行中' ? '#34C759' :
                    device.status === '已关闭' ? '#FF3B30' : '#FF9500')

                Text('查看详情')
                  .fontSize(12)
                  .fontColor('#007AFF')
              }
              .alignItems(HorizontalAlign.End)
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
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }
}