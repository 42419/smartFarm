import { SmartFarm } from "../model/SmartFarm";
import { CommonConstants } from "../common/CommonConstants";
import { http } from "@kit.NetworkKit";
import { promptAction } from "@kit.ArkUI";

/* ---------------- 控制面板组件 ---------------- */

// 控制按钮项接口
interface ControlButtonItem {
  id: string
  title: string
  icon: Resource
  action: () => void
  isActive?: boolean
  status?: string
}

// 现代化控制按钮组件
@Component
struct ModernControlButton {
  @Prop item: ControlButtonItem
  @State isPressed: boolean = false
  
  // 根据按钮ID获取激活状态的颜色
  private getActiveColor(): string {
    switch (this.item.id) {
      case 'light':
        return '#FFC107' // 黄色
      case 'water':
        return '#2196F3' // 蓝色
      case 'fan':
        return '#4CAF50' // 绿色
      default:
        return '#4CAF50' // 默认绿色
    }
  }

  build() {
    Row({ space: 12 }) {
      Image(this.item.icon)
        .width(20)
        .height(20)
        .objectFit(ImageFit.Contain)
        .opacity(this.item.isActive ? 1 : 0.7)

      Column({ space: 3 }) {
        Text(this.item.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.item.isActive ? '#FFFFFF' : '#E0E0E0')

        if (this.item.status) {
          Text(this.item.status)
            .fontSize(13)
            .fontColor(this.item.isActive ? '#E8F5E9' : '#BDBDBD')
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .height(65)
    .padding({ left: 16, right: 16 })
    .backgroundColor(this.isPressed ? 'rgba(255, 255, 255, 0.15)' : 
                   (this.item.isActive ? this.getActiveColor() + '1A' : 'rgba(255, 255, 255, 0.08)'))
    .borderRadius(12)
    .border({
      width: 1,
      color: this.item.isActive ? this.getActiveColor() + '99' : 'rgba(255, 255, 255, 0.2)'
    })
    .onClick(() => {
      this.item.action()
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.isPressed = true
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.isPressed = false
      }
    })
    .animation({
      duration: 300,
      curve: Curve.EaseInOut
    })
    .stateStyles({
      normal: {
        .backgroundColor('rgba(255, 255, 255, 0.08)')
        .transform({ scale: 1 })
      },
      pressed: {
        .backgroundColor('rgba(255, 255, 255, 0.15)')
        .transform({ scale: 0.98 })
      }
    })
  }
}

// 控制面板头部组件
@Component
struct ControlPanelHeader {
  @Prop title: string

  build() {
    Row() {
      Text(this.title)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .layoutWeight(1)
    }
    .width('100%')
    .padding({
      left: 20,
      right: 20,
      top: 20,
      bottom: 16
    })
  }
}

// 主控制面板组件
@Component
export struct ControlPanel {
  @Prop isVisible: boolean
  @Prop fanState: boolean = false
  onClose: () => void = () => {
  }
  @State controlItems: ControlButtonItem[] = []
  @Consume smartHome: SmartFarm;
  @StorageLink("token") token: string = ""

  aboutToAppear() {
    // 初始化控制项
    this.controlItems = [
      {
        id: 'light',
        title: '灯光状态',
        icon: $r('app.media.deng_on'),
        isActive: false,
        status: '关闭',
        action: () => {
          this.toggleControlItem('light')
        }
      },
      {
        id: 'fan',
        title: '风扇状态',
        icon: $r('app.media.fengshan'),
        isActive: false,
        status: '关闭',
        action: () => {
          this.toggleControlItem('fan')
        }
      },
      {
        id: 'water',
        title: '水泵状态',
        icon: $r('app.media.humid_icon'),
        isActive: false,
        status: '关闭',
        action: () => {
          this.toggleControlItem('water')
        }
      }
    ]
  }

  // 切换控制项状态
  private toggleControlItem(id: string) {
    const item = this.controlItems.find(item => item.id === id)
    if (item) {
      item.isActive = !item.isActive

      // 更新状态文本
      switch (id) {
        case 'light':
          item.status = item.isActive ? '开启' : '关闭'
          item.icon = item.isActive ? $r('app.media.deng_on') : $r('app.media.deng_off')
          break
        case 'fan':
          item.status = item.isActive ? '运行中' : '关闭'
          break
      }

      console.log(`${item.title} ${item.status}`)
    }
  }

  build() {
    Column({ space: 0 }) {
      // 头部
      ControlPanelHeader({
        title: '设备状态'
      })

      // 控制项列表
      List({ space: 12 }) {
        ForEach(this.controlItems, (item: ControlButtonItem) => {
          ListItem() {
            ModernControlButton({ item: item })
          }
        })
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 20, right: 20, bottom: 20 })
      .scrollBar(BarState.Off)

      // 底部信息
      Row({ space: 8 }) {
        Circle({ width: 6, height: 6 })
          .fill('#4CAF50')

        Text('系统运行正常')
          .fontSize(12)
          .fontColor('#E8F5E9')

        Blank()

        Text('v1.0.0')
          .fontSize(10)
          .fontColor('rgba(255, 255, 255, 0.5)')
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 16 })
    }
    .width(200)
    .height(420)
    .backgroundColor('rgba(0, 0, 0, 0.17)')
    .backdropBlur(70)
    .borderRadius(20)
    .border({
      width: 1,
      color: 'rgba(255, 255, 255, 0.2)'
    })
    .shadow({
      radius: 20,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 6
    })
    .opacity(this.isVisible ? 1 : 0)
    .animation({
      duration: 300,
      curve: Curve.EaseInOut
    })
    .transform({
      origin: { x: 1, y: 0 }
    })
  }
}