import { SmartFarm } from "../model/SmartFarm";
import { http } from "@kit.NetworkKit";
import { CommonConstants } from "./CommonConstants";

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

interface GeneratedTypeLiteralInterface_1 {
  command: string;
  status: string;
  device: string;
  reason: string;
}

// 自动控制管理器 - 单例模式
export class AutoControlManager {
  private static instance: AutoControlManager;
  private autoControlEnabled: boolean = true; // 默认启动自动控制
  private autoControlInterval: number = -1;
  private token: string = "";
  private lastCheckTime: number = 0; // 上次检查时间，用于防抖

  private constructor() {}

  static getInstance(): AutoControlManager {
    if (!AutoControlManager.instance) {
      AutoControlManager.instance = new AutoControlManager();
    }
    return AutoControlManager.instance;
  }

  // 开始自动控制
  startAutoControl(): void {
    if (this.autoControlEnabled && this.autoControlInterval === -1) {
      // 每5秒检查一次环境参数并自动控制，进一步提高响应速度
      this.autoControlInterval = setInterval(() => {
        this.checkAutoControl();
      }, 5000);
      console.log('全局自动控制已启动');
    }
  }

  // 停止自动控制
  stopAutoControl(): void {
    if (this.autoControlInterval !== -1) {
      clearInterval(this.autoControlInterval);
      this.autoControlInterval = -1;
      console.log('全局自动控制已停止');
    }
  }

  // 设置自动控制状态
  setAutoControlEnabled(enabled: boolean): void {
    this.autoControlEnabled = enabled;
    if (enabled) {
      this.startAutoControl();
    } else {
      this.stopAutoControl();
    }
  }

  // 获取自动控制状态
  isAutoControlEnabled(): boolean {
    return this.autoControlEnabled;
  }

  // 设置token
  setToken(token: string): void {
    this.token = token;
  }

  // 立即触发自动控制检查（用于WebSocket数据更新时）
  triggerImmediateCheck(): void {
    if (this.autoControlEnabled && this.token && this.token.trim() !== '') {
      const currentTime = Date.now();
      // 防抖：如果距离上次检查不足2秒，则跳过
      if (currentTime - this.lastCheckTime < 2000) {
        return;
      }
      this.lastCheckTime = currentTime;
      console.log('触发立即自动控制检查');
      this.checkAutoControl();
    }
  }

  // 检查并执行自动控制
  private checkAutoControl(): void {
    if (!this.autoControlEnabled) {
      return;
    }

    const smartFarm = AppStorage.get("smartFarm") as SmartFarm;
    if (!smartFarm) {
      return;
    }

    const thresholds = CropThresholdsData.GENERAL;

    // 获取当前环境参数
    const temperature = parseFloat(smartFarm.temperature || '0');
    const humidity = parseFloat(smartFarm.airHumidity || '0');
    const soilHumidity = parseFloat(smartFarm.soilHumidity || '0');
    const illumination = parseFloat(smartFarm.illumination || '0');

    // 减少日志输出频率，只在有控制动作时输出
    // console.log(`全局自动控制检查 - 温度: ${temperature}°C, 湿度: ${humidity}%, 光照: ${illumination}lux`);

    let controlActions: Map<string, GeneratedTypeLiteralInterface_1> = new Map();

    // 温度控制逻辑（优先级：温度 > 湿度）
    if (temperature < thresholds.temperatureMin) {
      // 温度过低，需要保温 - 关闭风扇
      if (smartFarm.motorStatus !== 'OFF') {
        controlActions.set('fan', {
          command: 'motor_control',
          status: 'OFF',
          device: 'fan',
          reason: '温度过低，关闭风扇保温'
        });
      }
    } else if (temperature > thresholds.temperatureMax) {
      // 温度过高，需要降温 - 开启风扇
      if (smartFarm.motorStatus !== 'ON') {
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
      // 空气湿度过低，需要增加湿度 - 开启灌溉系统
      if (smartFarm.irrigationStatus !== 'ON') {
        controlActions.set('water', {
          command: 'irrigation_control',
          status: 'ON',
          device: 'water',
          reason: '湿度过低，开启灌溉系统'
        });
      }
    } else if (soilHumidity >= thresholds.humidityMin * 1.1) {
      // 土壤湿度恢复正常，关闭灌溉系统
      if (smartFarm.irrigationStatus !== 'OFF') {
        controlActions.set('water', {
          command: 'irrigation_control',
          status: 'OFF',
          device: 'water',
          reason: '土壤湿度已恢复正常，关闭灌溉系统'
        });
      }
    }

    if (humidity > thresholds.humidityMax && !controlActions.has('fan')) {
      // 湿度过高，需要通风 - 开启风扇（仅当风扇未被温度控制决定）
      if (smartFarm.motorStatus !== 'ON') {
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
      if (smartFarm.lightStatus !== 'ON') {
        controlActions.set('light', {
          command: 'light_control',
          status: 'ON',
          device: 'light',
          reason: '光照不足，开启照明系统'
        });
      }
    } else if (illumination >= thresholds.illuminationMin * 1.2) {
      // 光照充足，可以关闭照明
      if (smartFarm.lightStatus !== 'OFF') {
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
    const smartFarm = AppStorage.get("smartFarm") as SmartFarm;
    if (!smartFarm) {
      return;
    }

    if (command === 'irrigation_control') {
      // 灌溉系统本地控制
      smartFarm.irrigationStatus = status;
      AppStorage.set("smartFarm", smartFarm);
    } else {
      // 其他设备通过网络控制
      this.autoControlDevice(command, status, device);
    }
  }

  // 自动控制设备（不显示提示信息）
  private autoControlDevice(commandName: string, switchName: string, itemId: string): void {
    // 检查token是否存在
    if (!this.token || this.token.trim() === '') {
      console.log('AutoControlManager: token不存在，跳过自动控制');
      return;
    }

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
          const smartFarm = AppStorage.get("smartFarm") as SmartFarm;
          if (smartFarm) {
            if (commandName === "light_control") {
              smartFarm.lightStatus = switchName;
            } else if (commandName === "motor_control") {
              smartFarm.motorStatus = switchName;
            }
            AppStorage.set("smartFarm", smartFarm);
          }
        }
      })
      .catch((err: Error) => {
        console.error("全局自动控制设备失败:", JSON.stringify(err));
      })
      .finally(() => {
        httpRequest.destroy();
      });
  }

  // 处理手动控制：暂时退出自动控制，5分钟后恢复
  handleManualControl(): void {
    // 如果当前是自动控制状态，则暂时关闭
    if (this.autoControlEnabled) {
      this.autoControlEnabled = false;
      this.stopAutoControl();

      // 显示手动控制提示
      console.log('全局自动控制：手动控制激活，5分钟后恢复自动控制');

      // 5分钟后恢复自动控制
      setTimeout(() => {
        this.autoControlEnabled = true;
        this.startAutoControl();
        console.log('全局自动控制：已恢复自动控制模式');
      }, 300000); // 5分钟 = 300000毫秒
    }
  }
}
