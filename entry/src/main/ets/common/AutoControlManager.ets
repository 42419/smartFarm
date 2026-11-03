import { SmartFarm } from "../model/SmartFarm";
import { MqttService } from "./MqttService";

export class AutoControlManager {
  private static instance: AutoControlManager;

  private mqtt: MqttService | null = null;
  private running: boolean = false;
  private timer: number = -1;
  private lastCheckTime: number = 0;

  // 阈值（与 Flutter 端对齐）
  tempThreshold: number = 30;
  humidityThreshold: number = 50;
  lightThreshold: number = 500;

  // 独立开关
  autoFan: boolean = true;
  autoLight: boolean = true;
  autoIrrigation: boolean = true;

  private constructor() {
  }

  static getInstance(): AutoControlManager {
    if (!AutoControlManager.instance) {
      AutoControlManager.instance = new AutoControlManager();
    }
    return AutoControlManager.instance;
  }

  setMqttService(mqtt: MqttService): void {
    this.mqtt = mqtt;
  }

  get enabled(): boolean {
    return this.running;
  }

  start(): void {
    if (this.running) return;
    this.running = true;
    this.timer = setInterval(() => {
      this.check();
    }, 5000);
    console.log('[自动控制] 已启动');
  }

  stop(): void {
    this.running = false;
    if (this.timer !== -1) {
      clearInterval(this.timer);
      this.timer = -1;
    }
    console.log('[自动控制] 已停止');
  }

  triggerImmediateCheck(): void {
    if (!this.running || !this.mqtt || !this.mqtt.isConnected()) return;
    const now = Date.now();
    if (now - this.lastCheckTime < 2000) return;
    this.lastCheckTime = now;
    this.check();
  }

  private check(): void {
    if (!this.running || !this.mqtt || !this.mqtt.isConnected()) return;

    const sf = AppStorage.get("smartFarm") as SmartFarm;
    if (!sf) return;

    const temp = parseFloat(sf.temperature || '0');
    const humidity = parseFloat(sf.airHumidity || '0');
    const light = parseFloat(sf.illumination || '0');

    if (!isNaN(temp) && this.autoFan) {
      if (temp > this.tempThreshold && sf.motorStatus !== 'ON') {
        this.control('motor_control', 'ON', '温度过高，自动开启风扇');
      } else if (temp <= this.tempThreshold - 2 && sf.motorStatus !== 'OFF') {
        this.control('motor_control', 'OFF', '温度已降，自动关闭风扇');
      }
    }

    if (!isNaN(light) && this.autoLight) {
      if (light < this.lightThreshold && sf.lightStatus !== 'ON') {
        this.control('light_control', 'ON', '光照不足，自动开启补光');
      } else if (light >= this.lightThreshold + 100 && sf.lightStatus !== 'OFF') {
        this.control('light_control', 'OFF', '光照充足，自动关闭补光');
      }
    }

    if (!isNaN(humidity) && this.autoIrrigation) {
      if (humidity < this.humidityThreshold && sf.irrigationStatus !== 'ON') {
        sf.irrigationStatus = 'ON';
        AppStorage.set("smartFarm", sf);
        console.log('[自动控制] 湿度过低，自动开启灌溉');
      }
    }
  }

  private control(command: string, status: string, reason: string): void {
    console.log(`[自动控制] ${reason}`);
    this.mqtt!.sendCommand(command, status);

    const sf = AppStorage.get("smartFarm") as SmartFarm;
    if (sf) {
      if (command === 'motor_control') sf.motorStatus = status;
      else if (command === 'light_control') sf.lightStatus = status;
      AppStorage.set("smartFarm", sf);
    }
  }

  toggle(): void {
    if (this.running) {
      this.stop();
    } else {
      this.start();
    }
  }
}