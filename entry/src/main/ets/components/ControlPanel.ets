import { SmartFarm } from "../model/SmartFarm";
import { promptAction } from "@kit.ArkUI";
import { CommonConstants } from "../common/CommonConstants";
import { http } from "@kit.NetworkKit";
import { AutoControlManager } from "../common/AutoControlManager";

// 作物生长阈值配置
interface CropThresholds {
  temperatureMin: number;  // 最低适宜温度
  temperatureMax: number;  // 最高适宜温度
  humidityMin: number;     // 最低适宜湿度
  humidityMax: number;     // 最高适宜湿度
  illuminationMin: number; // 最低适宜光照强度
}

// 通用作物生长阈值（黄瓜和茄子的中间值）
class CropThresholdsData {
  static readonly GENERAL: CropThresholds = {
    temperatureMin: 12.5,  // (10+15)/2
    temperatureMax: 28,    // 调整为更合理的上限温度
    humidityMin: 65,       // (60+70)/2
    humidityMax: 82.5,     // (85+80)/2
    illuminationMin: 1500
  };
}

interface DeviceControlResponse {
  command_id?: string;
  error_msg?: string;
}

// 控制项类定义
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
    // ✅ 替换 .stateStyles 为以下两行：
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
  @StorageLink("token") token: string = "";
  onFanToggle: () => void = () => {
  };
  @State controlItems: Array<ControlItem> = [];
  @State systemStatus: string = 'normal';

  aboutToAppear() {
    this.initializeControlItems();
    this.updateSystemStatus();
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

  // 设备控制请求
  private controlDevice(commonName: string, switchName: string, itemId: string): void {
    const httpRequest = http.createHttp();

    // 打印请求的完整参数
    console.log("发送请求参数:", {
      service_id: CommonConstants.service_id,
      command_name: commonName,
      paras: {
        switch: switchName
      }
    });

    httpRequest.request(
      CommonConstants.CONTROL_DEVICE,
      {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'X-Auth-Token': this.token,
          'Instance-Id': CommonConstants.Instance_Id
        },
        connectTimeout: 30000,
        readTimeout: 40000,
        extraData: {
          service_id: CommonConstants.service_id,
          command_name: commonName,
          paras: {
            switch: switchName
          }
        }
      }
    )
      .then((data) => {
        console.info("设备控制成功:", JSON.stringify(data));
        if (!data.result) {
          this.handleControlError(itemId, switchName, "Empty response");
          return;
        }

        let response: DeviceControlResponse;
        try {
          response = JSON.parse(data.result as string) as DeviceControlResponse;
        } catch (e) {
          this.handleControlError(itemId, switchName, "Invalid JSON");
          return;
        }

        if (response.command_id != null) {
          // 控制成功，更新状态为请求的状态
          if (commonName === "light_control") {
            this.smartFarm.lightStatus = switchName;
            const item = this.controlItems.find(i => i.id === 'light');
            if (item) {
              item.isActive = switchName === 'ON';
              item.status = item.isActive ? '已开启' : '已关闭';
            }
          } else if (commonName === "motor_control") {
            this.smartFarm.motorStatus = switchName;
            const item = this.controlItems.find(i => i.id === 'fan');
            if (item) {
              item.isActive = switchName === 'ON';
              item.status = item.isActive ? '运行中' : '待机中';
            }
          }
          AppStorage.set("smartFarm", this.smartFarm);
          console.info(`设备 ${itemId} 控制成功`);
        } else if (response.error_msg != null) {
          promptAction.showToast({
            message: "设备响应失败：" + response.error_msg
          });
          this.rollbackControlItem(itemId, switchName);
        } else {
          this.handleControlError(itemId, switchName, "Unexpected response format");
        }
      })
      .catch((err: Error) => {
        console.error("设备控制失败:", JSON.stringify(err));
        promptAction.showDialog({
          message: "设备连接失败，请检查网络"
        });
        this.rollbackControlItem(itemId, switchName);
      })
      .finally(() => {
        httpRequest.destroy();
      });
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

  private handleControlError(itemId: string, attemptedSwitch: string, reason: string): void {
    promptAction.showToast({
      message: "控制异常：" + reason
    });
    this.rollbackControlItem(itemId, attemptedSwitch);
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

    // 手动控制时，暂时退出全局自动控制，5分钟后恢复
    const autoControlManager = AutoControlManager.getInstance();
    autoControlManager.handleManualControl();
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
        .padding({ left: 20, right: 20, top: 16, bottom: 20 })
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
