import { SmartFarm } from "../model/SmartFarm";
import { promptAction } from "@kit.ArkUI";
import { CommonConstants } from "../common/CommonConstants";
import { http } from "@kit.NetworkKit";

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
@Component
export struct ModernControlPanel {
  @Prop isVisible: boolean;
  @Prop @Watch('onSmartFarmChange') smartFarm: SmartFarm;
  @StorageLink("token") token: string = "";
  onFanToggle: () => void = () => {
  };
  @State controlItems: Array<ControlItem> = [];
  @State systemStatus: string = 'normal';
  // 自动控制相关状态
  @State autoControlEnabled: boolean = true; // 默认启动自动控制
  @State autoControlInterval: number = -1;
  @State manualControlTimer: number = -1; // 手动控制恢复定时器

  aboutToAppear() {
    this.initializeControlItems();
    this.updateSystemStatus();
    this.startAutoControl();
  }

  aboutToDisappear() {
    this.stopAutoControl();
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

    // 手动控制时，暂时退出自动控制，5分钟后恢复
    this.handleManualControl();
  }

  // 处理手动控制：退出自动控制，5分钟后恢复
  private handleManualControl(): void {
    // 如果当前是自动控制状态，则暂时关闭
    if (this.autoControlEnabled) {
      this.autoControlEnabled = false;
      this.stopAutoControl();

      // 清除之前的恢复定时器
      if (this.manualControlTimer !== -1) {
        clearTimeout(this.manualControlTimer);
        this.manualControlTimer = -1;
      }

      // 设置5分钟后恢复自动控制
      this.manualControlTimer = setTimeout(() => {
        this.autoControlEnabled = true;
        this.startAutoControl();
        this.manualControlTimer = -1;

        // 显示恢复提示
        promptAction.showToast({
          message: '已恢复自动控制模式'
        });
        console.log('自动控制已恢复');
      }, 300000); // 5分钟 = 300000毫秒

      // 显示手动控制提示
      promptAction.showToast({
        message: '已切换到手动控制，5分钟后自动恢复'
      });
      console.log('手动控制激活，5分钟后恢复自动控制');
    }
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

    // 如果启用了自动控制，检查环境参数并自动控制设备
    if (this.autoControlEnabled) {
      this.checkAutoControl();
    }
  }

  // 开始自动控制
  private startAutoControl(): void {
    if (this.autoControlEnabled && this.autoControlInterval === -1) {
      // 每30秒检查一次环境参数并自动控制
      this.autoControlInterval = setInterval(() => {
        this.checkAutoControl();
      }, 30000);
      console.log('自动控制已启动');
    }
  }

  // 停止自动控制
  private stopAutoControl(): void {
    if (this.autoControlInterval !== -1) {
      clearInterval(this.autoControlInterval);
      this.autoControlInterval = -1;
      console.log('自动控制已停止');
    }
  }

  // 检查并执行自动控制
  private checkAutoControl(): void {
    if (!this.smartFarm || !this.autoControlEnabled) {
      return;
    }

    const thresholds = CropThresholdsData.GENERAL;

    // 获取当前环境参数
    const temperature = parseFloat(this.smartFarm.temperature || '0');
    const humidity = parseFloat(this.smartFarm.humidity || '0');
    const illumination = parseFloat(this.smartFarm.illumination || '0');

    console.log(`自动控制检查 - 温度: ${temperature}°C, 湿度: ${humidity}%, 光照: ${illumination}lux`);

    let controlActions: Map<string, {command: string, status: string, device: string, reason: string}> = new Map();

    // 温度控制逻辑（优先级：温度 > 湿度）
    if (temperature < thresholds.temperatureMin) {
      // 温度过低，需要保温 - 关闭风扇
      if (this.smartFarm.motorStatus !== 'OFF') {
        controlActions.set('fan', {
          command: 'motor_control',
          status: 'OFF',
          device: 'fan',
          reason: '温度过低，关闭风扇保温'
        });
      }
    } else if (temperature > thresholds.temperatureMax) {
      // 温度过高，需要降温 - 开启风扇
      if (this.smartFarm.motorStatus !== 'ON') {
        controlActions.set('fan', {
          command: 'motor_control',
          status: 'ON',
          device: 'fan',
          reason: '温度过高，开启风扇降温'
        });
      }
    }

    // 湿度控制逻辑（如果风扇还没被温度控制决定）
    if (humidity < thresholds.humidityMin) {
      // 湿度过低，需要增加湿度 - 开启灌溉系统
      if (this.smartFarm.irrigationStatus !== 'ON') {
        controlActions.set('water', {
          command: 'irrigation_control',
          status: 'ON',
          device: 'water',
          reason: '湿度过低，开启灌溉系统'
        });
      }
    } else if (humidity > thresholds.humidityMax && !controlActions.has('fan')) {
      // 湿度过高，需要通风 - 开启风扇（仅当风扇未被温度控制决定）
      if (this.smartFarm.motorStatus !== 'ON') {
        controlActions.set('fan', {
          command: 'motor_control',
          status: 'ON',
          device: 'fan',
          reason: '湿度过高，开启风扇通风'
        });
      }
    }

    // 光照控制逻辑
    if (illumination < thresholds.illuminationMin) {
      // 光照不足，需要补充光照 - 开启照明
      if (this.smartFarm.lightStatus !== 'ON') {
        controlActions.set('light', {
          command: 'light_control',
          status: 'ON',
          device: 'light',
          reason: '光照不足，开启照明系统'
        });
      }
    } else if (illumination >= thresholds.illuminationMin * 1.2) {
      // 光照充足，可以关闭照明
      if (this.smartFarm.lightStatus !== 'OFF') {
        controlActions.set('light', {
          command: 'light_control',
          status: 'OFF',
          device: 'light',
          reason: '光照充足，关闭照明系统'
        });
      }
    }

    // 执行控制动作
    controlActions.forEach(action => {
      console.log(`${action.reason}`);
      this.executeAutoControl(action.command, action.status, action.device);
    });
  }

  // 执行自动控制动作
  private executeAutoControl(command: string, status: string, device: string): void {
    if (command === 'irrigation_control') {
      // 灌溉系统本地控制
      this.smartFarm.irrigationStatus = status;
      const waterItem = this.controlItems.find(item => item.id === 'water');
      if (waterItem) {
        waterItem.isActive = status === 'ON';
        waterItem.status = status === 'ON' ? '灌溉中' : '已关闭';
      }
      AppStorage.set("smartFarm", this.smartFarm);
    } else {
      // 其他设备通过网络控制
      this.autoControlDevice(command, status, device);
    }
  }

  // 自动控制设备（不显示提示信息）
  private autoControlDevice(commandName: string, switchName: string, itemId: string): void {
    const httpRequest = http.createHttp();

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
          command_name: commandName,
          paras: {
            switch: switchName
          }
        }
      }
    )
      .then((data) => {
        if (!data.result) {
          return;
        }

        let response: DeviceControlResponse;
        try {
          response = JSON.parse(data.result as string) as DeviceControlResponse;
        } catch (e) {
          return;
        }

        if (response.command_id != null) {
          // 控制成功，更新状态
          if (commandName === "light_control") {
            this.smartFarm.lightStatus = switchName;
            const item = this.controlItems.find(i => i.id === 'light');
            if (item) {
              item.isActive = switchName === 'ON';
              item.status = item.isActive ? '已开启' : '已关闭';
            }
          } else if (commandName === "motor_control") {
            this.smartFarm.motorStatus = switchName;
            const item = this.controlItems.find(i => i.id === 'fan');
            if (item) {
              item.isActive = switchName === 'ON';
              item.status = item.isActive ? '运行中' : '待机中';
            }
          }
          AppStorage.set("smartFarm", this.smartFarm);
        }
      })
      .catch((err: Error) => {
        console.error("自动控制设备失败:", JSON.stringify(err));
      })
      .finally(() => {
        httpRequest.destroy();
      });
  }

  // 切换自动控制
  private toggleAutoControl(): void {
    this.autoControlEnabled = !this.autoControlEnabled;
    if (this.autoControlEnabled) {
      this.startAutoControl();
      promptAction.showToast({
        message: '已开启自动控制'
      });
    } else {
      this.stopAutoControl();
      promptAction.showToast({
        message: '已关闭自动控制'
      });
    }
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
