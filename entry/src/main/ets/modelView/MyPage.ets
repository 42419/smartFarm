import router from '@ohos.router'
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
      // 顶部用户信息卡片
      Column() {
        Row() {
          Image($r('app.media.touxiang'))
            .width(80)
            .height(80)
            .borderRadius(40)
            .margin({ right: 20 })
            .shadow({ radius: 10, color: 0x1F000000, offsetX: 0, offsetY: 2 })
          
          Column({ space: 8 }) {
            Text(this.user.nickname)
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
            
            Text(this.user.phone)
              .fontSize(16)
              .fontColor('#666666')
            
            Text(this.user.email)
              .fontSize(14)
              .fontColor('#999999')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .padding(24)
      }
      .width('90%')
      .margin({ top: 20, bottom: 20 })
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .shadow({ radius: 8, color: 0x1F000000, offsetX: 0, offsetY: 2 })

      // 功能列表
      Column() {
        ForEach([
          { title: '账号设置', icon: 'person' },
          { title: '门禁设置', icon: 'lock' },
          { title: '消息通知', icon: 'bell' }
        ], (item: MenuItem) => {
          Row() {
            Row({ space: 12 }) {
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
            // 处理点击事件
          })
          .borderRadius(12)
          .backgroundColor('#FFFFFF')
          .margin({ bottom: 8 })
          .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
        })
      }
      .width('90%')
      .layoutWeight(1)

      // 退出登录按钮
      Button('退出登录')
        .width('90%')
        .height(48)
        .fontSize(16)
        .fontColor('#FFFFFF')
        .fontWeight(FontWeight.Medium)
        .backgroundColor('#FF4757')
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
        .shadow({ radius: 8, color: 0x3FFF4757, offsetX: 0, offsetY: 2 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Start)
  }
}