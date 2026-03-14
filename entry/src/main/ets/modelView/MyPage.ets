import router from '@ohos.router';
import { UserBean } from '../model/UserBean';
import { CloudDBService } from '../service/CloudDBService2'
import { user } from '../model/user'

// 菜单项接口定义
interface MenuItem {
  title: string;
  icon: string;
}

// 个人中心页面组件
@Component
export struct MyPage {
  @StorageLink("user")
  user: UserBean = new UserBean("", "", "", "", "", "", "");

  // 页面加载时初始化数据库并获取最新用户信息
  async aboutToAppear() {
    // 初始化数据库连接
    const initSuccess = await CloudDBService.init(getContext(this));
    if (initSuccess) {
      console.log('[MyPage] 数据库初始化成功');
      // 从数据库查询最新的用户信息，确保显示最新数据
      this.queryUserInfoFromDB();
    } else {
      console.error('[MyPage] 数据库初始化失败');
    }
  }

  // 从数据库查询并更新用户信息
  async queryUserInfoFromDB() {
    try {
      // 从全局存储中获取当前登录的用户信息
      const storedUser: UserBean = AppStorage.get("user") as UserBean;
      if (storedUser && storedUser.username) {
        // 根据用户名查询数据库中的最新用户信息
        const userData = await CloudDBService.queryUser(storedUser.username);
        if (userData) {
          // 更新本地用户对象的关键信息
          storedUser.nickname = userData.getNickname() || "";
          storedUser.farm = userData.getFarm() || "";
          
          // 更新全局存储中的用户信息，确保其他页面能获取到最新数据
          AppStorage.setOrCreate("user", storedUser);
          console.log('[MyPage] 用户信息已从数据库更新');
        }
      }
    } catch (err) {
      console.error('[MyPage] 查询用户信息失败:', JSON.stringify(err));
    }
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          // 顶部用户信息卡片
          Row() {
            Column({ space: 4 }) {
              Row({ space: 4 }) {
                Text(this.user.nickname || '星河不入眼')
                  .fontSize(24)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                Text(' >')
                  .fontSize(20)
                  .fontColor($r('app.color.text_primary'))
                  .fontWeight(FontWeight.Normal)
              }
              .margin({ bottom: 5 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/User'
                }).catch((err: Error) => {
                  console.error('路由跳转失败', err);
                })
              })

              Text('管理账号、用户权益等')
                .fontSize(14)
                .fontColor($r('app.color.text_secondary'))
                .margin({ bottom: 5 })

              Row() {
                Text('1个农场')
                  .fontSize(12)
                  .fontColor($r('app.color.text_hint'))
                  .padding({ left: 6, top: 6, bottom: 6 })
                Text('')
                  .width(1)
                  .height(12)
                  .backgroundColor($r('app.color.divider_secondary_light'))
                  .margin({ left: 8, right: 8 })
                Text('3个智能设备')
                  .fontSize(12)
                  .fontColor($r('app.color.text_hint'))
                  .padding({ right: 6, top: 6, bottom: 6 })
              }
              .border({ width: 1, color: $r('app.color.divider_secondary_light'), radius: 12 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Image($r('app.media.my_0')) // 头像
              .width(80)
              .height(80)
              .borderRadius(40)
              .shadow({
                radius: 10,
                color: 0x1F000000,
                offsetX: 0,
                offsetY: 2
              })
          }
          .width('90%')
          .margin({ top: 25 })
          .padding(24)
          .borderRadius(16)
          .backgroundColor(Color.Transparent)

          // 农场卡片
          Column() {
            Row() {
              Row(){
                Text(this.user.nickname || '星河不入眼')
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Text('的')
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Text(this.user.farm || '星露谷')
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Text('农场')
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
              }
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
            .padding({
              left: 20,
              right: 20,
              top: 16,
              bottom: 16
            })
          }
          .width('90%')
          .borderRadius(12)
          .margin({ bottom: 16 })
          .shadow({
            radius: 4,
            color: $r('app.color.shadow_light'),
            offsetX: 0,
            offsetY: 1
          })
          .linearGradient({
            angle: 180,
            colors: [[$r('app.color.gradient_start_light'), 0.0], [$r('app.color.card_background_light'), 0.8], [$r('app.color.card_background_light'), 1.0]]
          })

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
                      .fontColor($r('app.color.text_primary'))
                      .fontWeight(FontWeight.Medium)
                  }
                  .layoutWeight(1)
                  .alignItems(VerticalAlign.Center)

                  SymbolGlyph($r('sys.symbol.chevron_right'))
                    .fontSize(20)
                    .fontColor([$r('app.color.text_hint')])
                }
                .width('100%')
                .padding({
                  left: 20,
                  right: 20,
                  top: 16,
                  bottom: 16
                })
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
                    .color($r('app.color.divider_light'))
                    .margin({ left: 56 })
                }
              }
            })
          }
          .width('90%')
          .backgroundColor($r('app.color.card_background_light'))
          .borderRadius(12)
          .shadow({
            radius: 4,
            color: $r('app.color.shadow_light'),
            offsetX: 0,
            offsetY: 1
          })
          .margin({ bottom: 16 })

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
                      .fontColor($r('app.color.text_primary'))
                      .fontWeight(FontWeight.Medium)
                  }
                  .layoutWeight(1)
                  .alignItems(VerticalAlign.Center)

                  SymbolGlyph($r('sys.symbol.chevron_right'))
                    .fontSize(20)
                    .fontColor([$r('app.color.text_hint')])
                }
                .width('100%')
                .padding({
                  left: 20,
                  right: 20,
                  top: 16,
                  bottom: 16
                })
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
                    .color($r('app.color.divider_light'))
                    .margin({ left: 56 })
                }
              }
            })
          }
          .width('90%')
          .backgroundColor($r('app.color.card_background_light'))
          .borderRadius(12)
          .shadow({
            radius: 4,
            color: $r('app.color.shadow_light'),
            offsetX: 0,
            offsetY: 1
          })
          .margin({ bottom: 16 })

          Column() {
            ForEach([
              { title: '农事记录', icon: 'platform' },
              { title: '农场管理', icon: 'security' },
              { title: '更多设置', icon: 'help' }
            ], (item: MenuItem, index: number) => {
              Column() {
                Row() {
                  Row({ space: 12 }) {
                    if (item.title === '农事记录') {
                      Image($r(`app.media.my_5`))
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
                      .fontColor($r('app.color.text_primary'))
                      .fontWeight(FontWeight.Medium)
                  }
                  .layoutWeight(1)
                  .alignItems(VerticalAlign.Center)

                  SymbolGlyph($r('sys.symbol.chevron_right'))
                    .fontSize(20)
                    .fontColor([$r('app.color.text_hint')])
                }
                .width('100%')
                .padding({
                  left: 20,
                  right: 20,
                  top: 16,
                  bottom: 16
                })
                .onClick(() => {
                  if (item.title === '农事记录') {
                    router.pushUrl({
                      url: 'pages/FarmingRecordsPage'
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
                    .color($r('app.color.divider_light'))
                    .margin({ left: 56 })
                }
              }
            })
          }
          .width('90%')
          .backgroundColor($r('app.color.card_background_light'))
          .borderRadius(12)
          .shadow({
            radius: 4,
            color: $r('app.color.shadow_light'),
            offsetX: 0,
            offsetY: 1
          })
          .margin({ bottom: 16 })

          // 退出登录按钮
          Button('退出登录')
            .width('90%')
            .height(48)
            .fontSize(18)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Normal)
            .backgroundColor($r('app.color.card_background_light'))
            .borderRadius(0)
            .margin({ bottom: 30 })
            .clickEffect({ level: ClickEffectLevel.HEAVY })
            .onClick(() => {
              AppStorage.setOrCreate("user", "")
              router.pushUrl({
                url: 'pages/Index'
              }).catch((err: Error) => {
                console.error('路由跳转失败', err);
              })
            })
            .shadow({
              radius: 12,
              color: $r('app.color.shadow_light'),
              offsetX: 0,
              offsetY: 4
            })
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
              colors: [[$r('app.color.gradient_start_light'), 0.0], [$r('app.color.gradient_end_light'), 0.6], [$r('app.color.gradient_end_light'), 1.0]]
            })
            .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])  }
}