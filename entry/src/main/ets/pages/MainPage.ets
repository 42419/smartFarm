import { MyPage } from '../modelView/MyPage';
import { AISpeakPage } from '../modelView/AispeakPage'
import { TotalPage } from '../modelView/TotalPage';
import { HomePage } from '../modelView/HomePage';
import { SmartFarm } from '../model/SmartFarm';
import { http, webSocket } from '@kit.NetworkKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { promptAction } from '@kit.ArkUI';
import { CommonConstants } from '../common/CommonConstants';
import { ListPage } from '../modelView/ListPage';
import { AutoControlManager } from '../common/AutoControlManager';

// 设备属性接口 - 定义从WebSocket接收到的数据结构
interface DeviceProperties {
  illumination?: string;
  temperature?: string;
  humidity?: string;
  motorStatus?: string;
  lightStatus?: string;
  alarmLightState?: string;
  irrigationStatus?: string;
}

@Entry
@Component
struct MainPage {
  // 当前的索引值
  @State currentIndex: number = 0
  tabController: TabsController = new TabsController()
  // 加载状态
  @State isLoading: boolean = true
  @State loadingText: string = "正在初始化智能农场系统..."

  // 根据索引获取对应的图标资源
  getIconResource(index: number): Resource {
    switch (index) {
      case 0:
        return this.currentIndex == 0 ? $r('app.media.home_fill') : $r('app.media.home')
      case 1:
        return this.currentIndex == 1 ? $r('app.media.table_fill') : $r('app.media.table')
      case 2:
        return this.currentIndex == 2 ? $r('app.media.AI_fill') : $r('app.media.AI')
      case 3:
        return this.currentIndex == 3 ? $r('app.media.leaf_fill') : $r('app.media.leaf')
      case 4:
        return this.currentIndex == 4 ? $r('app.media.mine_fill') : $r('app.media.mine')
      default:
        return $r('app.media.home')
    }
  }

  // 自定义函数组件,传递3个参数，分别为：页签文字、当前的索引，图标
  @Builder
  TabBuilder(title: string, index: number, image: Resource) {
    Column({ space: 0 }) {
      // 图标容器 - 米家风格：加粗、厚重感
      Column() {
        Image(this.getIconResource(index))
          .width(26)
          .height(26)
          .animation({
            duration: 250,
            curve: Curve.EaseInOut
          })
      }
      .width(48)
      .height(48)
      .justifyContent(FlexAlign.Center)
      .borderRadius(24)
      .backgroundColor(Color.Transparent)
      .animation({
        duration: 250,
        curve: Curve.EaseInOut
      })

      // 文字 - 简化文字，符合米家简洁风格
      Text(title === "数据统计" ? "数据" : title)
        .fontSize(13)
        .fontColor(this.currentIndex == index ? "#000000" : "#8E8E93")
        .fontWeight(this.currentIndex == index ? FontWeight.Medium : FontWeight.Normal)
        .margin({ top: 0 })
        .animation({
          duration: 250,
          curve: Curve.EaseInOut
        })
    }
    .padding({ top: 8, bottom: 8 })
    .onClick(() => {
      this.currentIndex = index
      // 通过TabsController的changeIndex方法来实现跳转至指定索引值对应的TabContent内容
      this.tabController.changeIndex(index)
    })
  }

  @Provide smartFarm: SmartFarm = new SmartFarm();
  ws: webSocket.WebSocket = webSocket.createWebSocket();

  aboutToAppear(): void {
    // 确保smartFarm有默认值，然后存储到AppStorage
    if (!this.smartFarm) {
      this.smartFarm = new SmartFarm("--", "--", "--", "--", "OFF", "OFF", "OFF", "OFF");
    }
    AppStorage.setOrCreate("smartFarm", this.smartFarm);
    console.log('MainPage: smartFarm已存储到AppStorage');
    this.getDeviceMessage();
    this.getToken();
  }

  getDeviceMessage() {
    // let defaultIpAddress = "ws://192.168.0.178:8083/";
    let defaultIpAddress = "ws://192.168.31.110:8083/";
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
        const properties: DeviceProperties = data.data[0].properties;

        // 安全地创建新的SmartFarm实例，保留本地控制状态
        if (properties) {
          // 获取当前的本地控制状态
          const currentSmartFarm = AppStorage.get("smartFarm") as SmartFarm;

          // 更新传感器数据和设备状态（同步硬件状态）
          if (currentSmartFarm) {
            // 更新传感器数据
            currentSmartFarm.illumination = properties.illumination;
            currentSmartFarm.temperature = properties.temperature;
            currentSmartFarm.airHumidity = properties.humidity;
            // 计算土壤湿度
            currentSmartFarm.updateSoilHumidity();
            // 同步硬件设备状态（从硬件获取的最新状态）
            if (properties.motorStatus !== undefined && properties.motorStatus !== null) {
              currentSmartFarm.motorStatus = properties.motorStatus;
            }
            if (properties.lightStatus !== undefined && properties.lightStatus !== null) {
              currentSmartFarm.lightStatus = properties.lightStatus;
            }
            currentSmartFarm.alarmLightState = properties.alarmLightState

            this.smartFarm = currentSmartFarm;
          } else {
            // 如果没有当前状态，创建新的（首次加载）
            this.smartFarm = new SmartFarm(
              properties.illumination,
              properties.temperature,
              properties.humidity, // airHumidity
              undefined, // soilHumidity will be calculated
              properties.motorStatus,
              properties.lightStatus,
              properties.alarmLightState,
              properties.irrigationStatus
            );
            // 计算土壤湿度
            this.smartFarm.updateSoilHumidity();
          }

          // 更新AppStorage中的smartFarm数据
          AppStorage.set("smartFarm", this.smartFarm);
          console.log(`WebSocket更新: 同步硬件状态 - 风扇:${this.smartFarm.motorStatus}, 照明:${this.smartFarm.lightStatus}`);

          // 触发立即自动控制检查，提高响应速度
          const autoControlManager = AutoControlManager.getInstance();
          autoControlManager.triggerImmediateCheck();
        }
        console.log("wsConnectServer 设备属性:", this.smartFarm);
        console.log("wsConnectServer 设备属性:", this.smartFarm.lightStatus == "ON")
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

        // 设置token给自动控制管理器
        const autoControlManager = AutoControlManager.getInstance();
        autoControlManager.setToken(token);
        console.log('MainPage: token已设置给自动控制管理器');

        // 启动全局自动控制
        autoControlManager.startAutoControl();
        console.log('MainPage: 全局自动控制已启动');

        // 隐藏加载状态
        this.isLoading = false;
      } else {
        promptAction.showToast({ message: "获取权限失败" })
      }
    }).catch((err: Object) => {
      console.info("httpRequest err:" + JSON.stringify(err));
      promptAction.showToast({ message: "获取失败" })
    })
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      // 主内容区域
      Column() {
        // 主要内容区域
        Tabs({ barPosition: BarPosition.End, controller: this.tabController }) {
          TabContent() {
            HomePage()
          }.backgroundColor("#f1f3f5")

          TabContent() {
            TotalPage()
          }.backgroundColor("#f1f3f5")

          TabContent() {
            AISpeakPage()
          }.backgroundColor("#f1f3f5")

          TabContent() {
            ListPage()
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

        // 自定义底部导航栏 - 米家风格设计
        Row() {
          // 首页
          Column({ space: 0 }) {
            Column() {
              Image(this.currentIndex == 0 ? $r('app.media.home_fill') : $r('app.media.home'))
                .width(26)
                .height(26)
                .animation({
                  duration: 250,
                  curve: Curve.EaseInOut
                })
            }
            .width(48)
            .height(48)
            .justifyContent(FlexAlign.Center)
            .borderRadius(24)
            .backgroundColor(Color.Transparent)
            .animation({
              duration: 250,
              curve: Curve.EaseInOut
            })

            Text("首页")
              .fontSize(13)
              .fontColor(this.currentIndex == 0 ? "#000000" : "#8E8E93")
              .fontWeight(this.currentIndex == 0 ? FontWeight.Medium : FontWeight.Normal)
              .margin({ top: 0 })
              .animation({
                duration: 250,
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
          Column({ space: 0 }) {
            Column() {
              Image(this.currentIndex == 1 ? $r('app.media.table_fill') : $r('app.media.table'))
                .width(26)
                .height(26)
                .animation({
                  duration: 250,
                  curve: Curve.EaseInOut
                })
            }
            .width(48)
            .height(48)
            .justifyContent(FlexAlign.Center)
            .borderRadius(24)
            .backgroundColor(Color.Transparent)
            .animation({
              duration: 250,
              curve: Curve.EaseInOut
            })

            Text("数据")
              .fontSize(13)
              .fontColor(this.currentIndex == 1 ? "#000000" : "#8E8E93")
              .fontWeight(this.currentIndex == 1 ? FontWeight.Medium : FontWeight.Normal)
              .margin({ top: 0 })
              .animation({
                duration: 250,
                curve: Curve.EaseInOut
              })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.currentIndex = 1
            this.tabController.changeIndex(1)
          })

          // AI
          Column({ space: 0 }) {
            Column() {
              Image(this.currentIndex == 2 ? $r('app.media.AI_fill') : $r('app.media.AI'))
                .width(50)
                .height(50)
                .animation({
                  duration: 250,
                  curve: Curve.EaseInOut
                })
            }
            .width(48)
            .height(48)
            .justifyContent(FlexAlign.Center)
            .borderRadius(24)
            .backgroundColor(Color.Transparent)
            .animation({
              duration: 250,
              curve: Curve.EaseInOut
            })

            Text("AI助手")
              .fontSize(13)
              .fontColor(this.currentIndex == 2 ? "#000000" : "#8E8E93")
              .fontWeight(this.currentIndex == 2 ? FontWeight.Medium : FontWeight.Normal)
              .margin({ top: 0 })
              .animation({
                duration: 250,
                curve: Curve.EaseInOut
              })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.currentIndex = 2
            this.tabController.changeIndex(2)
          })

          // 作物
          Column({ space: 0 }) {
            Column() {
              Image(this.currentIndex == 3 ? $r('app.media.leaf_fill') : $r('app.media.leaf'))
                .width(33)
                .height(33)
                .animation({
                  duration: 250,
                  curve: Curve.EaseInOut
                })
            }
            .width(48)
            .height(48)
            .justifyContent(FlexAlign.Center)
            .borderRadius(24)
            .backgroundColor(Color.Transparent)
            .animation({
              duration: 250,
              curve: Curve.EaseInOut
            })

            Text("作物")
              .fontSize(13)
              .fontColor(this.currentIndex == 3 ? "#000000" : "#8E8E93")
              .fontWeight(this.currentIndex == 3 ? FontWeight.Medium : FontWeight.Normal)
              .margin({ top: 0 })
              .animation({
                duration: 250,
                curve: Curve.EaseInOut
              })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.currentIndex = 3
            this.tabController.changeIndex(3)
          })

          // 我的
          Column({ space: 0 }) {
            Column() {
              Image(this.currentIndex == 4 ? $r('app.media.mine_fill') : $r('app.media.mine'))
                .width(26)
                .height(26)
                .animation({
                  duration: 250,
                  curve: Curve.EaseInOut
                })
            }
            .width(48)
            .height(48)
            .justifyContent(FlexAlign.Center)
            .borderRadius(24)
            .backgroundColor(Color.Transparent)
            .animation({
              duration: 250,
              curve: Curve.EaseInOut
            })

            Text("我的")
              .fontSize(13)
              .fontColor(this.currentIndex == 4 ? "#000000" : "#8E8E93")
              .fontWeight(this.currentIndex == 4 ? FontWeight.Medium : FontWeight.Normal)
              .margin({ top: 0 })
              .animation({
                duration: 250,
                curve: Curve.EaseInOut
              })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.currentIndex = 4
            this.tabController.changeIndex(4)
          })
        }
        .width('100%')
        .height(80)
        .backdropBlur(30)
        .backgroundColor('rgba(250, 250, 250, 0.95)')
        .border({ width: { top: 0.5 }, color: 'rgba(0, 0, 0, 0.05)' })
        .justifyContent(FlexAlign.SpaceAround)
        .alignItems(VerticalAlign.Center)
        .padding({ bottom: 8, top: 8 })
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      }

      // 加载动画遮罩
      if (this.isLoading) {
        Column() {
          // 半透明背景
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(255, 255, 255, 0.95)')
            .backdropBlur(10)

          // 加载内容
          Column({ space: 24 }) {
            // 转圈动画
            LoadingProgress()
              .width(60)
              .height(60)
              .color('#4CAF50')

            // 加载文字
            Text(this.loadingText)
              .fontSize(16)
              .fontColor('#666666')
              .fontWeight(FontWeight.Medium)

            // 副标题
            Text("正在连接智能设备并启动自动控制...")
              .fontSize(14)
              .fontColor('#999999')
              .textAlign(TextAlign.Center)
              .maxLines(2)
              .margin({ left: 40, right: 40 })
          }
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .layoutWeight(1)
        }
        .width('100%')
        .height('100%')
        .animation({
          duration: 300,
          curve: Curve.EaseInOut
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}
