import router from '@ohos.router';

interface DeviceMaintenance {
  id: string;
  deviceName: string;
  maintenanceType: string;
  scheduledDate: string;
  status: string;
  technician: string;
  description: string;
}

@Entry
@Component
export struct DeviceMaintenancePage { //设备运维
  @State maintenanceList: Array<DeviceMaintenance> = [
    {
      id: '1',
      deviceName: '智能灌溉系统',
      maintenanceType: '定期保养',
      scheduledDate: '2024-11-10',
      status: '待处理',
      technician: '张工',
      description: '检查水泵运行状态，清理过滤器'
    },
    {
      id: '2',
      deviceName: '环境监测器',
      maintenanceType: '校准维护',
      scheduledDate: '2024-11-08',
      status: '进行中',
      technician: '李工',
      description: '温湿度传感器校准，数据准确性检查'
    },
    {
      id: '3',
      deviceName: '智能补光灯',
      maintenanceType: '故障维修',
      scheduledDate: '2024-11-05',
      status: '已完成',
      technician: '王工',
      description: '更换损坏的LED灯珠，检查电路连接'
    },
    {
      id: '4',
      deviceName: '通风系统',
      maintenanceType: '定期保养',
      scheduledDate: '2024-11-12',
      status: '待处理',
      technician: '赵工',
      description: '清洁风扇叶片，检查电机运行状态'
    },
    {
      id: '5',
      deviceName: '温湿度控制器',
      maintenanceType: '软件更新',
      scheduledDate: '2024-11-15',
      status: '待处理',
      technician: '系统',
      description: '固件版本升级，优化控制算法'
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

        Text('设备运维')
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

      // 维护任务列表
      List({ space: 12 }) {
        ForEach(this.maintenanceList, (maintenance: DeviceMaintenance) => {
          ListItem() {
            Column({ space: 12 }) {
              Row() {
                Text(maintenance.deviceName)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
                  .layoutWeight(1)

                Text(maintenance.status)
                  .fontSize(14)
                  .fontColor(maintenance.status === '已完成' ? '#34C759' :
                    maintenance.status === '进行中' ? '#007AFF' : '#FF9500')
                  .padding({
                    left: 8,
                    right: 8,
                    top: 4,
                    bottom: 4
                  })
                  .backgroundColor(maintenance.status === '已完成' ? '#E8F5E8' :
                    maintenance.status === '进行中' ? '#E6F3FF' : '#FFF4E6')
                  .borderRadius(4)
              }

              Text(maintenance.maintenanceType)
                .fontSize(14)
                .fontColor('#666666')

              Text(maintenance.description)
                .fontSize(14)
                .fontColor('#666666')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Row({ space: 16 }) {
                Text(`计划日期: ${maintenance.scheduledDate}`)
                  .fontSize(14)
                  .fontColor('#666666')

                Text(`负责人: ${maintenance.technician}`)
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
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }
}