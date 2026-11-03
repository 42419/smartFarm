import { SmartFarm } from "../model/SmartFarm";
import { promptAction } from "@kit.ArkUI";
import { MqttService } from "../common/MqttService";
import { AutoControlManager } from "../common/AutoControlManager";

// 作物生长阈值配置
interface CropThresholds {
  temperatureMin: number; // 最低适宜温度
  temperatureMax: number; // 最高适宜温度
  humidityMin: number; // 最低适宜湿度
  humidityMax: number; // 最高适宜湿度
  illuminationMin: number; // 最低适宜光照强度
}

// 通用作物生长阈值（黄瓜和茄子的中间值）
class CropThresholdsData {
  static readonly GENERAL: CropThresholds = {
    temperatureMin: 12.5, // (10+15)/2
    temperatureMax: 28, // 调整为更合理的上限温度
    humidityMin: 65, // (60+70)/2
    humidityMax: 82.5, // (85+80)/2
    illuminationMin: 1500
  };
}

@Observed
class ControlItem {
  id: string;
  title: string;
  icon: Resource;
  activeIcon?: Resource;
  isActive: boolean;
  status: string;
  color: string;
  action: () => void;

  constructor(
    id: string,
    title: string,
    icon: Resource,
    activeIcon: Resource | undefined,
    isActive: boolean,
    status: string,
    color: string,
    action: () => void
  ) {
    this.id = id;
    this.title = title;
    this.icon = icon;
    this.activeIcon = activeIcon;
    this.isActive = isActive;
    this.status = status;
    this.color = color;
    this.action = action;
  }
}

// 模块化控制按钮组件
@Component
struct ModernControlButton {
  @ObjectLink item: ControlItem;
  @State isPressed: boolean = false;

  build() {
    Row({ space: 14 }) {
      // 图标容器
      Stack({ alignContent: Alignment.Center }) {
        Circle()
          .width(60)
          .height(60)
          .fill(
            this.isPressed
              ? this.item.color + '33'
              : this.item.isActive
              ? this.item.id === 'light'
                ? '#FFD700'
                : this.item.id === 'fan'
                  ? '#4CAF50'
                  : this.item.id === 'water'
                    ? '#2196F3'
                    : 'rgba(255, 255, 255, 0.05)'
              : 'rgba(255, 255, 255, 0.05)'
          )
          .stroke('rgba(255, 255, 255, 0.2)')
          .strokeWidth(2)
          .animation({
            duration: 250,
            curve: Curve.EaseInOut
          });

        Image(this.item.isActive && this.item.activeIcon ? this.item.activeIcon : this.item.icon)
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .renderMode(ImageRenderMode.Template)
          .fillColor(this.item.isActive ? this.item.color : '#FFFFFF')
          .opacity(1)
          .animation({
            duration: 200,
            curve: Curve.EaseInOut
          });
      }
      .width(60)
      .height(60);

      // 文本信息
      Column({ space: 4 }) {
        Text(this.item.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .opacity(this.item.isActive ? 1 : 0.8);

        Row({ space: 6 }) {
          Circle()
            .width(6)
            .height(6)
            .fill('rgba(255, 255, 255, 0.3)')
            .animation({
              duration: 300,
              curve: Curve.EaseInOut
            });

          Text(this.item.status)
            .fontSize(13)
            .fontColor('rgba(255, 255, 255, 0.6)')
            .fontWeight(FontWeight.Regular);
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      // 动作箭头
      Text('›')
        .fontSize(20)
        .fontColor('rgba(255, 255, 255, 0.3)')
        .fontWeight(FontWeight.Lighter)
        .animation({
          duration: 200,
          curve: Curve.EaseInOut
        });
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
      this.item.action();
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.isPressed = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.isPressed = false;
      }
    })
    .animation({
      duration: 200,
      curve: Curve.EaseInOut
    })
    .transform({ scale: this.isPressed ? 0.98 : 1 })
    .shadow({
      radius: this.isPressed ? 8 : 0,
      color: this.isPressed ? 'rgba(255, 255, 255, 0.2)' : 'transparent',
      offsetX: 0,
      offsetY: this.isPressed ? 2 : 0
    });
  }
}

// 控制面板头部组件
@Component
struct PanelHeader {
  @Prop title: string;
  @Prop isVisible: boolean;

  build() {
    Row({ space: 12 }) {
      Row()
        .width(4)
        .height(24)
        .linearGradient({
          angle: 90,
          colors: [['#FF6B35', 0.0], ['#F7931E', 1.0]]
        })
        .borderRadius(2);

      Column({ space: 2 }) {
        Text(this.title)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF');

        Text('智能农场设备状态')
          .fontSize(12)
          .fontColor('rgba(255, 255, 255, 0.6)')
          .fontWeight(FontWeight.Regular);
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);
    }
    .width('100%')
    .padding(20);
  }
}

// 现代化控制面板主组件
interface GeneratedTypeLiteralInterface_1 {
  command: string;
  status: string;
  device: string;
  reason: string;
}

@Component
export struct ModernControlPanel {
  @Prop isVisible: boolean;
  @Prop @Watch('onSmartFarmChange') smartFarm: SmartFarm;
  private mqtt: MqttService = MqttService.getInstance();
  onFanToggle: () => void = () => {
  };
  @State controlItems: Array<ControlItem> = [];
  @State systemStatus: string = 'normal';
  @State autoMode: boolean = false;
  @State tempThreshold: number = 30;
  @State humidityThreshold: number = 50;
  @State lightThreshold: number = 500;
  @State autoFan: boolean = true;
  @State autoLight: boolean = true;
  @State autoIrrigation: boolean = true;

  aboutToAppear() {
    this.initializeControlItems();
    this.updateSystemStatus();
    const acm = AutoControlManager.getInstance();
    this.autoMode = acm.enabled;
    this.tempThreshold = acm.tempThreshold;
    this.humidityThreshold = acm.humidityThreshold;
    this.lightThreshold = acm.lightThreshold;
    this.autoFan = acm.autoFan;
    this.autoLight = acm.autoLight;
    this.autoIrrigation = acm.autoIrrigation;
  }

  aboutToDisappear() {
    // ControlPanel不再管理自动控制，由全局AutoControlManager管理
  }

  private initializeControlItems() {
    this.controlItems = [
      new ControlItem(
        'light',
        '智能照明',
        $r('app.media.light'),
        $r('app.media.light'),
        this.smartFarm?.lightStatus === 'ON',
        this.smartFarm?.lightStatus === 'ON' ? '已开启' : '已关闭',
        '#FFFFFFFF',
        (): void => this.toggleControlItem('light')
      ),
      new ControlItem(
        'fan',
        '通风系统',
        $r('app.media.fan'),
        undefined,
        this.smartFarm?.motorStatus === 'ON',
        this.smartFarm?.motorStatus === 'ON' ? '运行中' : '待机中',
        '#FFFFFFFF',
        (): void => {
          this.toggleControlItem('fan');
          this.onFanToggle();
        }
      ),
      new ControlItem(
        'water',
        '灌溉系统',
        $r('app.media.shuidi'),
        undefined,
        this.smartFarm?.irrigationStatus === 'ON',
        this.smartFarm?.irrigationStatus === 'ON' ? '灌溉中' : '已关闭',
        '#FFFFFFFF',
        (): void => this.toggleControlItem('water')
      )
    ];
  }

  // 设备控制请求（通过 MQTT）
  private controlDevice(commonName: string, switchName: string, itemId: string): void {
    console.log(`[EMQX] 发送控制命令: ${commonName} -> ${switchName}`);

    if (!this.mqtt || !this.mqtt.isConnected()) {
      promptAction.showToast({ message: 'MQTT 未连接，无法控制设备' });
      this.rollbackControlItem(itemId, switchName);
      return;
    }

    this.mqtt.sendCommand(commonName, switchName);
    console.info(`[EMQX] 设备 ${itemId} 控制命令已发送`);
  }

  private rollbackControlItem(itemId: string, attemptedSwitch: string): void {
    const revertedStatus = attemptedSwitch === "ON" ? "OFF" : "ON";
    const item = this.controlItems.find(i => i.id === itemId);
    if (!item || !this.smartFarm) {
      return;
    }

    if (itemId === 'light') {
      this.smartFarm.lightStatus = revertedStatus;
      item.isActive = revertedStatus === 'ON';
      item.status = item.isActive ? '已开启' : '已关闭';
    } else if (itemId === 'fan') {
      this.smartFarm.motorStatus = revertedStatus;
      item.isActive = revertedStatus === 'ON';
      item.status = item.isActive ? '运行中' : '待机中';
    }

    AppStorage.set("smartFarm", this.smartFarm);
  }

  private toggleControlItem(id: string): void {
    const item = this.controlItems.find(item => item.id === id);
    if (!item || !this.smartFarm) {
      return;
    }

    console.log(`手动切换${item.title}，当前状态: ${item.status}`);

    let newStatus: string;
    let commandName: string;

    switch (id) {
      case 'light': {
        newStatus = this.smartFarm.lightStatus === 'ON' ? 'OFF' : 'ON';
        this.smartFarm.lightStatus = newStatus; // 更新 smartFarm 状态
        item.isActive = newStatus === 'ON';
        item.status = item.isActive ? '已开启' : '已关闭';
        commandName = "light_control"; // 对应的命令名称
        break;
      }

      case 'fan': {
        newStatus = this.smartFarm.motorStatus === 'ON' ? 'OFF' : 'ON';
        this.smartFarm.motorStatus = newStatus; // 更新 smartFarm 状态
        item.isActive = newStatus === 'ON';
        item.status = item.isActive ? '运行中' : '待机中';
        commandName = "motor_control"; // 更新为正确的命令名称
        break;
      }

      case 'water': {
        newStatus = this.smartFarm.irrigationStatus === 'ON' ? 'OFF' : 'ON';
        this.smartFarm.irrigationStatus = newStatus; // 更新 smartFarm 状态
        item.isActive = newStatus === 'ON';
        item.status = item.isActive ? '灌溉中' : '已关闭';
        commandName = ""; // 无需发送请求
        break;
      }

      default:
        return; // 如果 id 不匹配，什么也不做
    }

    AppStorage.set("smartFarm", this.smartFarm);

    // 打印命令名称，确保它在开关状态下是正确的
    if (commandName) {
      console.log(`发送控制命令: ${commandName}, 状态: ${newStatus}`);
      this.controlDevice(commandName, newStatus, id);
    }
    console.log(`${item.title} ${item.status}`);
  }

  private updateSystemStatus() {
    const activeCount = this.controlItems.filter(item => item.isActive).length;
    this.systemStatus = activeCount > 0 ? 'normal' : 'normal'; // 可扩展为 warning/error
  }

  onSmartFarmChange() {
    // 同步硬件状态更新到控制项UI（仅同步有硬件对应的设备）
    if (!this.smartFarm) {
      return;
    }

    // 同步照明状态
    const lightItem = this.controlItems.find(item => item.id === 'light');
    if (lightItem) {
      const isActive = this.smartFarm.lightStatus === 'ON';
      if (lightItem.isActive !== isActive) {
        lightItem.isActive = isActive;
        lightItem.status = isActive ? '已开启' : '已关闭';
      }
    }

    // 同步风扇状态
    const fanItem = this.controlItems.find(item => item.id === 'fan');
    if (fanItem) {
      const isActive = this.smartFarm.motorStatus === 'ON';
      if (fanItem.isActive !== isActive) {
        fanItem.isActive = isActive;
        fanItem.status = fanItem.isActive ? '运行中' : '待机中';
      }
    }

    // 同步灌溉系统状态
    const waterItem = this.controlItems.find(item => item.id === 'water');
    if (waterItem) {
      const isActive = this.smartFarm.irrigationStatus === 'ON';
      if (waterItem.isActive !== isActive) {
        waterItem.isActive = isActive;
        waterItem.status = waterItem.isActive ? '灌溉中' : '已关闭';
      }
    }

    // 更新系统状态
    this.updateSystemStatus();
  }

  build() {
    Scroll() {
      Column({ space: 0 }) {
        PanelHeader({
          title: '状态面板',
          isVisible: this.isVisible
        });

        // 自动/手动控制开关
        Row({ space: 10 }) {
          Column({ space: 2 }) {
            Text('自动控制')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.autoMode ? '#4CAF50' : 'rgba(255,255,255,0.5)');
            Text(this.autoMode ? '根据环境数据自动调节' : '需手动控制设备')
              .fontSize(10)
              .fontColor('rgba(255,255,255,0.4)');
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1);

          Toggle({ type: ToggleType.Switch, isOn: this.autoMode })
            .onChange((isOn: boolean) => {
              this.autoMode = isOn;
              const acm = AutoControlManager.getInstance();
              if (isOn) {
                acm.start();
              } else {
                acm.stop();
              }
            })
            .selectedColor('#4CAF50')
            .switchPointColor('#FFFFFF');
        }
        .width('100%')
        .padding({ left: 20, right: 20 })
        .margin({ bottom: 12 })

        // 阈值调节（仅在自动模式开启时显示）
        if (this.autoMode) {
          Column({ space: 10 }) {
            // 温度阈值
            Column({ space: 6 }) {
              Row({ space: 8 }) {
                Text('温度阈值').fontSize(12).fontWeight(FontWeight.Medium)
                  .fontColor(this.autoFan ? 'rgba(255,255,255,0.9)' : 'rgba(255,255,255,0.3)');
                Blank();
                Text(this.tempThreshold.toFixed(0) + ' ℃').fontSize(12).fontWeight(FontWeight.Bold)
                  .fontColor(this.autoFan ? '#4CAF50' : 'rgba(255,255,255,0.3)');
                Toggle({ type: ToggleType.Switch, isOn: this.autoFan })
                  .onChange((isOn: boolean) => {
                    this.autoFan = isOn;
                    AutoControlManager.getInstance().autoFan = isOn;
                  })
                  .selectedColor('#4CAF50').switchPointColor('#FFFFFF').height(20);
              }.width('100%');
              Text('高于阈值自动开启通风').fontSize(10).fontColor('rgba(255,255,255,0.35)').width('100%');
              Slider({ value: this.tempThreshold, min: 15, max: 45, step: 2, style: SliderStyle.InSet })
                .enabled(this.autoFan)
                .trackColor(this.autoFan ? '#4CAF50' : 'rgba(255,255,255,0.1)')
                .selectedColor('#4CAF50').blockColor('#FFFFFF')
                .onChange((val: number) => {
                  this.tempThreshold = val;
                  AutoControlManager.getInstance().tempThreshold = val;
                })
                .width('100%');
            }
            .width('100%').padding({ top: 8, bottom: 4, left: 12, right: 12 })
            .borderRadius(8).backgroundColor('rgba(255,255,255,0.04)');

            // 湿度阈值
            Column({ space: 6 }) {
              Row({ space: 8 }) {
                Text('湿度阈值').fontSize(12).fontWeight(FontWeight.Medium)
                  .fontColor(this.autoIrrigation ? 'rgba(255,255,255,0.9)' : 'rgba(255,255,255,0.3)');
                Blank();
                Text(this.humidityThreshold.toFixed(0) + ' %').fontSize(12).fontWeight(FontWeight.Bold)
                  .fontColor(this.autoIrrigation ? '#4CAF50' : 'rgba(255,255,255,0.3)');
                Toggle({ type: ToggleType.Switch, isOn: this.autoIrrigation })
                  .onChange((isOn: boolean) => {
                    this.autoIrrigation = isOn;
                    AutoControlManager.getInstance().autoIrrigation = isOn;
                  })
                  .selectedColor('#4CAF50').switchPointColor('#FFFFFF').height(20);
              }.width('100%');
              Text('低于阈值自动开启灌溉').fontSize(10).fontColor('rgba(255,255,255,0.35)').width('100%');
              Slider({ value: this.humidityThreshold, min: 20, max: 90, step: 2, style: SliderStyle.InSet })
                .enabled(this.autoIrrigation)
                .trackColor(this.autoIrrigation ? '#4CAF50' : 'rgba(255,255,255,0.1)')
                .selectedColor('#4CAF50').blockColor('#FFFFFF')
                .onChange((val: number) => {
                  this.humidityThreshold = val;
                  AutoControlManager.getInstance().humidityThreshold = val;
                })
                .width('100%');
            }
            .width('100%').padding({ top: 8, bottom: 4, left: 12, right: 12 })
            .borderRadius(8).backgroundColor('rgba(255,255,255,0.04)');

            // 光照阈值
            Column({ space: 6 }) {
              Row({ space: 8 }) {
                Text('光照阈值').fontSize(12).fontWeight(FontWeight.Medium)
                  .fontColor(this.autoLight ? 'rgba(255,255,255,0.9)' : 'rgba(255,255,255,0.3)');
                Blank();
                Text(this.lightThreshold.toFixed(0) + ' lux').fontSize(12).fontWeight(FontWeight.Bold)
                  .fontColor(this.autoLight ? '#4CAF50' : 'rgba(255,255,255,0.3)');
                Toggle({ type: ToggleType.Switch, isOn: this.autoLight })
                  .onChange((isOn: boolean) => {
                    this.autoLight = isOn;
                    AutoControlManager.getInstance().autoLight = isOn;
                  })
                  .selectedColor('#4CAF50').switchPointColor('#FFFFFF').height(20);
              }.width('100%');
              Text('低于阈值自动开启补光').fontSize(10).fontColor('rgba(255,255,255,0.35)').width('100%');
              Slider({ value: this.lightThreshold, min: 100, max: 2000, step: 10, style: SliderStyle.InSet })
                .enabled(this.autoLight)
                .trackColor(this.autoLight ? '#4CAF50' : 'rgba(255,255,255,0.1)')
                .selectedColor('#4CAF50').blockColor('#FFFFFF')
                .onChange((val: number) => {
                  this.lightThreshold = val;
                  AutoControlManager.getInstance().lightThreshold = val;
                })
                .width('100%');
            }
            .width('100%').padding({ top: 8, bottom: 4, left: 12, right: 12 })
            .borderRadius(8).backgroundColor('rgba(255,255,255,0.04)');
          }
          .width('100%')
          .padding({ left: 20, right: 20, bottom: 6 })
        }

        // 设备控制列表
        List({ space: 12 }) {
          ForEach(this.controlItems, (item: ControlItem, index?: number) => {
            ListItem() {
              ModernControlButton({ item: item });
            }
            .animation({
              duration: 300,
              curve: Curve.EaseInOut,
              delay: index ? index * 50 : 0
            });
          });
        }
        .width('100%')
        .padding({
          left: 20,
          right: 20,
          top: 16,
          bottom: 20
        })
        .scrollBar(BarState.Off);
      }
    }
    .width(320)
    .height(600)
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
      curve: this.isVisible ? Curve.EaseOut : Curve.EaseInOut
    });
  }
}
