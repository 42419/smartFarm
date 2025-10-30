import { SmartFarm } from "../model/SmartFarm"

// 控制项接口定义
interface ControlItem {
  id: string
  title: string
  icon: Resource
  activeIcon?: Resource
  isActive: boolean
  status: string
  color: string
  action: () => void
}

// 模块化控制按钮组件
@Component
struct ModernControlButton {
  @Prop item: ControlItem
  @State isPressed: boolean = false
  @State animationProgress: number = 0

  build() {
    Row({ space: 14 }) {
      // 图标容器
      Stack() {
        Circle()
          .width(44)
          .height(44)
          .fill(this.isPressed ? this.item.color + '33' :
            (this.item.isActive ? this.item.color + '1A' : 'rgba(255, 255, 255, 0.05)'))
          .stroke(this.item.isActive ? this.item.color : 'rgba(255, 255, 255, 0.2)')
          .strokeWidth(2)
          .animation({
            duration: 250,
            curve: Curve.EaseInOut
          })

        Image(this.item.isActive && this.item.activeIcon ? this.item.activeIcon : this.item.icon)
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .fillColor(this.item.isActive ? this.item.color : '#FFFFFF')
          .opacity(this.item.isActive ? 1 : 0.7)
          .animation({
            duration: 200,
            curve: Curve.EaseInOut
          })
      }
      .alignContent(Alignment.Center)

      // 文本信息
      Column({ space: 4 }) {
        Text(this.item.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .opacity(this.item.isActive ? 1 : 0.8)

        Row({ space: 6 }) {
          // 状态指示灯
          Circle()
            .width(6)
            .height(6)
            .fill(this.item.isActive ? this.item.color : 'rgba(255, 255, 255, 0.3)')
            .animation({
              duration: 300,
              curve: Curve.EaseInOut
            })

          Text(this.item.status)
            .fontSize(13)
            .fontColor(this.item.isActive ? this.item.color + 'CC' : 'rgba(255, 255, 255, 0.6)')
            .fontWeight(FontWeight.Regular)
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 动作箭头
      Text('›')
        .fontSize(20)
        .fontColor(this.item.isActive ? this.item.color + '99' : 'rgba(255, 255, 255, 0.3)')
        .fontWeight(FontWeight.Lighter)
        .animation({
          duration: 200,
          curve: Curve.EaseInOut
        })
    }
    .width('100%')
    .height(72)
    .padding({ left: 16, right: 16 })
    .backgroundColor(this.isPressed ? 'rgba(255, 255, 255, 0.12)' : 'rgba(255, 255, 255, 0.03)')
    .borderRadius(16)
    .border({
      width: 1,
      color: this.isPressed ? 'rgba(255, 255, 255, 0.2)' :
        (this.item.isActive ? this.item.color + '33' : 'rgba(255, 255, 255, 0.1)')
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
      duration: 200,
      curve: Curve.EaseInOut
    })
    .stateStyles({
      normal: {
        .transform({ scale: 1 })
        .shadow({
          radius: 0,
          color: 'transparent',
          offsetX: 0,
          offsetY: 0
        })
      },
      pressed: {
        .transform({ scale: 0.98 })
        .shadow({
          radius: 8,
          color: this.item.color + '33',
          offsetX: 0,
          offsetY: 2
        })
      }
    })
  }
}

// 控制面板头部组件
@Component
struct PanelHeader {
  @Prop title: string
  @Prop isVisible: boolean

  build() {
    Row({ space: 12 }) {
      // 装饰线条
      Row()
        .width(4)
        .height(24)
        .linearGradient({
          angle: 90,
          colors: [
            ['#FF6B35', 0.0],
            ['#F7931E', 1.0]
          ]
        })
        .borderRadius(2)

      Column({ space: 2 }) {
        Text(this.title)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')

        Text('智能农场设备状态')
          .fontSize(12)
          .fontColor('rgba(255, 255, 255, 0.6)')
          .fontWeight(FontWeight.Regular)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(20)
  }
}

// 状态指示器组件
@Component
struct StatusIndicator {
  @Prop systemStatus: string = 'normal'
  @Prop deviceCount: number = 0
  @Prop activeDevices: number = 0

  private getStatusColor(): string {
    switch (this.systemStatus) {
      case 'normal':
        return '#4CAF50'
      case 'warning':
        return '#FF9800'
      case 'error':
        return '#F44336'
      default:
        return '#4CAF50'
    }
  }

  private getStatusText(): string {
    switch (this.systemStatus) {
      case 'normal':
        return '系统运行正常'
      case 'warning':
        return '系统警告'
      case 'error':
        return '系统异常'
      default:
        return '系统运行正常'
    }
  }

  build() {
    Row({ space: 12 }) {
      // 状态指示灯
      Stack() {
        Circle()
          .width(12)
          .height(12)
          .fill(this.getStatusColor())
          .shadow({
            radius: 6,
            color: this.getStatusColor() + '66',
            offsetX: 0,
            offsetY: 0
          })

        if (this.systemStatus === 'normal') {
          Circle()
            .width(12)
            .height(12)
            .fill(this.getStatusColor())
            .scale({ x: 1.5, y: 1.5 })
            .opacity(0.3)
            .animation({
              duration: 1500,
              curve: Curve.EaseInOut,
              iterations: -1,
              playMode: PlayMode.Alternate
            })
        }
      }

      Column({ space: 2 }) {
        Text(this.getStatusText())
          .fontSize(12)
          .fontColor('rgba(255, 255, 255, 0.8)')
          .fontWeight(FontWeight.Medium)

        Text(`${this.activeDevices}/${this.deviceCount} 设备在线`)
          .fontSize(10)
          .fontColor('rgba(255, 255, 255, 0.5)')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 版本信息
      Text('v2.0.1')
        .fontSize(10)
        .fontColor('rgba(255, 255, 255, 0.4)')
        .fontWeight(FontWeight.Regular)
    }
    .width('100%')
    .padding({ left: 20, right: 20, bottom: 16 })
  }
}

// 现代化控制面板主组件
@Component
export struct ModernControlPanel {
  @Prop isVisible: boolean
  @Prop @Watch('onSmartFarmChange') smartFarm: SmartFarm
  onFanToggle: () => void = () => {}
  @State controlItems: ControlItem[] = []
  @State systemStatus: string = 'normal'

  aboutToAppear() {
    // 初始化控制项，采用创新的渐变色彩方案
    this.initializeControlItems()

    // 更新系统状态
    this.updateSystemStatus()
  }

  // 初始化控制项
  private initializeControlItems() {
    this.controlItems = [
      {
        id: 'light',
        title: '智能照明',
        icon: $r('app.media.light'),
        activeIcon: $r('app.media.light'),
        isActive: this.smartFarm?.lightStatus === 'ON',
        status: this.smartFarm?.lightStatus === 'ON' ? '已开启' : '已关闭',
        color: '#FFD700', // 明亮的黄色
        action: (): void => this.toggleControlItem('light')
      },
      {
        id: 'fan',
        title: '通风系统',
        icon: $r('app.media.fan'),
        isActive: this.smartFarm?.motorStatus === 'ON',
        status: this.smartFarm?.motorStatus === 'ON' ? '运行中' : '待机中',
        color: '#4FC3F7', // 清新的蓝色
        action: (): void => {
          this.onFanToggle()
          this.toggleControlItem('fan')
        }
      },
      {
        id: 'water',
        title: '灌溉系统',
        icon: $r('app.media.shuidi'),
        isActive: false,
        status: '已关闭',
        color: '#2196F3', // 标准蓝色
        action: (): void => this.toggleControlItem('water')
      }
    ]
  }

  // 更新控制项状态
  private updateControlItems() {
    this.controlItems.forEach(item => {
      switch (item.id) {
        case 'light':
          item.isActive = this.smartFarm?.lightStatus === 'ON'
          item.status = item.isActive ? '已开启' : '已关闭'
          break
        case 'fan':
          item.isActive = this.smartFarm?.motorStatus === 'ON'
          item.status = item.isActive ? '运行中' : '待机中'
          break
        case 'water':
          item.isActive = item.isActive // 灌溉系统状态保持不变
          item.status = item.isActive ? '灌溉中' : '已关闭'
          break
      }
    })
  }

  // 切换控制项状态
  private toggleControlItem(id: string) {
    const item = this.controlItems.find(item => item.id === id)
    if (item) {
      // 对于风扇，状态由smartFarm控制，不在这里切换
      if (id !== 'fan') {
        item.isActive = !item.isActive
      }

      // 更新状态文本
      switch (id) {
        case 'light':
          item.status = item.isActive ? '已开启' : '已关闭'
          if (this.smartFarm) {
            this.smartFarm.lightStatus = item.isActive ? 'ON' : 'OFF'
          }
          break
        case 'fan':
          // 风扇状态由smartFarm.motorStatus决定
          item.isActive = this.smartFarm?.motorStatus === 'ON'
          item.status = item.isActive ? '运行中' : '待机中'
          break
        case 'water':
          item.status = item.isActive ? '灌溉中' : '已关闭'
          break
      }

      console.log(`${item.title} ${item.status}`)
    }
  }

  // 更新系统状态
  private updateSystemStatus() {
    const activeCount = this.controlItems.filter(item => item.isActive).length
    const totalCount = this.controlItems.length

    if (activeCount === 0) {
      this.systemStatus = 'normal'
    } else if (activeCount < totalCount / 2) {
      this.systemStatus = 'normal'
    } else {
      this.systemStatus = 'normal'
    }
  }

  // 监听SmartFarm变化
  onSmartFarmChange() {
    console.log('SmartFarm数据变化，更新控制项状态')
    this.updateControlItems()
  }

  build() {
    Column({ space: 0 }) {
      // 头部
      PanelHeader({
        title: '控制面板',
        isVisible: this.isVisible
      })

      // 控制项列表
      List({ space: 12 }) {
        ForEach(this.controlItems, (item: ControlItem, index: number) => {
          ListItem() {
            ModernControlButton({ item: item })
          }
          .animation({
            duration: 300,
            curve: Curve.EaseInOut,
            delay: index * 50 // 错开动画时间
          })
        })
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 20, right: 20 })
      .scrollBar(BarState.Off)

      // 底部状态指示器
      StatusIndicator({
        systemStatus: this.systemStatus,
        deviceCount: this.controlItems.length,
        activeDevices: this.controlItems.filter(item => item.isActive).length
      })
    }
    .width(320)
    .height(520)
    .backgroundColor('rgba(30, 30, 40, 0.75)')
    .backdropBlur(20)
    .borderRadius(24)
    .border({
      width: 1,
      color: 'rgba(255, 255, 255, 0.1)'
    })
    .shadow({
      radius: 20,
      color: 'rgba(0, 0, 0, 0.2)',
      offsetX: 0,
      offsetY: 8
    })
    .shadow({
      radius: 25,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 8
    })
    .translate({ x: this.isVisible ? 0 : 320, y: 0 })
    .opacity(this.isVisible ? 1 : 0)
    .animation({
      duration: this.isVisible ? 400 : 300,
      curve: this.isVisible ? Curve.EaseOut : Curve.EaseInOut,
      delay: this.isVisible ? 0 : 0
    })
  }
}