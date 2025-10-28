import router from '@ohos.router'
import window from '@ohos.window'

@Entry
@Component
struct PreviewPage {
  @State message: string = '实时预览页面'
  @State rotationAngle: number = 0
  private timer: number = -1
  
  aboutToAppear() {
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
        .backgroundColor('#2E7D32')
        .borderRadius(20)
        .border({ width: 1, color: '#4CAF50' })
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
            .backgroundColor('#2E7D32')
            .border({ width: 1, color: '#4CAF50' })
          },
          pressed: {
            .backgroundColor('#1B5E20')
            .border({ width: 1, color: '#2E7D32' })
          }
        })
      }
      .position({ x: 16, y: 15 }) // 固定位置在左上角
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}