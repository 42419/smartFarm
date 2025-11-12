import router from '@ohos.router';

@Entry
@Component
export struct MoreSettingsPage {//更多设置
  @State notificationsEnabled: boolean = true;
  @State autoControlEnabled: boolean = true;
  @State dataSyncEnabled: boolean = true;
  @State darkMode: boolean = false;
  @State language: string = '中文';
  @State temperatureUnit: string = '摄氏度';
  @State timeFormat: string = '24小时';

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

        Text('更多设置')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('关于')
          .fontSize(16)
          .fontColor('#333333')//007AFF
          .onClick(() => {
            // 关于页面
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column({ space: 16 }) {
          // 系统设置
          Column({ space: 12 }) {
            Text('系统设置')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            Column({ space: 0 }) {
              // 通知设置
              Row() {
                Column({ space: 4 }) {
                  Text('推送通知')
                    .fontSize(16)
                    .fontColor('#333333')

                  Text('接收系统告警和重要消息')
                    .fontSize(14)
                    .fontColor('#666666')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Toggle({ type: ToggleType.Switch, isOn: this.notificationsEnabled })
                  .selectedColor($r('app.color.secondary'))
                  .onChange((isOn: boolean) => {
                    this.notificationsEnabled = isOn;
                  })
              }
              .width('100%')
              .padding(16)

              Divider()
                .width('100%')
                .height(1)
                .color('#F5F5F5')
                .margin({ left: 16 })

              // 自动控制
              Row() {
                Column({ space: 4 }) {
                  Text('自动控制')
                    .fontSize(16)
                    .fontColor('#333333')

                  Text('启用智能设备自动调节')
                    .fontSize(14)
                    .fontColor('#666666')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Toggle({ type: ToggleType.Switch, isOn: this.autoControlEnabled })
                  .selectedColor($r('app.color.secondary'))
                  .onChange((isOn: boolean) => {
                    this.autoControlEnabled = isOn;
                  })
              }
              .width('100%')
              .padding(16)

              Divider()
                .width('100%')
                .height(1)
                .color('#F5F5F5')
                .margin({ left: 16 })

              // 数据同步
              Row() {
                Column({ space: 4 }) {
                  Text('数据同步')
                    .fontSize(16)
                    .fontColor('#333333')

                  Text('实时同步农场数据')
                    .fontSize(14)
                    .fontColor('#666666')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Toggle({ type: ToggleType.Switch, isOn: this.dataSyncEnabled })
                  .selectedColor($r('app.color.secondary'))
                  .onChange((isOn: boolean) => {
                    this.dataSyncEnabled = isOn;
                  })
              }
              .width('100%')
              .padding(16)
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })

          // 显示设置
          Column({ space: 12 }) {
            Text('显示设置')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            Column({ space: 0 }) {
              // 深色模式
              Row() {
                Text('深色模式')
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                Row() {
                  Text(this.darkMode ? '开启' : '关闭')
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ right: 8 })

                  Toggle({ type: ToggleType.Switch, isOn: this.darkMode })
                    .selectedColor($r('app.color.secondary'))
                    .onChange((isOn: boolean) => {
                      this.darkMode = isOn;
                    })
                }
              }
              .width('100%')
              .padding(16)

              Divider()
                .width('100%')
                .height(1)
                .color('#F5F5F5')
                .margin({ left: 16 })

              // 语言设置
              Row() {
                Text('语言设置')
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                Row() {
                  Text(this.language)
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ right: 8 })

                  SymbolGlyph($r('sys.symbol.chevron_right'))
                    .fontSize(16)
                    // .fontColor('#999999')
                }
              }
              .width('100%')
              .padding(16)
              .onClick(() => {
                // 语言选择
              })

              Divider()
                .width('100%')
                .height(1)
                .color('#F5F5F5')
                .margin({ left: 16 })

              // 温度单位
              Row() {
                Text('温度单位')
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                Row() {
                  Text(this.temperatureUnit)
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ right: 8 })

                  SymbolGlyph($r('sys.symbol.chevron_right'))
                    .fontSize(16)
                    // .fontColor('#999999')
                }
              }
              .width('100%')
              .padding(16)
              .onClick(() => {
                // 温度单位选择
              })

              Divider()
                .width('100%')
                .height(1)
                .color('#F5F5F5')
                .margin({ left: 16 })

              // 时间格式
              Row() {
                Text('时间格式')
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                Row() {
                  Text(this.timeFormat)
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ right: 8 })

                  SymbolGlyph($r('sys.symbol.chevron_right'))
                    .fontSize(16)
                    // .fontColor('#999999')
                }
              }
              .width('100%')
              .padding(16)
              .onClick(() => {
                // 时间格式选择
              })
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })

          // 数据管理
          Column({ space: 12 }) {
            Text('数据管理')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            Column({ space: 0 }) {
              // 数据备份
              Row() {
                Text('数据备份')
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                SymbolGlyph($r('sys.symbol.chevron_right'))
                  .fontSize(16)
                  // .fontColor('#999999')
              }
              .width('100%')
              .padding(16)
              .onClick(() => {
                // 数据备份功能
              })

              Divider()
                .width('100%')
                .height(1)
                .color('#F5F5F5')
                .margin({ left: 16 })

              // 数据恢复
              Row() {
                Text('数据恢复')
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                SymbolGlyph($r('sys.symbol.chevron_right'))
                  .fontSize(16)
                  // .fontColor('#999999')
              }
              .width('100%')
              .padding(16)
              .onClick(() => {
                // 数据恢复功能
              })

              Divider()
                .width('100%')
                .height(1)
                .color('#F5F5F5')
                .margin({ left: 16 })

              // 清除缓存
              Row() {
                Text('清除缓存')
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                SymbolGlyph($r('sys.symbol.chevron_right'))
                  .fontSize(16)
                  // .fontColor('#999999')
              }
              .width('100%')
              .padding(16)
              .onClick(() => {
                // 清除缓存功能
              })
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })

          // 安全设置
          Column({ space: 12 }) {
            Text('安全设置')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            Column({ space: 0 }) {
              // 修改密码
              Row() {
                Text('修改密码')
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                SymbolGlyph($r('sys.symbol.chevron_right'))
                  .fontSize(16)
                  // .fontColor('#999999')
              }
              .width('100%')
              .padding(16)
              .onClick(() => {
                // 修改密码功能
              })

              Divider()
                .width('100%')
                .height(1)
                .color('#F5F5F5')
                .margin({ left: 16 })

              // 隐私设置
              Row() {
                Text('隐私设置')
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

                SymbolGlyph($r('sys.symbol.chevron_right'))
                  .fontSize(16)
                  // .fontColor('#999999')
              }
              .width('100%')
              .padding(16)
              .onClick(() => {
                // 隐私设置功能
              })
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
          .margin({ bottom: 16 })
        }
        .padding({ left: 16, right: 16, top: 16 })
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