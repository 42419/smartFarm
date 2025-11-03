import router from '@ohos.router'
import window from '@ohos.window'
import { SmartFarm } from '../model/SmartFarm'
import { ModernControlPanel } from '../components/ControlPanel'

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
  @State panelAnimationProgress: number = 0
  @State backgroundOpacity: number = 1.0
  @State fanIsRunning: boolean = false
  @State currentBackground: Resource = $r('app.media.bg_off')
  @State bgOffOpacity: number = 1.0
  @State bgOnOpacity: number = 0.0
  @State lightGlowExpand: number = 1.0 // 光晕展开状态，1.0为正常，大于1为展开
  private lightGlowTimer: number = -1 // 光晕展开动画定时器

  aboutToAppear() {
    // 安全地从AppStorage获取smartFarm数据
    this.updatesmartFarmFromStorage();

    // 初始化背景图片透明度 - 确保只有一张背景可见
    if (this.smartFarm?.irrigationStatus === 'ON') {
      this.bgOffOpacity = 0.01;
      this.bgOnOpacity = 0.99;
    } else {
      this.bgOffOpacity = 0.99;
      this.bgOnOpacity = 0.01;
    }

    // 启动定期更新数据的定时器
    this.dataUpdateTimer = setInterval(() => {
      this.updatesmartFarmFromStorage();
    }, 1000); // 每秒更新一次

    // 启动光晕展开动画（如果灯泡开启）
    this.startLightGlowAnimation();

    // 确保页面为横屏（已在HomePage中设置，这里作为双重保险，但不会阻塞）
    // 使用微延迟确保与页面进入动画同步
    setTimeout(() => {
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
      });
    }, 0); // 使用setTimeout确保不阻塞页面渲染

    // 风扇初始状态为停止，不自动旋转
  }

  aboutToDisappear() {
    // 停止旋转动画
    this.stopRotation()

    // 停止光晕展开动画
    this.stopLightGlowAnimation()

    // 停止数据更新定时器
    if (this.dataUpdateTimer !== -1) {
      clearInterval(this.dataUpdateTimer)
      this.dataUpdateTimer = -1
    }

    // 确保在页面消失时强制设置竖屏（作为双重保险）
    window.getLastWindow(getContext()).then((windowClass: window.Window) => {
      windowClass.setPreferredOrientation(window.Orientation.PORTRAIT)
        .then(() => {
          console.log('PreviewPage: aboutToDisappear - 屏幕已设置为竖屏');
        })
        .catch((err: Error) => {
          console.error('PreviewPage: aboutToDisappear - 设置竖屏失败:', err);
        });
    }).catch((err: Error) => {
      console.error('PreviewPage: aboutToDisappear - 获取窗口失败:', err);
    });
  }

  // 启动光晕展开动画
  private startLightGlowAnimation() {
    if (this.lightGlowTimer === -1 && this.smartFarm?.lightStatus === 'ON') {
      this.lightGlowTimer = setInterval(() => {
        // 使用二次函数曲线实现展开效果：从1.0到1.8再回到1.0
        const progress = (Date.now() % 4000) / 4000; // 4秒一个周期
        this.lightGlowExpand = 1.0 + 0.8 * Math.sin(progress * Math.PI); // 使用sin函数实现平滑的二次展开效果
      }, 50); // 每50ms更新一次，实现流畅动画
    }
  }

  // 停止光晕展开动画
  private stopLightGlowAnimation() {
    if (this.lightGlowTimer !== -1) {
      clearInterval(this.lightGlowTimer)
      this.lightGlowTimer = -1
      this.lightGlowExpand = 1.0 // 重置为初始状态
    }
  }

  // 从AppStorage更新smartFarm数据的方法
  private updatesmartFarmFromStorage() {
    try {
      const storedsmartFarm = AppStorage.get("smartFarm") as SmartFarm;
      if (storedsmartFarm) {
        // 检查是否有数据变化（包括传感器数据和设备状态）
        const hasDataChanged =
          this.smartFarm.illumination !== storedsmartFarm.illumination ||
            this.smartFarm.temperature !== storedsmartFarm.temperature ||
            this.smartFarm.humidity !== storedsmartFarm.humidity ||
            this.smartFarm.smoke !== storedsmartFarm.smoke ||
            this.smartFarm.irrigationStatus !== storedsmartFarm.irrigationStatus ||
            this.smartFarm.motorStatus !== storedsmartFarm.motorStatus ||
            this.smartFarm.lightStatus !== storedsmartFarm.lightStatus ||
            this.smartFarm.alarmLightState !== storedsmartFarm.alarmLightState ||
            this.smartFarm.bodyState !== storedsmartFarm.bodyState;

        if (hasDataChanged) {
          // 检查灌溉系统状态是否变化，如果是则触发背景切换动画
          const irrigationStatusChanged = this.smartFarm.irrigationStatus !== storedsmartFarm.irrigationStatus;

          // 检查风扇状态是否变化
          const motorStatusChanged = this.smartFarm.motorStatus !== storedsmartFarm.motorStatus;

          // 更新传感器数据
          this.smartFarm.illumination = storedsmartFarm.illumination;
          this.smartFarm.temperature = storedsmartFarm.temperature;
          this.smartFarm.humidity = storedsmartFarm.humidity;
          this.smartFarm.smoke = storedsmartFarm.smoke;

          // 同步硬件设备状态（从硬件获取的最新状态）
          if (storedsmartFarm.motorStatus !== undefined && storedsmartFarm.motorStatus !== null) {
            this.smartFarm.motorStatus = storedsmartFarm.motorStatus;
          }
          if (storedsmartFarm.lightStatus !== undefined && storedsmartFarm.lightStatus !== null) {
            this.smartFarm.lightStatus = storedsmartFarm.lightStatus;
          }
          this.smartFarm.alarmLightState = storedsmartFarm.alarmLightState;
          this.smartFarm.bodyState = storedsmartFarm.bodyState;

          // 当风扇状态变化时，同步更新风扇旋转动画
          if (motorStatusChanged && storedsmartFarm.motorStatus !== undefined && storedsmartFarm.motorStatus !== null) {
            const shouldRun = storedsmartFarm.motorStatus === 'ON';
            if (this.fanIsRunning !== shouldRun) {
              this.fanIsRunning = shouldRun;
              if (shouldRun) {
                this.startRotation();
                console.log('PreviewPage: 风扇硬件已开启，启动旋转动画');
              } else {
                this.stopRotation();
                console.log('PreviewPage: 风扇硬件已关闭，停止旋转动画');
              }
            }
          }

          // 当灯光状态变化时，同步更新光晕展开动画
          const lightStatusChanged = this.smartFarm.lightStatus !== storedsmartFarm.lightStatus;
          if (lightStatusChanged && storedsmartFarm.lightStatus !== undefined && storedsmartFarm.lightStatus !== null) {
            if (storedsmartFarm.lightStatus === 'ON') {
              this.startLightGlowAnimation();
              console.log('PreviewPage: 灯光已开启，启动光晕展开动画');
            } else {
              this.stopLightGlowAnimation();
              console.log('PreviewPage: 灯光已关闭，停止光晕展开动画');
            }
          }

          if (irrigationStatusChanged) {
            // 执行背景切换淡入淡出动画 - 确保平滑过渡
            if (storedsmartFarm.irrigationStatus === 'ON') {
              // bg_on淡入，bg_off淡出
              this.bgOnOpacity = 0.99; // 使用接近1但不完全为1的值避免闪烁
              this.bgOffOpacity = 0.01; // 使用接近0但不完全为0的值避免闪烁
            } else {
              // bg_off淡入，bg_on淡出
              this.bgOffOpacity = 0.99; // 使用接近1但不完全为1的值避免闪烁
              this.bgOnOpacity = 0.01; // 使用接近0但不完全为0的值避免闪烁
            }
            this.smartFarm.irrigationStatus = storedsmartFarm.irrigationStatus;
          } else {
            this.smartFarm.irrigationStatus = storedsmartFarm.irrigationStatus;
          }

          console.log('PreviewPage: 传感器数据和设备状态已同步 - 风扇:', this.smartFarm.motorStatus, '照明:',
            this.smartFarm.lightStatus);
        }
      }
    } catch (error) {
      console.error('PreviewPage: 更新smartFarm数据失败:', error);
    }
  }

  // 面板状态变化处理
  private onPanelStateChange(isExpanded: boolean) {
    if (isExpanded) {
      // 面板展开时的动画
      this.backgroundOpacity = 1.0
      this.panelAnimationProgress = 1.0
    } else {
      // 面板收起时的动画
      this.backgroundOpacity = 1.0
      this.panelAnimationProgress = 0.0
    }
  }

  // 启动旋转动画
  private startRotation() {
    console.log(`startRotation called: timer=${this.timer}, fanIsRunning=${this.fanIsRunning}`)
    if (this.timer === -1) {
      this.timer = setInterval(() => {
        this.rotationAngle = (this.rotationAngle + 20) % 360
      }, 20) // 每20ms旋转20度，加快旋转速度
      console.log(`风扇旋转已启动，timer=${this.timer}`)
    } else {
      console.log(`风扇已在旋转中，timer=${this.timer}`)
    }
  }

  // 停止旋转动画
  private stopRotation() {
    console.log(`stopRotation called: timer=${this.timer}`)
    if (this.timer !== -1) {
      clearInterval(this.timer)
      this.timer = -1
      console.log(`风扇旋转已停止`)
    } else {
      console.log(`风扇已经停止`)
    }
  }

  // 切换风扇状态
  private toggleFan() {
    this.fanIsRunning = !this.fanIsRunning
    console.log(`风扇状态切换: ${this.fanIsRunning ? '开启' : '关闭'}`)

    if (this.fanIsRunning) {
      this.startRotation()
    } else {
      this.stopRotation()
    }

    // 更新smartFarm中的风扇状态
    if (this.smartFarm) {
      this.smartFarm.motorStatus = this.fanIsRunning ? 'ON' : 'OFF'
      console.log(`SmartFarm motorStatus 更新为: ${this.smartFarm.motorStatus}`)
      // 同步更新到AppStorage，确保控制面板能获取到最新状态
      AppStorage.set("smartFarm", this.smartFarm)
      console.log(`风扇状态已同步到AppStorage: ${this.fanIsRunning ? 'ON' : 'OFF'}`)
    }
  }

  build() {
    Stack() {
      // 背景触摸层 - 用于关闭面板
      if (this.isSidebarExpanded) {
        Row()
          .width('100%')
          .height('100%')
          .backgroundColor('transparent')
          .onClick(() => {
            this.isSidebarExpanded = false
            this.onPanelStateChange(this.isSidebarExpanded)
          })
          .zIndex(5)
      }
      // 背景图片层 - bg_off
      Image($r('app.media.bg_off'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
        .opacity(this.bgOffOpacity * this.backgroundOpacity)
        .animation({
          duration: 500,
          curve: Curve.EaseInOut
        })

      // 背景图片层 - bg_on
      Image($r('app.media.bg_on'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
        .opacity(this.bgOnOpacity * this.backgroundOpacity)
        .animation({
          duration: 500,
          curve: Curve.EaseInOut
        })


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

      // // 灯泡光晕效果 - 椭圆形光晕，位于灯泡左下角（放在灯泡下方一层，使其更加融合）
      // if (this.smartFarm?.lightStatus === 'ON') {
      //   // 使用Stack容器，并用clip裁剪去掉四个角的透明模糊
      //   Stack() {
      //     // 模糊的光晕层（稍大一些，让边缘模糊更自然）
      //     Ellipse()
      //       .width(120)
      //       .height(80)
      //       .fill('rgba(255, 223, 0, 0.6)') // 半透明黄色填充，降低透明度使其更融合
      //       .blur(50) // 增强模糊效果实现光晕
      //   }
      //   .width(120)
      //   .height(80)
      //   .clip(true) // 裁剪掉超出椭圆范围的部分，去掉四个角的透明模糊
      //   .transform({
      //     scaleY: this.lightGlowExpand,
      //     scaleX: 1 + (this.lightGlowExpand - 1) * 0.3,
      //     translateY: -40 * (this.lightGlowExpand - 1) // 向上补偿，保持顶部位置不动
      //   }) // 下半部分展开：Y轴缩放实现二次函数展开效果，X轴略微扩展
      //   .position({ x: 620, y: 85 }) // 位于灯泡左下角位置
      //   .opacity(0.8) // 稍微降低整体透明度，使其更融合
      //   .zIndex(3) // 放在背景层和灯泡之间
      //   .animation({
      //     duration: 2000,
      //     curve: Curve.EaseInOut,
      //     iterations: -1,
      //     playMode: PlayMode.Alternate
      //   })
      // }

      if (this.smartFarm?.lightStatus === 'ON') {
        Ellipse()
          .width(20) // 圆的宽度
          .height(20) // 圆的高度（确保是正方形）
          .fill('rgba(255, 255, 0, 1)') // 黄色
          .position({ x: 669, y: 75 }) // 圆形的位置
          .zIndex(1) // 设置层级，确保圆点在其他元素之上
      }


      // 灯泡图片 - 装饰元素（在光晕上方，但在控制面板下方）
      Image($r('app.media.deng'))
        .width(60)
        .height(60)
        .objectFit(ImageFit.Contain)
        .opacity(0.9)
        .position({ x: 660, y: 55 })
        .zIndex(5) // 在光晕之上，但在控制面板(zIndex=10)下方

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
        .padding({
          left: 12,
          right: 12,
          top: 8,
          bottom: 8
        })
        .backgroundColor('rgba(27, 94, 32, 0.4)')
        .backdropBlur(10)
        .borderRadius(20)
        .border({ width: 1, color: 'rgba(46, 125, 50, 0.6)' })
        .onClick(() => {
          // 先设置屏幕为竖屏，然后返回，使旋转和退出动画同时进行
          window.getLastWindow(getContext()).then((windowClass: window.Window) => {
            // 立即设置竖屏
            windowClass.setPreferredOrientation(window.Orientation.PORTRAIT)
              .then(() => {
                console.log('PreviewPage: 屏幕已设置为竖屏，准备返回');
              })
              .catch((err: Error) => {
                console.error('PreviewPage: 设置竖屏失败:', err);
              });
            // 设置后立即返回，旋转和退出动画同时进行
            setTimeout(() => {
              router.back()
            }, 50); // 减少延迟，保持旋转和退出动画同步
          }).catch((err: Error) => {
            console.error('PreviewPage: 获取窗口失败:', err);
            // 获取窗口失败，直接返回
            router.back()
          });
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

      // 现代化控制按钮 - 固定在右上角
      Stack() {
        // 统一的按钮背景
        Circle()
          .width(44)
          .height(44)
          .fill(this.isSidebarExpanded ? 'rgba(255, 255, 255, 0.15)' : 'rgba(30, 30, 40, 0.75)')
          .stroke('rgba(255, 255, 255, 0.3)')
          .strokeWidth(2)
          .backdropBlur(20)
          .shadow({
            radius: 8,
            color: 'rgba(0, 0, 0, 0.2)',
            offsetX: 0,
            offsetY: 4
          })

        if (this.isSidebarExpanded) {
          Text('✕')
            .fontSize(20)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
        } else {
          Image($r('app.media.menu'))
            .width(24)
            .height(24)
            .fillColor(Color.White)
            .objectFit(ImageFit.Contain)
        }
      }
      .onClick(() => {
        this.isSidebarExpanded = !this.isSidebarExpanded
        this.onPanelStateChange(this.isSidebarExpanded)
      })
      .stateStyles({
        normal: {
          .transform({ scale: 1 })
        },
        pressed: {
          .transform({ scale: 0.9 })
        }
      })
      .animation({
        duration: 200,
        curve: Curve.EaseInOut
      })
      .position({ x: '100%', y: 15 })
      .translate({ x: -55, y: 0 })
      .zIndex(20) // 确保按钮在最上层

      // 现代化控制面板
      ModernControlPanel({
        isVisible: this.isSidebarExpanded,
        smartFarm: this.smartFarm,
        onFanToggle: () => {
          this.toggleFan()
        }
      })
        .position({ x: '100%', y: 0 })
        .translate({ x: -320, y: 0 })
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
        .zIndex(10) // 确保控制面板在背景触摸层之上
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}