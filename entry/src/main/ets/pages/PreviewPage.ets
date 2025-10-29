import router from '@ohos.router'
import window from '@ohos.window'
import { SmartFarm } from '../model/SmartFarm'

/* ---------------- 实时监控组件（从HomePage复制） ---------------- */
@Component
struct SoilHumidityCard {
  @Prop smartFarm: SmartFarm;

  private getHumidity(): number {
    if (!this.smartFarm) {
      return 50;
    }
    const baseValue = this.smartFarm.humidity ? parseFloat(this.smartFarm.humidity) : 50;
    return Math.round((baseValue + 20) * 100) / 100;
  }

  private color() {
    return this.getHumidity() < 60 ? '#FF5722' : '#00C853'
  }

  private text() {
    return this.getHumidity() < 60 ? '干旱' : '适宜'
  }

  build() {
    Column({ space: 8 }) {
      Text('土壤湿度')
        .fontSize(12)
        .fontColor('#666666')
        .width('100%')
        .textAlign(TextAlign.Center)

      Stack() {
        Circle()
          .width(70)
          .height(70)
          .stroke('#F0F0F0')
          .strokeWidth(8)
          .fill(Color.Transparent)
        Circle()
          .width(70)
          .height(70)
          .stroke(this.color())
          .strokeWidth(8)
          .fill(Color.Transparent)
          .strokeDashArray([this.len(this.getHumidity()), this.len(100 - this.getHumidity())])
          .rotate({ angle: -45 })
          .strokeLineCap(1)

        Column({ space: 2 }) {
          Text(this.smartFarm && this.smartFarm.humidity ? `${this.getHumidity().toFixed(2)}%` : "--")
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#212121')
          Text(this.text()).fontSize(10).fontColor(this.color())
        }
      }
      .width(70)
      .height(70)
      .alignContent(Alignment.Center)
    }
    .width('100%')
    .height(120)
    .padding(12)
    .backgroundColor('rgba(255, 255, 255, 0.9)')
    .borderRadius(12)
    .border({ width: 1, color: '#EEEEEE' })
  }

  private len(p: number): number {
    return Math.PI * (70 - 8) * (p / 100)
  }
}

@Component
struct CenteredEnvCard {
  icon?: Resource
  label: string = ''
  @Prop value: string = ''
  unit: string = ''

  private formatValue(val: string): string {
    if (!val || isNaN(parseFloat(val))) {
      return val;
    }
    const num = parseFloat(val);
    return num.toFixed(2).replace(/\.?0*$/, '');
  }

  private getDisplayValue(): string {
    if (this.value && (this.value.includes('Lux') || this.value.includes('℃') || this.value.includes('%'))) {
      return this.value;
    }
    const formattedValue = this.formatValue(this.value);
    if (formattedValue === '--' || formattedValue === '') {
      return `-- ${this.unit}`;
    }
    return `${formattedValue} ${this.unit}`;
  }

  build() {
    Row({ space: 6 }) {
      Image(this.icon).width(20).height(20)
      Column({ space: 2 }) {
        Text(this.label).fontSize(12).fontColor('#666666')
        Text(this.getDisplayValue())
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#212121')
      }
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height(55)
    .justifyContent(FlexAlign.Center)
    .padding({
      top: 6,
      bottom: 6,
      left: 2,
      right: 6
    })
    .backgroundColor('rgba(255, 255, 255, 0.9)')
    .borderRadius(10)
    .border({ width: 1, color: '#EEEEEE' })
  }
}

@Component
struct RealTimeMonitor {
  @Prop smartFarm: SmartFarm;

  build() {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        SoilHumidityCard({ smartFarm: this.smartFarm }).width('35%');
        Column({ space: 8 }) {
          CenteredEnvCard({
            icon: $r('app.media.sun'),
            label: '光照',
            value: this.smartFarm?.illumination || "--",
            unit: 'Lux'
          }).width('100%');
          Row({ space: 6 }) {
            CenteredEnvCard({
              icon: $r('app.media.temp_icon'),
              label: '温度',
              value: this.smartFarm?.temperature || "--",
              unit: '℃'
            }).width('48%');
            CenteredEnvCard({
              icon: $r('app.media.humid_icon'),
              label: '湿度',
              value: this.smartFarm?.humidity || "--",
              unit: '%'
            }).width('48%');
          }
        }
        .width('65%')
        .justifyContent(FlexAlign.Center);
      }
    }
    .width(280)
    .padding(8)
    .backgroundColor('rgba(255, 255, 255, 0.1)')
    .borderRadius(12)
    .backdropBlur(10)
  }
}

@Entry
@Component
struct PreviewPage {
  @State message: string = '实时预览页面'
  @State rotationAngle: number = 0
  private timer: number = -1
  private dataUpdateTimer: number = -1
  @State smartFarm: SmartFarm = new SmartFarm();
  @State isSidebarExpanded: boolean = false
  
  aboutToAppear() {
    // 安全地从AppStorage获取smartFarm数据
    this.updatesmartFarmFromStorage();
    
    // 启动定期更新数据的定时器
    this.dataUpdateTimer = setInterval(() => {
      this.updatesmartFarmFromStorage();
    }, 1000); // 每秒更新一次
    
    // 确保页面为横屏（双重保险）
    window.getLastWindow(getContext()).then((windowClass: window.Window) => {
      windowClass.setPreferredOrientation(window.Orientation.LANDSCAPE)
        .then(() => {
          console.log('PreviewPage: 屏幕已设置为横屏');
        })
        .catch((err: Error) => {
          console.error('PreviewPage: 设置横屏失败:', err);
        });
    }).catch((err: Error) => {
      console.error('PreviewPage: 获取窗口失败:', err);
    })
    
    // 启动旋转动画
    this.startRotation()
  }
  
  aboutToDisappear() {
    // 页面销毁时恢复竖屏
    window.getLastWindow(getContext()).then((windowClass: window.Window) => {
      windowClass.setPreferredOrientation(window.Orientation.PORTRAIT)
    }).catch((err: Error) => {
      console.error('恢复竖屏失败:', err);
    })
    
    // 停止旋转动画
    this.stopRotation()
    
    // 停止数据更新定时器
    if (this.dataUpdateTimer !== -1) {
      clearInterval(this.dataUpdateTimer)
      this.dataUpdateTimer = -1
    }
  }
  
  // 从AppStorage更新smartFarm数据的方法
  private updatesmartFarmFromStorage() {
    try {
      const storedsmartFarm = AppStorage.get("smartFarm") as SmartFarm;
      if (storedsmartFarm) {
        // 检查数据是否有变化
        if (JSON.stringify(this.smartFarm) !== JSON.stringify(storedsmartFarm)) {
          this.smartFarm = storedsmartFarm;
          console.log('PreviewPage: smartFarm数据已更新');
        }
      }
    } catch (error) {
      console.error('PreviewPage: 更新smartFarm数据失败:', error);
    }
  }

  // 启动旋转动画
  private startRotation() {
    this.timer = setInterval(() => {
      this.rotationAngle = (this.rotationAngle + 8) % 360
    }, 30) // 每30ms旋转8度，加快旋转速度
  }

  // 停止旋转动画
  private stopRotation() {
    if (this.timer !== -1) {
      clearInterval(this.timer)
      this.timer = -1
    }
  }
  
  build() {
    Stack() {
      // 背景图片层 - 扩充整个屏幕
      Image($r('app.media.bg_off'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      
      // 风扇层叠图片 - 覆盖在背景上方
      Image($r('app.media.fengshan'))
        .width(80)
        .height(80)
        .objectFit(ImageFit.Contain)
        .opacity(0.8) // 可以调整透明度让背景部分透出
        .position({ x: 225, y: 80 }) // 指定位置
        .rotate({ angle: this.rotationAngle }) // 以图片中心为圆点旋转
        .animation({
          duration: 0, // 直接更新角度，不使用过渡动画
          curve: Curve.Linear
        })
      
      // 返回按钮 - 固定在左上角
      Row() {
        Row() {
          Text('‹')
            .fontSize(20)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
            .margin({ right: 2 })
          Text('返回')
            .fontSize(16)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
        }
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .backgroundColor('rgba(27, 94, 32, 0.4)')
          .backdropBlur(10)
          .borderRadius(20)
          .border({ width: 1, color: 'rgba(46, 125, 50, 0.6)' })
          .onClick(() => {
            // 返回上一页
            router.back()
          })
          .animation({
            duration: 200,
            curve: Curve.EaseInOut
          })
          .stateStyles({
            normal: {
              .backgroundColor('rgba(27, 94, 32, 0.4)')
              .backdropBlur(10)
              .border({ width: 1, color: 'rgba(46, 125, 50, 0.6)' })
              .animation({
                duration: 150,
                curve: Curve.EaseInOut
              })
            },
            pressed: {
              .backgroundColor('rgba(27, 94, 32, 0.7)')
              .backdropBlur(15)
              .border({ width: 1, color: 'rgba(46, 125, 50, 0.8)' })
              .animation({
                duration: 150,
                curve: Curve.EaseInOut
              })
            }
          })
        }
        .position({ x: 16, y: 15 }) // 固定位置在左上角
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
      
      // 实时监控组件 - 固定在左下角
      RealTimeMonitor({ smartFarm: this.smartFarm })
        .position({ x: 16, y: '100%' })
        .translate({ y: -120 }) // 向上偏移组件高度，向下移动了一些
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      
      // 展开按钮 - 固定在右上角
      Row() {
        Text(this.isSidebarExpanded ? '✕' : '☰')
          .fontSize(24)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .backgroundColor('rgba(56, 142, 60, 0.7)')
      .backdropBlur(8)
      .borderRadius(20)
      .position({ x: '100%', y: 15 })
      .translate({ x: -55, y: 0 })
      .onClick(() => {
        this.isSidebarExpanded = !this.isSidebarExpanded
      })
      .stateStyles({
        normal: {
          .backgroundColor('rgba(56, 142, 60, 0.7)')
          .backdropBlur(8)
        },
        pressed: {
          .backgroundColor('rgba(56, 142, 60, 0.9)')
          .backdropBlur(12)
        }
      })
      .shadow({ radius: 10, color: '#1A000000', offsetX: 0, offsetY: 2 })
      .zIndex(20) // 确保按钮在最上层
      
      // 控制面板容器 - 固定在按钮位置
      Column() {
        Column({ space: 16 }) {
          // 顶部标题栏
          Row() {
            Text('控制面板')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .margin({ top: 16 })
          
          // 控制按钮组
          Column({ space: 12 }) {
            Button('灯光控制')
              .width('100%')
              .height(50)
              .backgroundColor('rgba(255, 255, 255, 0.2)')
              .fontColor(Color.White)
              .fontSize(16)
              .borderRadius(12)
              .onClick(() => {
                console.log('灯光控制被点击')
              })
            
            Button('风扇控制')
              .width('100%')
              .height(50)
              .backgroundColor('rgba(255, 255, 255, 0.2)')
              .fontColor(Color.White)
              .fontSize(16)
              .borderRadius(12)
              .onClick(() => {
                console.log('风扇控制被点击')
              })
            
            Button('报警设置')
              .width('100%')
              .height(50)
              .backgroundColor('rgba(255, 255, 255, 0.2)')
              .fontColor(Color.White)
              .fontSize(16)
              .borderRadius(12)
              .onClick(() => {
                console.log('报警设置被点击')
              })
            
            Blank()
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 20, right: 20, top: 20 })
        }
        .width(280)
        .height(400)
        .backgroundColor('rgba(56, 142, 60, 0.8)')
        .backdropBlur(20)
        .borderRadius(16)
        .scale({ 
          x: this.isSidebarExpanded ? 1 : 0, 
          y: this.isSidebarExpanded ? 1 : 0 
        })
        .opacity(this.isSidebarExpanded ? 1 : 0)
        .shadow({
          radius: this.isSidebarExpanded ? 20 : 0,
          color: '#1A000000',
          offsetX: 0,
          offsetY: 4
        })
        .animation({
          duration: this.isSidebarExpanded ? 400 : 300,
          curve: this.isSidebarExpanded ? Curve.EaseOut : Curve.EaseIn,
          delay: this.isSidebarExpanded ? 0 : 0
        })
      }
      .width(280)
      .height(400)
      .position({ x: '100%', y: 15 })
      .translate({ x: -55, y: 0 })
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      .animation({
        duration: this.isSidebarExpanded ? 400 : 300,
        curve: this.isSidebarExpanded ? Curve.EaseOut : Curve.EaseIn,
        delay: this.isSidebarExpanded ? 0 : 0
      })
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}