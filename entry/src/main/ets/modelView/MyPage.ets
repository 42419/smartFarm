import router from '@ohos.router';
import { UserBean } from '../model/UserBean';

interface MenuItem {
  title: string;
  icon: string;
}

@Component
export struct MyPage {
  @StorageLink("user")
  user: UserBean = new UserBean("", "", "", "", "");

  aboutToAppear(): void {

  }

  build() {
    Column() {
      Scroll() {
        Column() {
          // 顶部用户信息卡片（修改后）
          Row() {
            Column({ space: 4 }) {
              Row({ space: 4 }) {
                Text('星河不入眼')
                  .fontSize(24)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                Text('>')
                  .fontSize(24)
                  .fontColor('#333333')
                  .fontWeight(FontWeight.Bold)
              }
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/User'
                }).catch((err: Error) => {
                  console.error('路由跳转失败', err);
                })
              })

              Text('管理账号、会员权益等')
                .fontSize(14)
                .fontColor('#666666')

              Row() {
                Text('1个农场')
                  .fontSize(12)
                  .fontColor('#999999')
                  .padding({ left: 6, top: 6, bottom: 6 })
                Text('')
                  .width(1)
                  .height(12)
                  .backgroundColor('#E0E0E0')
                  .margin({ left: 8, right: 8 })
                Text('3个智能设备')
                  .fontSize(12)
                  .fontColor('#999999')
                  .padding({  right: 6, top: 6, bottom: 6 })
              }
              .border({ width: 1, color: '#E0E0E0', radius: 12 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Image($r('app.media.my_0')) // 替换为你的头像资源
              .width(80)
              .height(80)
              .borderRadius(40)
              .shadow({ radius: 10, color: 0x1F000000, offsetX: 0, offsetY: 2 })
          }
          .width('90%')
          .margin({ top: 20 })
          .padding(24)
          .borderRadius(16)
          .backgroundColor(Color.Transparent)

          // 家庭卡片
          Column() {
            Row() {
              Text('星露谷的农场')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .layoutWeight(1)

              Stack() {
                Image($r('app.media.my_0'))//成员图标
                  .width(40)
                  .height(40)
                  .borderRadius(20)
                  .position({ x: 0, y: 0 })
                Image($r('app.media.my_000')) // 新增成员图标
                  .width(40)
                  .height(40)
                  .borderRadius(20)
                  .position({ x: 20, y: 0 })
                Image($r('app.media.my_00')) // 新增成员图标
                  .width(30)
                  .height(30)
                  .borderRadius(20)
                  .position({ x: 25, y: 5 })
              }
              .width(60)
              .height(40)
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: 16, bottom: 16 })
          }
          .width('90%')
          .borderRadius(12)
          .margin({ bottom: 16 })
          .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
          .linearGradient({
            angle: 180,
            colors: [['#D4E4F7', 0.0], ['#FFFFFF', 0.8], ['#FFFFFF', 1.0]]
          })

          // 功能列表第一部分
          Column() {
            ForEach([
              { title: '设备列表', icon: 'device' },
              { title: '设备耗材', icon: 'voice' },
              { title: '设备运维', icon: 'network' }
            ], (item: MenuItem, index: number) => {
              Column() {
                Row() {
                  Row({ space: 12 }) {
                    if (item.title === '设备列表') {
                      Image($r(`app.media.my_1`))
                        .width(24)
                        .height(24)
                    }
                    if (item.title === '设备耗材') {
                      Image($r(`app.media.my_2`))
                        .width(24)
                        .height(24)
                    }
                    if (item.title === '设备运维') {
                      Image($r(`app.media.my_3`))
                        .width(24)
                        .height(24)
                    }
                    Text(item.title)
                      .fontSize(18)
                      .fontColor('#333333')
                      .fontWeight(FontWeight.Medium)
                  }
                  .layoutWeight(1)
                  .alignItems(VerticalAlign.Center)
                  SymbolGlyph($r('sys.symbol.chevron_right'))
                    .fontSize(20)
                    .fontColor(['#999999'])
                }
                .width('100%')
                .padding({ left: 20, right: 20, top: 16, bottom: 16 })
                .onClick(() => {
                  if (item.title === '设备列表') {
                    router.pushUrl({
                      url: 'pages/DeviceListPage'
                    }).catch((err: Error) => {
                      console.error('路由跳转失败', err);
                    })
                  } else if (item.title === '设备耗材') {
                    router.pushUrl({
                      url: 'pages/DeviceConsumablesPage'
                    }).catch((err: Error) => {
                      console.error('路由跳转失败', err);
                    })
                  } else if (item.title === '设备运维') {
                    router.pushUrl({
                      url: 'pages/DeviceMaintenancePage'
                    }).catch((err: Error) => {
                      console.error('路由跳转失败', err);
                    })
                  }
                })

                if (index !== 2) {
                  Divider()
                    .width('100%')
                    .height(1)
                    .color('#F5F5F5')
                    .margin({ left: 56 })
                }
              }
            })
          }
          .width('90%')
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
          .margin({ bottom: 16 })

          // 功能列表第二部分
          Column() {
            ForEach([
              { title: '数据看板', icon: 'hub' },
              { title: '农事记录', icon: 'platform' },
              { title: '环境监测', icon: 'setting' }
            ], (item: MenuItem, index: number) => {
              Column() {
                Row() {
                  Row({ space: 12 }) {
                    if (item.title === '数据看板') {
                      Image($r(`app.media.my_4`))
                        .width(24)
                        .height(24)
                    }
                    if (item.title === '农事记录') {
                      Image($r(`app.media.my_5`))
                        .width(24)
                        .height(24)
                    }
                    if (item.title === '环境监测') {
                      Image($r(`app.media.my_6`))
                        .width(24)
                        .height(24)
                    }
                    Text(item.title)
                      .fontSize(18)
                      .fontColor('#333333')
                      .fontWeight(FontWeight.Medium)
                  }
                  .layoutWeight(1)
                  .alignItems(VerticalAlign.Center)
                  SymbolGlyph($r('sys.symbol.chevron_right'))
                    .fontSize(20)
                    .fontColor(['#999999'])
                }
                .width('100%')
                .padding({ left: 20, right: 20, top: 16, bottom: 16 })
                .onClick(() => {
                  if (item.title === '数据看板') {
                    router.pushUrl({
                      url: 'pages/DataDashboardPage'
                    }).catch((err: Error) => {
                      console.error('路由跳转失败', err);
                    })
                  } else if (item.title === '农事记录') {
                    router.pushUrl({
                      url: 'pages/FarmingRecordsPage'
                    }).catch((err: Error) => {
                      console.error('路由跳转失败', err);
                    })
                  } else if (item.title === '环境监测') {
                    router.pushUrl({
                      url: 'pages/EnvironmentMonitoringPage'
                    }).catch((err: Error) => {
                      console.error('路由跳转失败', err);
                    })
                  }
                })

                if (index !== 2) {
                  Divider()
                    .width('100%')
                    .height(1)
                    .color('#F5F5F5')
                    .margin({ left: 56 })
                }
              }
            })
          }
          .width('90%')
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
          .margin({ bottom: 16 })

          // 新增功能卡片1
          Column() {
            ForEach([
              { title: '专家咨询', icon: 'scene' },
              { title: '农技知识库', icon: 'auto' },
              { title: '农资商城', icon: 'energy' }
            ], (item: MenuItem, index: number) => {
              Column() {
                Row() {
                  Row({ space: 12 }) {
                    if (item.title === '专家咨询') {
                      Image($r(`app.media.my_7`))
                        .width(24)
                        .height(24)
                    }
                    if (item.title === '农技知识库') {
                      Image($r(`app.media.my_8`))
                        .width(24)
                        .height(24)
                    }
                    if (item.title === '农资商城') {
                      Image($r(`app.media.my_9`))
                        .width(24)
                        .height(24)
                    }
                    Text(item.title)
                      .fontSize(18)
                      .fontColor('#333333')
                      .fontWeight(FontWeight.Medium)
                  }
                  .layoutWeight(1)
                  .alignItems(VerticalAlign.Center)
                  SymbolGlyph($r('sys.symbol.chevron_right'))
                    .fontSize(20)
                    .fontColor(['#999999'])
                }
                .width('100%')
                .padding({ left: 20, right: 20, top: 16, bottom: 16 })
                .onClick(() => {
                  if (item.title === '专家咨询') {
                    router.pushUrl({
                      url: 'pages/ExpertConsultationPage'
                    }).catch((err: Error) => {
                      console.error('路由跳转失败', err);
                    })
                  } else if (item.title === '农技知识库') {
                    router.pushUrl({
                      url: 'pages/AgriculturalKnowledgePage'
                    }).catch((err: Error) => {
                      console.error('路由跳转失败', err);
                    })
                  } else if (item.title === '农资商城') {
                    router.pushUrl({
                      url: 'pages/AgriculturalSuppliesPage'
                    }).catch((err: Error) => {
                      console.error('路由跳转失败', err);
                    })
                  }
                })

                if (index !== 2) {
                  Divider()
                    .width('100%')
                    .height(1)
                    .color('#F5F5F5')
                    .margin({ left: 56 })
                }
              }
            })
          }
          .width('90%')
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
          .margin({ bottom: 16 })

          // 新增功能卡片2
          Column() {
            ForEach([
              { title: '语音控制', icon: 'notification' },
              { title: '农场管理', icon: 'security' },
              { title: '更多设置', icon: 'help' }
            ], (item: MenuItem, index: number) => {
              Column() {
                Row() {
                  Row({ space: 12 }) {
                    if (item.title === '语音控制') {
                      Image($r(`app.media.my_10`))
                        .width(24)
                        .height(24)
                    }
                    if (item.title === '农场管理') {
                      Image($r(`app.media.my_11`))
                        .width(24)
                        .height(24)
                    }
                    if (item.title === '更多设置') {
                      Image($r(`app.media.my_12`))
                        .width(24)
                        .height(24)
                    }
                    Text(item.title)
                      .fontSize(18)
                      .fontColor('#333333')
                      .fontWeight(FontWeight.Medium)
                  }
                  .layoutWeight(1)
                  .alignItems(VerticalAlign.Center)
                  SymbolGlyph($r('sys.symbol.chevron_right'))
                    .fontSize(20)
                    .fontColor(['#999999'])
                }
                .width('100%')
                .padding({ left: 20, right: 20, top: 16, bottom: 16 })
                .onClick(() => {
                  if (item.title === '语音控制') {
                    router.pushUrl({
                      url: 'pages/VoiceControlPage'
                    }).catch((err: Error) => {
                      console.error('路由跳转失败', err);
                    })
                  } else if (item.title === '农场管理') {
                    router.pushUrl({
                      url: 'pages/FarmManagementPage'
                    }).catch((err: Error) => {
                      console.error('路由跳转失败', err);
                    })
                  } else if (item.title === '更多设置') {
                    router.pushUrl({
                      url: 'pages/MoreSettingsPage'
                    }).catch((err: Error) => {
                      console.error('路由跳转失败', err);
                    })
                  }
                })

                if (index !== 2) {
                  Divider()
                    .width('100%')
                    .height(1)
                    .color('#F5F5F5')
                    .margin({ left: 56 })
                }
              }
            })
          }
          .width('90%')
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
          .margin({ bottom: 16 })

          // 退出登录按钮
          Button('退出登录')
            .width('90%')
            .height(48)
            .fontSize(16)
            .fontColor('#333333')//FFFFFF
            .fontWeight(FontWeight.Medium)
            .backgroundColor('#FFFFFF')//#FF4757
            .borderRadius(24)
            .margin({ bottom: 30 })
            .onClick(() => {
              AppStorage.setOrCreate("user", "")
              router.pushUrl({
                url: 'pages/Index'
              }).catch((err: Error) => {
                console.error('路由跳转失败', err);
              })
            })
            .shadow({ radius: 12, color: 0x1FFF4757, offsetX: 0, offsetY: 4 })
        }
        .width('100%')
        .padding({ bottom: 20 })
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      angle: 180,
      colors: [['#9BB5CE', 0.0], ['#F5F5F5', 0.6], ['#F5F5F5', 1.0]]
    })
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}