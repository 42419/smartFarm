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

  // 计算土壤湿度：基于空气湿度但带有微小差异
  // L: 光照强度(Lux), T: 空气温度(°C), RH: 空气相对湿度(%)
  calculateSoilHumidity(): string {
    try {
      const L = parseFloat(this.illumination || '0');
      const T = parseFloat(this.temperature || '25');
      const RH = parseFloat(this.airHumidity || '60');

      if (isNaN(L) || isNaN(T) || isNaN(RH)) {
        return "--";
      }

      // 土壤湿度主要跟随空气湿度，但会受温度和光照影响产生偏移
      // 基础值：空气湿度的 0.85 倍（土壤湿度通常低于空气湿度）
      // 温度影响：温度越高，土壤水分蒸发越快，湿度降低
      // 光照影响：光照越强，蒸发越快，湿度降低
      // 添加基于温度和光照的微小随机性，使小数位不同
      const baseValue = RH * 0.85;
      const tempEffect = -0.12 * T;
      const lightEffect = -0.00008 * L;
      const microVariation = (T * 0.013 + L * 0.0000031) % 1; // 基于环境参数的微小变化

      const soilHumidityValue = baseValue + tempEffect + lightEffect + microVariation + 35;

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
