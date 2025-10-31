import { SmartFarm } from "../model/SmartFarm"

// 控制项类定义
@Observed
class ControlItem {
  id: string
  title: string
  icon: Resource
  activeIcon?: Resource
  isActive: boolean
  status: string
  color: string
  action: () => void

  constructor(id: string, title: string, icon: Resource, activeIcon: Resource | undefined, isActive: boolean,
    status: string, color: string, action: () => void) {
    this.id = id
    this.title = title
    this.icon = icon
    this.activeIcon = activeIcon
    this.isActive = isActive
    this.status = status
    this.color = color
    this.action = action
  }
}

// 模块化控制按钮组件
@Component
struct ModernControlButton {
  @ObjectLink item: ControlItem
  @State isPressed: boolean = false
  @State animationProgress: number = 0

  build() {
    Row({ space: 14 }) {
      // 图标容器 - 使用Stack，图标在后声明确保在上层
      Stack({ alignContent: Alignment.Center }) {
        // 底部圆形背景 - 先声明，在下层
        Circle()
          .width(60)
          .height(60)
          .fill(this.isPressed ? this.item.color + '33' :
            (this.item.isActive ? // 如果控制项处于开启状态
              (this.item.id === 'light' ? '#FFD700' : // 智能照明底色为黄色
                this.item.id === 'fan' ? '#4CAF50' : // 通风系统底色为绿色
                  this.item.id === 'water' ? '#2196F3' : // 灌溉系统底色为蓝色
                    'rgba(255, 255, 255, 0.05)') : // 如果关闭状态，保持原来的底色
              'rgba(255, 255, 255, 0.05)')) // 默认关闭时的颜色
          .stroke('rgba(255, 255, 255, 0.2)')
          .strokeWidth(2)
          .animation({
            duration: 250,
            curve: Curve.EaseInOut
          })

        // 图标 - 后声明，在上层
        Image(this.item.isActive && this.item.activeIcon ? this.item.activeIcon : this.item.icon)
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .renderMode(ImageRenderMode.Template)
          .fillColor(this.item.isActive ? this.item.color : '#FFFFFF')
          .opacity(1) // 始终保持完全不透明
          .animation({
            duration: 200,
            curve: Curve.EaseInOut
          })
      }
      .width(60)
      .height(60)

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
            .fill('rgba(255, 255, 255, 0.3)')
            .animation({
              duration: 300,
              curve: Curve.EaseInOut
            })

          Text(this.item.status)
            .fontSize(13)
            .fontColor('rgba(255, 255, 255, 0.6)')
            .fontWeight(FontWeight.Regular)
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 动作箭头
      Text('›')
        .fontSize(20)
        .fontColor('rgba(255, 255, 255, 0.3)')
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
      color: this.isPressed ? 'rgba(255, 255, 255, 0.2)' : 'rgba(255, 255, 255, 0.1)'
    })
    .onClick(() => {
      // 点击切换状态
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
          color: 'rgba(255, 255, 255, 0.2)',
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
  onFanToggle: () => void = () => {
  }
  @State controlItems: Array<ControlItem> = []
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
      new ControlItem(
        'light',
        '智能照明',
        $r('app.media.light'),
        $r('app.media.light'),
        this.smartFarm?.lightStatus === 'ON',
        this.smartFarm?.lightStatus === 'ON' ? '已开启' : '已关闭',
        '#FFD700', // Change to yellow (Bright Yellow)
        (): void => this.toggleControlItem('light')
      ),
      new ControlItem(
        'fan',
        '通风系统',
        $r('app.media.fan'),
        undefined,
        this.smartFarm?.motorStatus === 'ON',
        this.smartFarm?.motorStatus === 'ON' ? '运行中' : '待机中',
        '#4CAF50', // Change to green (Fresh Green)
        (): void => {
          this.toggleControlItem('fan')
          this.onFanToggle()
        }
      ),
      new ControlItem(
        'water',
        '灌溉系统',
        $r('app.media.shuidi'),
        undefined,
        false,
        '已关闭',
        '#2196F3', // Change to blue (Standard Blue)
        (): void => this.toggleControlItem('water')
      )
    ]
  }

  // 更新控制项状态
  // 更新控制项状态
  private updateControlItems() {
    console.log(`updateControlItems调用，smartFarm状态: light=${this.smartFarm?.lightStatus}, fan=${this.smartFarm?.motorStatus}`)

    // 根据 SmartFarm 状态来更新每个控制项的显示
    this.controlItems.forEach(item => {
      switch (item.id) {
        case 'light':
          const wasActive = item.isActive
          item.isActive = this.smartFarm?.lightStatus === 'ON'
          item.status = item.isActive ? '已开启' : '已关闭'
          if (wasActive !== item.isActive) {
            console.log(`照明按钮状态更新: ${wasActive} -> ${item.isActive}`)
          }
          break
        case 'fan':
          const wasFanActive = item.isActive
          item.isActive = this.smartFarm?.motorStatus === 'ON'
          item.status = item.isActive ? '运行中' : '待机中'
          if (wasFanActive !== item.isActive) {
            console.log(`风扇按钮状态更新: ${wasFanActive} -> ${item.isActive}`)
          }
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
      console.log(`切换${item.title}按钮，当前状态: ${item.status}`)

      // 先更新smartFarm的状态，再更新UI状态
      switch (id) {
        case 'light':
          if (this.smartFarm) {
            const newStatus = this.smartFarm.lightStatus === 'ON' ? 'OFF' : 'ON'
            this.smartFarm.lightStatus = newStatus
            item.isActive = this.smartFarm.lightStatus === 'ON'
            item.status = item.isActive ? '已开启' : '已关闭'
            console.log(`照明状态更新为: ${newStatus}`)
            // 同步更新到AppStorage
            AppStorage.set("smartFarm", this.smartFarm)
            console.log(`照明状态已同步到AppStorage`)
          }
          break
        case 'fan':
          if (this.smartFarm) {
            const newStatus = this.smartFarm.motorStatus === 'ON' ? 'OFF' : 'ON'
            this.smartFarm.motorStatus = newStatus
            item.isActive = this.smartFarm.motorStatus === 'ON'
            item.status = item.isActive ? '运行中' : '待机中'
            console.log(`风扇状态更新为: ${newStatus}`)
            // 同步更新到AppStorage
            AppStorage.set("smartFarm", this.smartFarm)
            console.log(`风扇状态已同步到AppStorage`)
          }
          break
        case 'water':
          // 灌溉系统只更新本地状态
          item.isActive = !item.isActive
          item.status = item.isActive ? '灌溉中' : '已关闭'
          break
      }

      // 不再调用updateControlItems，避免状态被覆盖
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
    console.log('SmartFarm数据变化，选择性更新控制项状态')
    // 只更新传感器数据相关的显示，不更新设备控制状态
    // 设备控制状态应该由用户操作控制，不应该被自动覆盖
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
        ForEach(this.controlItems, (item: ControlItem, index?: number) => {
          ListItem() {
            ModernControlButton({ item: item })
          }
          .animation({
            duration: 300,
            curve: Curve.EaseInOut,
            delay: index ? index * 50 : 0 // 错开动画时间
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
