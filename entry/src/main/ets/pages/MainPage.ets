import { MyPage } from '../modelView/MyPage';
import { AISpeakPage } from '../modelView/AispeakPage'
import { HomePage } from '../modelView/HomePage';
import { SmartFarm } from '../model/SmartFarm';
import { promptAction } from '@kit.ArkUI';
import { CommonConstants } from '../common/CommonConstants';
import { ListPage } from '../modelView/ListPage';
import { AutoControlManager } from '../common/AutoControlManager';
import { MqttService } from '../common/MqttService';

interface DeviceProperties {
  illumination?: string;
  temperature?: string;
  humidity?: string;
  motorStatus?: string;
  lightStatus?: string;
  alarmLightState?: string;
  irrigationStatus?: string;
  autoStatus?: string;
}

@Entry
@Component
struct MainPage {
  @State currentIndex: number = 0
  tabController: TabsController = new TabsController()

  @Provide smartFarm: SmartFarm = new SmartFarm();
  private mqtt: MqttService = MqttService.getInstance();

  aboutToAppear(): void {
    if (!this.smartFarm) {
      this.smartFarm = new SmartFarm("--", "--", "--", "--", "OFF", "OFF", "OFF", "OFF");
    }
    AppStorage.setOrCreate("smartFarm", this.smartFarm);
    console.log('MainPage: smartFarm已存储到AppStorage');

    this.mqtt.setOnMessage((topic: string, payload: string) => {
      this.onMqttMessage(topic, payload);
    });
    this.mqtt.setOnStatus((connected: boolean) => {
      this.onMqttStatus(connected);
    });
    this.mqtt.connect();

    // 给AutoControlManager设置MQTT引用
    const autoControlManager = AutoControlManager.getInstance();
    autoControlManager.setMqttService(this.mqtt);
    // 默认不启动，由用户手动开关控制
  }

  onMqttMessage(topic: string, payload: string): void {
    console.log(`[EMQX] 收到消息 topic=${topic}: ${payload}`);

    try {
      const data = JSON.parse(payload) as Record<string, string>;

      if (topic === CommonConstants.TOPIC_REPORT) {
        this.handleReport(data);
      } else if (topic === CommonConstants.TOPIC_STATUS) {
        this.handleStatus(data);
      }
    } catch (e) {
      console.error('[EMQX] JSON解析失败:', JSON.stringify(e));
    }
  }

  handleReport(data: Record<string, string>): void {
    const currentSmartFarm = AppStorage.get("smartFarm") as SmartFarm;

    if (currentSmartFarm) {
      if (data['illumination'] !== undefined) currentSmartFarm.illumination = data['illumination'];
      if (data['temperature'] !== undefined) currentSmartFarm.temperature = data['temperature'];
      if (data['humidity'] !== undefined) currentSmartFarm.airHumidity = data['humidity'];
      currentSmartFarm.updateSoilHumidity();

      if (data['motorStatus'] !== undefined) currentSmartFarm.motorStatus = data['motorStatus'];
      if (data['lightStatus'] !== undefined) currentSmartFarm.lightStatus = data['lightStatus'];
      if (data['alarmLightState'] !== undefined) currentSmartFarm.alarmLightState = data['alarmLightState'];

      this.smartFarm = currentSmartFarm;
    } else {
      this.smartFarm = new SmartFarm(
        data['illumination'],
        data['temperature'],
        data['humidity'],
        undefined,
        data['motorStatus'],
        data['lightStatus'],
        data['alarmLightState'],
        data['irrigationStatus']
      );
      this.smartFarm.updateSoilHumidity();
    }

    AppStorage.set("smartFarm", this.smartFarm);
    console.log(`[EMQX] 设备状态更新 - 风扇:${this.smartFarm.motorStatus}, 照明:${this.smartFarm.lightStatus}`);

    AutoControlManager.getInstance().triggerImmediateCheck();
  }

  handleStatus(data: Record<string, string>): void {
    if (data['status'] === 'online') {
      console.log('[EMQX] 设备上线');
      promptAction.showToast({ message: '设备已上线' });
    } else if (data['status'] === 'offline') {
      console.log('[EMQX] 设备离线');
      promptAction.showToast({ message: '设备已离线' });
    }
  }

  onMqttStatus(connected: boolean): void {
    if (connected) {
      console.log('[EMQX] MQTT已连接');
    } else {
      console.log('[EMQX] MQTT已断开');
    }
  }

  aboutToDisappear(): void {
    this.mqtt.disconnect();
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        Tabs({ barPosition: BarPosition.End, controller: this.tabController }) {
          TabContent() {
            HomePage()
          }.backgroundColor($r('app.color.page_background'))

          TabContent() {
            ListPage()
          }.backgroundColor($r('app.color.page_background'))

          TabContent() {
            MyPage()
          }.backgroundColor($r('app.color.page_background'))
        }
        .onChange((index) => {
          this.currentIndex = index
        })
        .barHeight(0)
        .barMode(BarMode.Fixed)
        .barBackgroundColor(Color.Transparent)
        .backgroundColor($r('app.color.page_background'))
        .divider({
          strokeWidth: 0,
          color: 'transparent',
          startMargin: 0,
          endMargin: 0
        })
        .animationDuration(300)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
        .layoutWeight(1)

        Row() {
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
              .fontColor(this.currentIndex == 0 ? $r('app.color.text_primary') : $r('app.color.text_gray'))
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

          Column({ space: 0 }) {
            Column() {
              Image(this.currentIndex == 1 ? $r('app.media.leaf_fill') : $r('app.media.leaf'))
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
              .fontColor(this.currentIndex == 1 ? $r('app.color.text_primary') : $r('app.color.text_gray'))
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

          Column({ space: 0 }) {
            Column() {
              Image(this.currentIndex == 2 ? $r('app.media.mine_fill') : $r('app.media.mine'))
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
              .fontColor(this.currentIndex == 2 ? $r('app.color.text_primary') : $r('app.color.text_gray'))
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
        }
        .width('100%')
        .height(60)
        .backgroundColor(Color.White)
        .shadow({ radius: 8, color: 'rgba(0,0,0,0.04)', offsetY: -2 })
        .justifyContent(FlexAlign.SpaceAround)
        .alignItems(VerticalAlign.Center)
        .padding({ bottom: 8, top: 4 })
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      }
    }
    .width('100%')
    .height('100%')
  }
}