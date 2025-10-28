import { MyPage } from '../modelView/MyPage';
import { ControlPage } from '../modelView/ControlPage';
import { HomePage } from '../modelView/HomePage';
import { SmartHome } from '../model/SmartHome';
import { http, webSocket } from '@kit.NetworkKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { promptAction } from '@kit.ArkUI';
import { CommonConstants } from '../common/CommonConstants';

@Entry
@Component
struct MainPage {
  // 当前的索引值
  @State currentIndex: number = 0
  tabController: TabsController = new TabsController()

  // 自定义函数组件,传递3个参数，分别为：页签文字、当前的索引，图标
  @Builder
  TabBuilder(title: string, index: number, image: Resource) {
    Column({ space: 2 }) {
      // 图标容器 - 椭圆形
      Column() {
        SymbolGlyph(image).fontSize(22)
          .fontColor(this.currentIndex == index ? ["#4CAF50"] : ["#999999"])
          .animation({
            duration: 200,
            curve: Curve.EaseInOut
          })
      }
      .width(55)
      .height(35)
      .justifyContent(FlexAlign.Center)
      .borderRadius(27.5)
      .backgroundColor(this.currentIndex == index ? 'rgba(76, 175, 80, 0.1)' : Color.Transparent)
      .animation({
        duration: 200,
        curve: Curve.EaseInOut
      })
      
      // 文字
      Text(title)
        .fontSize(12)
        .fontColor(this.currentIndex == index ? "#4CAF50" : "#999999")
        .fontWeight(this.currentIndex == index ? FontWeight.Medium : FontWeight.Normal)
        .margin({ top: 2 })
        .animation({
          duration: 200,
          curve: Curve.EaseInOut
        })
    }
    .padding({ top: 6, bottom: 6 })
    .onClick(() => {
      this.currentIndex = index
      // 通过TabsController的changeIndex方法来实现跳转至指定索引值对应的TabContent内容
      this.tabController.changeIndex(index)
    })
  }

  @Provide smartHome: SmartHome = new SmartHome();
  ws: webSocket.WebSocket = webSocket.createWebSocket();

  aboutToAppear(): void {
    // 确保smartHome有默认值，然后存储到AppStorage
    if (!this.smartHome) {
      this.smartHome = new SmartHome("--", "--", "--", "--", "OFF", "OFF", "OFF", "OFF");
    }
    AppStorage.setOrCreate("smartHome", this.smartHome);
    console.log('MainPage: smartHome已存储到AppStorage');
    this.getDeviceMessage();
    this.getToken()
  }

  getDeviceMessage() {
    let defaultIpAddress = "ws://192.168.0.178:8083/";
    this.ws.on('open', (err: BusinessError, value: Object) => {
      console.log("wsConnectServer open, status:" +
      JSON.stringify(value))
    });
    this.ws.on('message', (err: BusinessError, value: string |
    ArrayBuffer) => {
      console.log("wsConnectServer message, message:" + value);
      if (!err && typeof value === 'string') {
        console.log("wsConnectServer 收到数据:", value);
        const data: ESObject = JSON.parse(`${value}`);
        console.log("wsConnectServer deviceId:", data.deviceId);
        const properties: SmartHome = data.data[0].properties;
        
        // 安全地创建新的SmartHome实例
        if (properties) {
          this.smartHome = new SmartHome(
            properties.illumination,
            properties.temperature,
            properties.humidity,
            properties.smoke,
            properties.motorStatus,
            properties.lightStatus,
            properties.alarmLightState,
            properties.bodyState
          );
          // 更新AppStorage中的smartHome数据
          AppStorage.set("smartHome", this.smartHome);
        }
        console.log("wsConnectServer 设备属性:", this.smartHome);
        console.log("wsConnectServer 设备属性:", this.smartHome.lightStatus == "ON")
      }
    });
    this.ws.on('close', (err: BusinessError, value:
      webSocket.CloseResult) => {
      console.log("wsConnectServer close, code is " + value.code +
        ", reason is " + value.reason);
    });
    this.ws.on('error', (err: BusinessError) => {
      console.log("wsConnectServer error, error:" +
      JSON.stringify(err));
    });
    this.ws.connect(defaultIpAddress, (err: BusinessError, value) => {
      if (!err) {
        console.log("wsConnectServer Connected successfully");
      } else {
        console.log("wsConnectServer Connection failed. Err:" +
        JSON.stringify(err));
      }
    });
  }

  getToken() {
    let httpRequest: http.HttpRequest = http.createHttp();
    httpRequest.request(
      CommonConstants.AUTH_TOKEN,
      {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json'
        },
        extraData: {
          "auth": {
            "identity": {
              "methods": [
                "password"
              ],
              "password": {
                "user": {
                  "name": CommonConstants.IAM_USER,
                  "password": CommonConstants.IAM_PASSWORD,
                  "domain": {
                    "name": CommonConstants.IAM_DOMAIN
                  }
                }
              }
            },
            "scope": {
              "project": {
                "name": CommonConstants.REGION
              }
            }
          }
        }
      }
    ).then((data) => {
      console.info("httpRequest login:" + JSON.stringify(data))
      if (data.responseCode == 201) {
        console.log("token:" + data.header["x-subject-token"])
        let token: string = data.header["x-subject-token"]
        AppStorage.setOrCreate("token", token)
      } else {
        promptAction.showToast({ message: "获取权限失败" })
      }
    }).catch((err: Object) => {
      console.info("httpRequest err:" + JSON.stringify(err));
      promptAction.showToast({ message: "获取失败" })
    })
  }

  build() {
    Column() {
      // 主要内容区域
      Tabs({ barPosition: BarPosition.End, controller: this.tabController }) {
        TabContent() {
          HomePage()
        }.backgroundColor("#f1f3f5")

        TabContent() {
          ControlPage()
        }.backgroundColor("#f1f3f5")

        TabContent() {
          MyPage()
        }.backgroundColor("#f1f3f5")
      }
      .onChange((index) => {
        this.currentIndex = index
      })
      .barHeight(0)
      .barMode(BarMode.Fixed)
      .barBackgroundColor(Color.Transparent)
      .divider({
        strokeWidth: 0,
        color: 'transparent',
        startMargin: 0,
        endMargin: 0
      })
      .animationDuration(300)
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      .layoutWeight(1)

      // 自定义底部导航栏 - 白色毛玻璃效果
      Row() {
        // 首页
        Column({ space: 2 }) {
          Column() {
            SymbolGlyph($r('sys.symbol.house_fill')).fontSize(22)
              .fontColor(this.currentIndex == 0 ? ["#4CAF50"] : ["#999999"])
              .animation({
                duration: 200,
                curve: Curve.EaseInOut
              })
          }
          .width(55)
          .height(35)
          .justifyContent(FlexAlign.Center)
          .borderRadius(27.5)
          .backgroundColor(this.currentIndex == 0 ? 'rgba(76, 175, 80, 0.1)' : Color.Transparent)
          .animation({
            duration: 200,
            curve: Curve.EaseInOut
          })
          
          Text("首页")
            .fontSize(12)
            .fontColor(this.currentIndex == 0 ? "#4CAF50" : "#999999")
            .fontWeight(this.currentIndex == 0 ? FontWeight.Medium : FontWeight.Normal)
            .margin({ top: 2 })
            .animation({
              duration: 200,
              curve: Curve.EaseInOut
            })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.currentIndex = 0
          this.tabController.changeIndex(0)
        })

        // 数据统计
        Column({ space: 2 }) {
          Column() {
            SymbolGlyph($r("sys.symbol.list_bullet")).fontSize(22)
              .fontColor(this.currentIndex == 1 ? ["#4CAF50"] : ["#999999"])
              .animation({
                duration: 200,
                curve: Curve.EaseInOut
              })
          }
          .width(55)
          .height(35)
          .justifyContent(FlexAlign.Center)
          .borderRadius(27.5)
          .backgroundColor(this.currentIndex == 1 ? 'rgba(76, 175, 80, 0.1)' : Color.Transparent)
          .animation({
            duration: 200,
            curve: Curve.EaseInOut
          })
          
          Text("数据统计")
            .fontSize(12)
            .fontColor(this.currentIndex == 1 ? "#4CAF50" : "#999999")
            .fontWeight(this.currentIndex == 1 ? FontWeight.Medium : FontWeight.Normal)
            .margin({ top: 2 })
            .animation({
              duration: 200,
              curve: Curve.EaseInOut
            })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.currentIndex = 1
          this.tabController.changeIndex(1)
        })

        // 我的
        Column({ space: 2 }) {
          Column() {
            SymbolGlyph($r('sys.symbol.person')).fontSize(22)
              .fontColor(this.currentIndex == 2 ? ["#4CAF50"] : ["#999999"])
              .animation({
                duration: 200,
                curve: Curve.EaseInOut
              })
          }
          .width(55)
          .height(35)
          .justifyContent(FlexAlign.Center)
          .borderRadius(27.5)
          .backgroundColor(this.currentIndex == 2 ? 'rgba(76, 175, 80, 0.1)' : Color.Transparent)
          .animation({
            duration: 200,
            curve: Curve.EaseInOut
          })
          
          Text("我的")
            .fontSize(12)
            .fontColor(this.currentIndex == 2 ? "#4CAF50" : "#999999")
            .fontWeight(this.currentIndex == 2 ? FontWeight.Medium : FontWeight.Normal)
            .margin({ top: 2 })
            .animation({
              duration: 200,
              curve: Curve.EaseInOut
            })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.currentIndex = 2
          this.tabController.changeIndex(2)
        })
      }
      .width('100%')
      .height(70)
      .backdropBlur(20)
      .backgroundColor('rgba(255, 255, 255, 0.8)')
      .justifyContent(FlexAlign.SpaceAround)
      .alignItems(VerticalAlign.Center)
      .padding({ bottom: 10 })
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    }
    .width('100%')
    .height('100%')
  }
}