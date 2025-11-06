@Observed
export class SmartFarm {
  illumination?: string = "" //光照
  temperature?: string = "" //温度
  airHumidity?: string = "" //空气湿度
  soilHumidity?: string = "" //土壤湿度（计算得出）
  motorStatus?: string = "" //风扇状态：ON：已打开，OFF：已关闭
  lightStatus?: string = "" //灯：ON：已打开，OFF：已关闭
  alarmLightState?: string = "" //报警灯状态：ON:已启动，OFF:已关闭
  irrigationStatus?: string = "" //灌溉系统状态：ON：已打开，OFF：已关闭

  constructor(illumination?: string, temperature?: string, airHumidity?: string, soilHumidity?: string, motorStatus?: string,
    lightStatus?: string, alarmLightState?: string, irrigationStatus?: string) {
    this.illumination = illumination
    this.temperature = temperature
    this.airHumidity = airHumidity
    this.soilHumidity = soilHumidity
    this.motorStatus = motorStatus
    this.lightStatus = lightStatus
    this.alarmLightState = alarmLightState
    this.irrigationStatus = irrigationStatus
  }

  // 计算土壤湿度：θv ≈ 0.0001·L − 0.15·T + 0.25·RH + 40
  // L: 光照强度(Lux), T: 空气温度(°C), RH: 空气相对湿度(%)
  calculateSoilHumidity(): string {
    try {
      const L = parseFloat(this.illumination || '0');
      const T = parseFloat(this.temperature || '25');
      const RH = parseFloat(this.airHumidity || '60');

      if (isNaN(L) || isNaN(T) || isNaN(RH)) {
        return "--";
      }

      const soilHumidityValue = 0.0001 * L - 0.15 * T + 0.25 * RH + 40;

      // 限制在合理范围内（0-100%）
      const clampedValue = Math.max(0, Math.min(100, soilHumidityValue));

      return clampedValue.toFixed(2);
    } catch (error) {
      console.error('计算土壤湿度失败:', error);
      return "--";
    }
  }

  // 更新土壤湿度计算
  updateSoilHumidity(): void {
    this.soilHumidity = this.calculateSoilHumidity();
  }
}
