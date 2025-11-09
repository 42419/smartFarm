import { SmartFarm } from '../model/SmartFarm'
import router from '@ohos.router'
import { CloudDBService } from '../service/CloudDBService'
import { sensor_data } from '../model/sensor_data'

interface HourlyData {
  temperature: number[];
  humidity: number[];
  illumination: number[];
  rainfall: number[];
}

// 明确定义 Canvas 大小结构，避免使用对象字面量作为类型
interface CanvasSize {
  width: number;
  height: number;
  dpr: number;
  scaled?: boolean;
}

// 明确定义全局对象中可能包含的 DPR 字段类型，避免在代码中使用内联对象字面量类型断言
interface DevicePixelHolder {
  devicePixelRatio?: number;
}

// 可选的 Canvas 上下文扩展接口，用于容错读取宽高等信息
// NOTE: 为保持与 ArkTS 兼容，避免定义扩展 CanvasRenderingContext 的接口或使用交叉类型。
// setupCanvas 仅依赖传入的 CanvasRenderingContext2D 并使用默认 CSS 大小与 DPR 进行缩放。

@Component
export struct TotalPage {
  // 静态方法，供其他组件调用来更新天气
  static updateWeatherFromExternal(weather: string): void {
    // 这个方法需要通过某种方式访问实例
    // 使用一个简单的方法：通过console.log记录天气数据
    // 在实际应用中，这里可以使用事件总线或其他机制
    console.log('外部天气更新:', weather);
  }
  @Consume smartFarm: SmartFarm;
  @StorageLink("token") token: string = "";
  @StorageLink("currentWeather") @Watch('onWeatherChange') currentWeather: string = '晴';
  // Canvas上下文引用
  private temperatureCanvasRef = new CanvasRenderingContext2D();
  private humidityCanvasRef = new CanvasRenderingContext2D();
  private illuminationCanvasRef = new CanvasRenderingContext2D();
  private rainfallCanvasRef = new CanvasRenderingContext2D();
  // Canvas 尺寸与 DPR 信息（CSS 像素为主，绘制时会按 DPR 缩放）
  private temperatureCanvasSize: CanvasSize = { width: 300, height: 150, dpr: 1 };
  private humidityCanvasSize: CanvasSize = { width: 300, height: 150, dpr: 1 };
  private illuminationCanvasSize: CanvasSize = { width: 300, height: 150, dpr: 1 };
  private rainfallCanvasSize: CanvasSize = { width: 300, height: 150, dpr: 1 };
  // 数据历史记录
  @State temperatureHistory: Array<number> = [];
  @State humidityHistory: Array<number> = [];
  @State illuminationHistory: Array<number> = [];
  @State rainfallHistory: Array<number> = [];
  // 定时器
  private dataUpdateInterval: number = -1;
  // 模式状态：true为实时模式，false为每日模式
  @State isRealtimeMode: boolean = true;
  // 图表是否已初始化
  private chartsInitialized: boolean = false;
  // 日期选择相关状态
  @State selectedDate: string = this.getCurrentDate();
  @State availableDates: string[] = [];
  @State showDatePicker: boolean = false;

  async aboutToAppear() {
    // 初始化数据库
    const initSuccess = await CloudDBService.init(getContext(this));
    if (!initSuccess) {
      console.error('数据库初始化失败');
    }
    
    this.initializeHistoryData();
    await this.initializeAvailableDates();
    this.startDataUpdate();
    // 测试不同天气条件下的降雨预测数据（仅用于演示）
    this.testRainfallData();
  }
  
  // 监听天气数据变化
  onWeatherChange() {
    // 当天气数据变化时，更新降雨预测
    this.rainfallHistory = this.generateRainfallPredictionData(this.currentWeather);
    this.updateRainfallChartOnly();
    console.log(`天气变化为: ${this.currentWeather}，降雨预测数据已更新`);
  }
  
  // 测试不同天气条件下的降雨预测数据（仅用于演示）
  private testRainfallData() {
    const weatherTypes = ['晴', '多云', '阴', '小雨', '大雨'];
    weatherTypes.forEach(weather => {
      const data = this.generateRainfallPredictionData(weather);
      console.log(`${weather}天气下的降雨预测数据:`, data);
      console.log(`最大值: ${Math.max(...data)}%, 最小值: ${Math.min(...data)}%, 平均值: ${(data.reduce((a, b) => a + b, 0) / data.length).toFixed(1)}%`);
    });
  }

  async aboutToDisappear(): Promise<void> {
    // 清理定时器
    if (this.dataUpdateInterval !== -1) {
      clearInterval(this.dataUpdateInterval);
    }
  }

  // 初始化历史数据
  private initializeHistoryData(): void {
    // 清空现有数据并初始化10个数据点
    this.temperatureHistory = [];
    this.humidityHistory = [];
    this.illuminationHistory = [];
    this.rainfallHistory = [];

    for (let i = 0; i < 10; i++) {
      this.temperatureHistory.push(0);
      this.humidityHistory.push(0);
      this.illuminationHistory.push(0);
      this.rainfallHistory.push(0);
    }
  }

  // 获取当前日期，格式为YYYY-MM-DD
  private getCurrentDate(): string {
    const date = new Date();
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  // 初始化可用日期列表
  private async initializeAvailableDates(): Promise<void> {
    // 获取最近7天的日期
    const dates: string[] = [];
    const today = new Date();
    
    for (let i = 0; i < 7; i++) {
      const date = new Date(today);
      date.setDate(today.getDate() - i);
      const year = date.getFullYear();
      const month = (date.getMonth() + 1).toString().padStart(2, '0');
      const day = date.getDate().toString().padStart(2, '0');
      dates.push(`${year}-${month}-${day}`);
    }
    
    this.availableDates = dates;
    // 从数据库查询可用日期（不使用本地缓存，实时从数据库获取）
    await this.queryAvailableDates();
  }

  // 从AppStorage更新可用日期列表
  // 注意：不再从 AppStorage 读取可用日期，本页面全部实时从数据库获取和更新

  // 从数据库查询可用日期
  private async queryAvailableDates(): Promise<void> {
    try {
      // 查询所有数据以获取可用日期
      const result = await CloudDBService.queryCrop();
      if (result && result.length > 0) {
        const dataDates = new Set<string>();
        result.forEach(item => {
          const recTime = this.getItemValue(item, 'rec_time', '') as string;
          if (recTime) {
            const dateStr = recTime.substring(0, 10);
            dataDates.add(dateStr);
          }
        });
        
        // 合并日期列表
        const allDates: string[] = [];
        // 添加当前日期列表
        for (let i = 0; i < this.availableDates.length; i++) {
          if (allDates.indexOf(this.availableDates[i]) === -1) {
            allDates.push(this.availableDates[i]);
          }
        }
        // 添加数据库中的日期
        const dataDatesArray = Array.from(dataDates);
        for (let i = 0; i < dataDatesArray.length; i++) {
          if (allDates.indexOf(dataDatesArray[i]) === -1) {
            allDates.push(dataDatesArray[i]);
          }
        }
        
        // 按日期排序（最新的在前）
        allDates.sort((a, b) => b.localeCompare(a));
        this.availableDates = allDates;
        console.log(`[queryAvailableDates] 更新可用日期列表: ${allDates.join(', ')}`);
      }
    } catch (error) {
      console.error('[queryAvailableDates] 查询可用日期失败:', error);
    }
  }

  // 按日期查询数据并提取
  private async queryAndExtractDataByDate(date: string): Promise<void> {
    try {
      // 查询所有数据，然后在代码中过滤指定日期的数据
      const result = await CloudDBService.queryCrop();
      
      if (result && result.length > 0) {
        // 过滤出指定日期的数据
        const filteredData = result.filter(item => {
          const recTime = this.getItemValue(item, 'rec_time', '') as string;
          if (recTime) {
            const dateStr = recTime.substring(0, 10); // 提取日期部分 (YYYY-MM-DD)
            return dateStr === date;
          }
          return false;
        });
        
        if (filteredData.length > 0) {
          // 提取该日期的24小时数据
          this.extractDailyDataFromDate(filteredData, date);
          console.log(`[queryAndExtractDataByDate] 查询到${date}的数据，共${filteredData.length}条`);
        } else {
          console.log(`[queryAndExtractDataByDate] 未查询到${date}的数据，使用默认数据`);
          // 使用默认数据
          this.temperatureHistory = [...this.henanAutumnHourlyData.temperature];
          this.humidityHistory = [...this.henanAutumnHourlyData.humidity];
          this.illuminationHistory = [...this.henanAutumnHourlyData.illumination];
        }
      } else {
        console.log(`[queryAndExtractDataByDate] 数据库中没有数据，使用默认数据`);
        // 使用默认数据
        this.temperatureHistory = [...this.henanAutumnHourlyData.temperature];
        this.humidityHistory = [...this.henanAutumnHourlyData.humidity];
        this.illuminationHistory = [...this.henanAutumnHourlyData.illumination];
      }
    } catch (err) {
      console.error(`[queryAndExtractDataByDate] 查询日期${date}数据失败:`, err);
      // 使用默认数据
      this.temperatureHistory = [...this.henanAutumnHourlyData.temperature];
      this.humidityHistory = [...this.henanAutumnHourlyData.humidity];
      this.illuminationHistory = [...this.henanAutumnHourlyData.illumination];
    }
  }

  // 从指定日期的数据中提取24小时数据
  private extractDailyDataFromDate(data: sensor_data[], targetDate: string): void {
    // 初始化24小时数据数组
    const dailyTemperatures: number[] = new Array(24).fill(0);
    const dailyHumidity: number[] = new Array(24).fill(0);
    const dailyIllumination: number[] = new Array(24).fill(0);
    const hourCounts: number[] = new Array(24).fill(0);

    // 遍历所有数据，按小时分组
    data.forEach(item => {
      const recTime = this.getItemValue(item, 'rec_time', '') as string;
      if (recTime) {
        // 从时间字符串中提取日期和小时 (格式: "YYYY-MM-DD HH:mm:ss")
        const dateStr = recTime.substring(0, 10);
        const hour = parseInt(recTime.substring(11, 13));
        
        // 确保是指定日期的数据
        if (dateStr !== targetDate) {
          return;
        }
        
        if (!isNaN(hour) && hour >= 0 && hour < 24) {
          const temperature = this.getItemValue(item, 'temperature', 0) as number;
          const humidity = this.getItemValue(item, 'humidity', 0) as number;
          const illumination = this.getItemValue(item, 'light_intensity', 0) as number;
          
          // 累加每个小时的值
          dailyTemperatures[hour] += temperature;
          dailyHumidity[hour] += humidity;
          dailyIllumination[hour] += illumination;
          hourCounts[hour]++;
        }
      }
    });

    // 计算每个小时的平均值
    for (let i = 0; i < 24; i++) {
      if (hourCounts[i] > 0) {
        dailyTemperatures[i] = Math.round((dailyTemperatures[i] / hourCounts[i]) * 10) / 10;
        dailyHumidity[i] = Math.round((dailyHumidity[i] / hourCounts[i]) * 10) / 10;
        dailyIllumination[i] = Math.round((dailyIllumination[i] / hourCounts[i]) * 10) / 10;
      }
    }

    // 将数据存储到当前页面状态（不再缓存到 AppStorage，数据由数据库实时提供）
    this.temperatureHistory = dailyTemperatures;
    this.humidityHistory = dailyHumidity;
    this.illuminationHistory = dailyIllumination;

    console.log(`[extractDailyDataFromDate] 提取的24小时数据(${targetDate}): 温度范围[${Math.min(...dailyTemperatures)}-${Math.max(...dailyTemperatures)}], 湿度范围[${Math.min(...dailyHumidity)}-${Math.max(...dailyHumidity)}], 光照范围[${Math.min(...dailyIllumination)}-${Math.max(...dailyIllumination)}]`);
  }

  // 安全获取item属性值的辅助方法
  private getItemValue(item: sensor_data, key: string, defaultValue: string | number = ''): string | number {
    if (!item) return defaultValue;
    
    // 根据key直接调用对应的getter方法
    let value: Object | undefined;
    switch (key) {
      case 'id':
        value = item.getId();
        break;
      case 'temperature':
        value = item.getTemperature();
        break;
      case 'humidity':
        value = item.getHumidity();
        break;
      case 'light_intensity':
        value = item.getLight_intensity();
        break;
      case 'rec_time':
        value = item.getRec_time();
        break;
    }
    
    // 对于数字类型，确保返回数字
    if (['temperature', 'humidity', 'light_intensity'].includes(key)) {
      return typeof value === 'number' ? value : Number(value) || defaultValue as number;
    }
    
    return value !== undefined ? value as string : defaultValue as string;
  }

  // 通用：根据 min/max 生成 Y 轴刻度标签（包含 endpoints，count 默认为5分格 -> 6个标签）
  private getYAxisLabelsFromRange(minValue: number, maxValue: number, segments: number = 5, unit: string = ''): string[] {
    const labels: string[] = [];
    const range = (maxValue - minValue) || 1;
    for (let i = 0; i <= segments; i++) {
      const v = maxValue - (range / segments) * i;
      // 对百分比显示整数，对其他值保留一位小数
      if (unit === '%') {
        labels.push(`${Math.round(v)}${unit}`);
      } else if (unit === 'lux') {
        // 光照显示为整数或带 k
        if (v >= 1000) labels.push(`${(v / 1000).toFixed(1)}k`);
        else labels.push(`${Math.round(v)}`);
      } else {
        labels.push(`${v.toFixed(1)}${unit}`);
      }
    }
    return labels;
  }

  private getTemperatureYAxisLabels(): string[] {
    const data = this.temperatureHistory || [];
    const min = data.length > 0 ? Math.min(...data) : 0;
    const max = data.length > 0 ? Math.max(...data) : 30;
    return this.getYAxisLabelsFromRange(min, max, 5, '°C');
  }

  private getHumidityYAxisLabels(): string[] {
    const data = this.humidityHistory || [];
    const min = data.length > 0 ? Math.min(...data) : 0;
    const max = data.length > 0 ? Math.max(...data) : 100;
    return this.getYAxisLabelsFromRange(min, max, 5, '%');
  }

  private getIlluminationYAxisLabels(): string[] {
    const data = this.illuminationHistory || [];
    const min = data.length > 0 ? Math.min(...data) : 0;
    const max = data.length > 0 ? Math.max(...data) : 2000;
    return this.getYAxisLabelsFromRange(min, max, 5, 'lux');
  }

  private getRainfallYAxisLabels(): string[] {
    // 降雨概率固定 0-100
    return this.getYAxisLabelsFromRange(0, 100, 5, '%');
  }

  // 根据选择的日期获取数据
  private async loadDataByDate(date: string): Promise<void> {
    if (!date) return;
    
    try {
      // 实时从数据库查询指定日期的24小时数据（不使用本地缓存）
      await this.queryAndExtractDataByDate(date);
    } catch (error) {
      console.error(`[loadDataByDate] 加载数据失败:`, error);
      // 如果出错，使用默认数据
      this.temperatureHistory = [...this.henanAutumnHourlyData.temperature];
      this.humidityHistory = [...this.henanAutumnHourlyData.humidity];
      this.illuminationHistory = [...this.henanAutumnHourlyData.illumination];
    }

    // 强制更新图表
    this.updateCharts();
  }

  // 秋天每小时平均数据
  private readonly henanAutumnHourlyData: HourlyData = {
    temperature: [16, 15, 15, 14, 14, 15, 16, 18, 20, 22, 24, 25, 26, 27, 27, 26, 25, 23, 21, 19, 18, 17, 17, 16],
    humidity: [75, 77, 78, 80, 82, 80, 75, 70, 65, 60, 55, 52, 50, 48, 48, 50, 55, 60, 65, 70, 72, 73, 74, 75],
    illumination: [0, 0, 0, 0, 10, 50, 200, 500, 800, 1200, 1500, 1800, 2000, 2100, 2000, 1800, 1200, 600, 200, 50, 10,
      0, 0, 0],
    rainfall: [5, 5, 5, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 50, 45, 40, 35, 30, 25, 20, 15, 10, 5]
  };

  // 开始定时更新数据
  private startDataUpdate(): void {
    // 每5秒更新一次数据
    this.dataUpdateInterval = setInterval(() => {
      if (this.isRealtimeMode) {
        this.updateDataFromSmartFarm();
      }
    }, 5000);
  }

  // 根据天气条件生成降雨预测数据
  private generateRainfallPredictionData(weather: string): number[] {
    let baseRainfall: number;
    let variation: number;
    
    // 根据天气类型设置基础降雨概率
    const weatherLower = weather.toLowerCase();
    if (weatherLower.includes('雨') || weatherLower.includes('shower') || weatherLower.includes('rain')) {
      // 雨天：高降雨概率 60-90%
      baseRainfall = 75;
      variation = 15;
    } else if (weatherLower.includes('阴') || weatherLower.includes('overcast') || weatherLower.includes('yin')) {
      // 阴天：中等降雨概率 30-60%
      baseRainfall = 45;
      variation = 15;
    } else if (weatherLower.includes('多云') || weatherLower.includes('cloudy') || weatherLower.includes('cloud')) {
      // 多云：低等到中等降雨概率 10-40%
      baseRainfall = 25;
      variation = 15;
    } else if (weatherLower.includes('晴') || weatherLower.includes('sunny') || weatherLower.includes('clear') || weatherLower.includes('sun')) {
      // 晴天：极低降雨概率 0-10%
      baseRainfall = 5;
      variation = 5;
    } else {
      // 默认：中等降雨概率
      baseRainfall = 35;
      variation = 20;
    }
    
    // 生成24个数据点，模拟24小时时间序列
    const result: number[] = [];
    for (let i = 0; i < 24; i++) {
      // 添加一些时间变化趋势（减小趋势影响）
      const trend = Math.sin(i * 0.3) * 2;
      const randomVariation = (Math.random() - 0.5) * variation * 2;
      let rainfall = baseRainfall + trend + randomVariation;
      
      // 确保降雨概率在0-100%范围内
      rainfall = Math.max(0, Math.min(100, rainfall));
      
      result.push(Math.round(rainfall));
    }
    return result;
  }

  // 从SmartFarm获取最新数据并更新历史记录（排除降雨预测）
  private updateDataFromSmartFarm(): void {
    // 获取最新数据
    const temp = this.smartFarm.temperature ? parseFloat(this.smartFarm.temperature) : 0;
    const humidity = this.smartFarm.airHumidity ? parseFloat(this.smartFarm.airHumidity) : 0;
    const illumination = this.smartFarm.illumination ? parseFloat(this.smartFarm.illumination) : 0;

    // 降雨预测数据保持不变，不跟随实时数据更新
    // 天气数据可以通过其他方式更新

    // 降雨预测数据保持不变，不跟随实时数据更新

    // 更新历史记录，保持最多10个数据点
    this.temperatureHistory.push(temp);
    if (this.temperatureHistory.length > 10) {
      this.temperatureHistory.shift();
    }

    this.humidityHistory.push(humidity);
    if (this.humidityHistory.length > 10) {
      this.humidityHistory.shift();
    }

    this.illuminationHistory.push(illumination);
    if (this.illuminationHistory.length > 10) {
      this.illuminationHistory.shift();
    }
    // 降雨预测历史数据保持不变

    // 更新图表
    this.updateCharts();
  }

  // 初始化并适配 Canvas，使其按 devicePixelRatio 缩放，只执行一次 scale
  private setupCanvas(ctx: CanvasRenderingContext2D, sizeStore: CanvasSize, defaultCssWidth = 300, defaultCssHeight = 150): void {
    // 由于 ArkTS 对类型扩展与交叉类型有严格限制，这里不尝试读取平台特有的 ctx.canvas 属性。
    // 我们使用默认传入的 CSS 宽高并按 devicePixelRatio 缩放上下文一次，保持绘图清晰度。
    try {
  const dpr = (typeof globalThis !== 'undefined' && (globalThis as DevicePixelHolder).devicePixelRatio) || 1;
      sizeStore.width = Math.max(1, Math.floor(defaultCssWidth));
      sizeStore.height = Math.max(1, Math.floor(defaultCssHeight));
      sizeStore.dpr = dpr || 1;

      if (!sizeStore.scaled) {
        try {
          ctx.scale(sizeStore.dpr, sizeStore.dpr);
          sizeStore.scaled = true;
        } catch (e) {
          // 部分运行环境可能不支持 scale，忽略
        }
      }
    } catch (err) {
      console.warn('[setupCanvas] 画布适配失败，使用默认尺寸', err);
      sizeStore.width = defaultCssWidth;
      sizeStore.height = defaultCssHeight;
      sizeStore.dpr = 1;
    }
  }

  // 更新所有图表
  private updateCharts(): void {
    if (this.chartsInitialized) {
      this.drawTemperatureChart();
      this.drawHumidityChart();
      this.drawIlluminationChart();
    }
  }

  // 切换到每小时数据模式
  private async switchToHourlyMode(): Promise<void> {
    this.isRealtimeMode = false;

    // 停止定时器，防止实时数据更新
    if (this.dataUpdateInterval !== -1) {
      clearInterval(this.dataUpdateInterval);
      this.dataUpdateInterval = -1;
    }

    // 使用选择的日期加载数据
    await this.loadDataByDate(this.selectedDate);
  }

  // 更新天气数据（从HomePage调用）- 只更新降雨预测
  updateWeatherData(weather: string): void {
    this.currentWeather = weather;

    // 只更新降雨预测数据，不影响其他图表
    const rainfall = this.generateRainfallPredictionData(this.currentWeather);
    this.rainfallHistory = rainfall;

    // 只更新降雨预测图表
    this.drawRainfallChart();
  }

  // 只更新降雨预测图表
  private updateRainfallChartOnly(): void {
    this.drawRainfallChart();
  }

  // 切换到实时数据模式
  private switchToRealtimeMode(): void {
    this.isRealtimeMode = true;

    // 重新初始化数据历史记录为10个数据点（实时模式）
    this.initializeHistoryData();

    // 重新启动定时器
    if (this.dataUpdateInterval === -1) {
      this.startDataUpdate();
    }

    // 立即更新一次数据
    this.updateDataFromSmartFarm();
  }

  // 绘制温度图表
  private drawTemperatureChart(): void {
    const ctx = this.temperatureCanvasRef;
  const canvasWidth = (this.temperatureCanvasSize && this.temperatureCanvasSize.width) ? this.temperatureCanvasSize.width : 300;
  const canvasHeight = (this.temperatureCanvasSize && this.temperatureCanvasSize.height) ? this.temperatureCanvasSize.height : 150;
    const data = this.temperatureHistory;
    
    // 如果没有数据，显示空图表
    if (!data || data.length === 0) {
      ctx.clearRect(0, 0, canvasWidth, canvasHeight);
      ctx.fillStyle = '#FFFFFF';
      ctx.fillRect(0, 0, canvasWidth, canvasHeight);
      ctx.fillStyle = '#999999';
      const noDataDpr = (this.temperatureCanvasSize && this.temperatureCanvasSize.dpr) ? this.temperatureCanvasSize.dpr : 1;
      ctx.font = `${Math.max(14, Math.round(16 * noDataDpr))}px sans-serif`;
      ctx.textAlign = 'center';
      ctx.fillText('暂无数据', canvasWidth / 2, canvasHeight / 2);
      return;
    }
    
    const maxValue = Math.max(...data);
    const minValue = Math.min(...data);

    // 清空画布
    ctx.clearRect(0, 0, canvasWidth, canvasHeight);

    // 绘制背景
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, canvasWidth, canvasHeight);

    // 配置内边距，给Y轴标签留出空间
    const leftPadding = 48; // 给Y轴标签预留宽度
    const rightPadding = 10;
    const topPadding = 10;
    const bottomPadding = 24;
    const drawableWidth = canvasWidth - leftPadding - rightPadding;
    const drawableHeight = canvasHeight - topPadding - bottomPadding;

  // 绘制网格线
  ctx.strokeStyle = '#E0E0E0';
  ctx.lineWidth = 1;
  ctx.fillStyle = '#666666';
  const tDpr = (this.temperatureCanvasSize && this.temperatureCanvasSize.dpr) ? this.temperatureCanvasSize.dpr : 1;
  ctx.font = `${Math.max(12, Math.round(14 * tDpr))}px sans-serif`; // 更易读的标签大小
  ctx.textAlign = 'right';
    for (let i = 0; i <= 5; i++) {
      const y = topPadding + (drawableHeight / 5) * i;
      ctx.beginPath();
      ctx.moveTo(leftPadding, y);
      ctx.lineTo(leftPadding + drawableWidth, y);
      ctx.stroke();

  // Y 轴标签改为由 UI 元素展示，此处不在 Canvas 内绘制
  // const value = maxValue - ((maxValue - minValue) / 5) * i;
  // const labelX = leftPadding - 8; // 在绘图区域左侧，避免覆盖曲线
  // ctx.fillText(`${value.toFixed(1)}°C`, labelX, y + 5);
    }

    // 根据模式决定显示的数据点数量
    let displayData: number[];
    if (this.isRealtimeMode) {
      // 实时模式：显示最近12个数据点
      displayData = data.length > 12 ? data.slice(-12) : data;
    } else {
      // 每日模式：显示24小时数据，每2小时显示一个点
      displayData = data.filter((_, index) => index % 2 === 0);
    }
    
    const displayLength = displayData.length;

    // 绘制折线图
    if (displayLength > 1) {
      ctx.strokeStyle = '#FF6600';
      ctx.lineWidth = 2;
      ctx.beginPath();

      const valueRange = maxValue === minValue ? 1 : (maxValue - minValue);
      for (let i = 0; i < displayLength; i++) {
        const x = leftPadding + (drawableWidth / (displayLength - 1)) * i;
        const y = topPadding + (1 - (displayData[i] - minValue) / valueRange) * drawableHeight;

        if (i === 0) {
          ctx.moveTo(x, y);
        } else {
          ctx.lineTo(x, y);
        }
      }
      ctx.stroke();

      // 绘制数据点
  ctx.fillStyle = '#FF6600';
  const pointInterval = Math.max(1, Math.floor(displayLength / 8));

      for (let i = 0; i < displayLength; i += pointInterval) {
        const x = leftPadding + (drawableWidth / (displayLength - 1)) * i;
        const y = topPadding + (1 - (displayData[i] - minValue) / valueRange) * drawableHeight;

        ctx.beginPath();
        ctx.arc(x, y, 3, 0, 2 * Math.PI);
        ctx.fill();

        // 白色边框
        ctx.strokeStyle = '#FFFFFF';
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }

      // 确保最后一个点总是显示
      if (displayLength > 1) {
        const lastIndex = displayLength - 1;
        const x = leftPadding + drawableWidth;
        const y = topPadding + (1 - (displayData[lastIndex] - minValue) / valueRange) * drawableHeight;

        ctx.fillStyle = '#FF6600';
        ctx.beginPath();
        ctx.arc(x, y, 3, 0, 2 * Math.PI);
        ctx.fill();

        ctx.strokeStyle = '#FFFFFF';
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }
      
      // 绘制时间标签（仅在每日模式下）
      if (!this.isRealtimeMode && displayLength <= 12) {
        ctx.fillStyle = '#666666';
        ctx.font = `${Math.max(10, Math.round(12 * tDpr))}px sans-serif`;
        ctx.textAlign = 'center';
        for (let i = 0; i < displayLength; i++) {
          const x = leftPadding + (drawableWidth / (displayLength - 1)) * i;
          const hour = i * 2; // 每2小时显示一个标签
          ctx.fillText(`${hour}:00`, x, topPadding + drawableHeight + 16);
        }
      }
    }
  }

  // 绘制湿度图表
  private drawHumidityChart(): void {
    const ctx = this.humidityCanvasRef;
  const canvasWidth = (this.humidityCanvasSize && this.humidityCanvasSize.width) ? this.humidityCanvasSize.width : 300;
  const canvasHeight = (this.humidityCanvasSize && this.humidityCanvasSize.height) ? this.humidityCanvasSize.height : 150;
    const data = this.humidityHistory;
    
    // 如果没有数据，显示空图表
    if (!data || data.length === 0) {
      ctx.clearRect(0, 0, canvasWidth, canvasHeight);
      ctx.fillStyle = '#FFFFFF';
      ctx.fillRect(0, 0, canvasWidth, canvasHeight);
      ctx.fillStyle = '#999999';
      const noDataDpr = (this.humidityCanvasSize && this.humidityCanvasSize.dpr) ? this.humidityCanvasSize.dpr : 1;
      ctx.font = `${Math.max(14, Math.round(16 * noDataDpr))}px sans-serif`;
      ctx.textAlign = 'center';
      ctx.fillText('暂无数据', canvasWidth / 2, canvasHeight / 2);
      return;
    }
    
    const maxValue = Math.max(...data);
    const minValue = Math.min(...data);

    // 清空画布
    ctx.clearRect(0, 0, canvasWidth, canvasHeight);

    // 绘制背景
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, canvasWidth, canvasHeight);

    // 配置内边距，给Y轴标签留出空间
    const leftPadding = 48;
    const rightPadding = 10;
    const topPadding = 10;
    const bottomPadding = 24;
    const drawableWidth = canvasWidth - leftPadding - rightPadding;
    const drawableHeight = canvasHeight - topPadding - bottomPadding;

    // 绘制网格线
  ctx.strokeStyle = '#E0E0E0';
  ctx.lineWidth = 1;
  ctx.fillStyle = '#666666';
  const hDpr = (this.humidityCanvasSize && this.humidityCanvasSize.dpr) ? this.humidityCanvasSize.dpr : 1;
  ctx.font = `${Math.max(12, Math.round(14 * hDpr))}px sans-serif`;
  ctx.textAlign = 'right';
    for (let i = 0; i <= 5; i++) {
      const y = topPadding + (drawableHeight / 5) * i;
      ctx.beginPath();
      ctx.moveTo(leftPadding, y);
      ctx.lineTo(leftPadding + drawableWidth, y);
      ctx.stroke();

  // Y 轴标签改为由 UI 元素展示，此处不在 Canvas 内绘制
  // const value = maxValue - ((maxValue - minValue) / 5) * i;
  // const labelX = leftPadding - 8;
  // ctx.fillText(`${value.toFixed(1)}%`, labelX, y + 5);
    }

    // 根据模式决定显示的数据点数量
    let displayData: number[];
    if (this.isRealtimeMode) {
      // 实时模式：显示最近12个数据点
      displayData = data.length > 12 ? data.slice(-12) : data;
    } else {
      // 每日模式：显示24小时数据，每2小时显示一个点
      displayData = data.filter((_, index) => index % 2 === 0);
    }
    
    const displayLength = displayData.length;

    // 绘制折线图
    if (displayLength > 1) {
      ctx.strokeStyle = '#007DFF';
      ctx.lineWidth = 2;
      ctx.beginPath();

      const valueRange = maxValue === minValue ? 1 : (maxValue - minValue);
      for (let i = 0; i < displayLength; i++) {
        const x = leftPadding + (drawableWidth / (displayLength - 1)) * i;
        const y = topPadding + (1 - (displayData[i] - minValue) / valueRange) * drawableHeight;

        if (i === 0) {
          ctx.moveTo(x, y);
        } else {
          ctx.lineTo(x, y);
        }
      }
      ctx.stroke();

      // 绘制数据点
  ctx.fillStyle = '#007DFF';
  const pointInterval = Math.max(1, Math.floor(displayLength / 8));

      for (let i = 0; i < displayLength; i += pointInterval) {
        const x = leftPadding + (drawableWidth / (displayLength - 1)) * i;
        const y = topPadding + (1 - (displayData[i] - minValue) / valueRange) * drawableHeight;

        ctx.beginPath();
        ctx.arc(x, y, 3, 0, 2 * Math.PI);
        ctx.fill();

        // 白色边框
        ctx.strokeStyle = '#FFFFFF';
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }

      // 确保最后一个点总是显示
      if (displayLength > 1) {
        const lastIndex = displayLength - 1;
        const x = leftPadding + drawableWidth;
        const y = topPadding + (1 - (displayData[lastIndex] - minValue) / valueRange) * drawableHeight;

        ctx.fillStyle = '#007DFF';
        ctx.beginPath();
        ctx.arc(x, y, 3, 0, 2 * Math.PI);
        ctx.fill();

        ctx.strokeStyle = '#FFFFFF';
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }
      
      // 绘制时间标签（仅在每日模式下）
      if (!this.isRealtimeMode && displayLength <= 12) {
        ctx.fillStyle = '#666666';
        ctx.font = `${Math.max(10, Math.round(12 * hDpr))}px sans-serif`;
        ctx.textAlign = 'center';
        for (let i = 0; i < displayLength; i++) {
          const x = leftPadding + (drawableWidth / (displayLength - 1)) * i;
          const hour = i * 2; // 每2小时显示一个标签
          ctx.fillText(`${hour}:00`, x, topPadding + drawableHeight + 16);
        }
      }
    }
  }

  // 绘制光照强度图表
  private drawIlluminationChart(): void {
    const ctx = this.illuminationCanvasRef;
  const canvasWidth = (this.illuminationCanvasSize && this.illuminationCanvasSize.width) ? this.illuminationCanvasSize.width : 300;
  const canvasHeight = (this.illuminationCanvasSize && this.illuminationCanvasSize.height) ? this.illuminationCanvasSize.height : 150;
    const data = this.illuminationHistory;
    
    // 如果没有数据，显示空图表
    if (!data || data.length === 0) {
      ctx.clearRect(0, 0, canvasWidth, canvasHeight);
      ctx.fillStyle = '#FFFFFF';
      ctx.fillRect(0, 0, canvasWidth, canvasHeight);
      ctx.fillStyle = '#999999';
      const noDataDpr = (this.illuminationCanvasSize && this.illuminationCanvasSize.dpr) ? this.illuminationCanvasSize.dpr : 1;
      ctx.font = `${Math.max(14, Math.round(16 * noDataDpr))}px sans-serif`;
      ctx.textAlign = 'center';
      ctx.fillText('暂无数据', canvasWidth / 2, canvasHeight / 2);
      return;
    }
    
    const maxValue = Math.max(...data);
    const minValue = Math.min(...data);

    // 清空画布
    ctx.clearRect(0, 0, canvasWidth, canvasHeight);

    // 绘制背景
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, canvasWidth, canvasHeight);

    // 配置内边距，给Y轴标签留出空间
    const leftPadding = 56; // 光照数值可能较长，留更多空间
    const rightPadding = 10;
    const topPadding = 10;
    const bottomPadding = 24;
    const drawableWidth = canvasWidth - leftPadding - rightPadding;
    const drawableHeight = canvasHeight - topPadding - bottomPadding;

    // 绘制网格线
  ctx.strokeStyle = '#E0E0E0';
  ctx.lineWidth = 1;
  ctx.fillStyle = '#666666';
  const ilDpr = (this.illuminationCanvasSize && this.illuminationCanvasSize.dpr) ? this.illuminationCanvasSize.dpr : 1;
  ctx.font = `${Math.max(12, Math.round(14 * ilDpr))}px sans-serif`;
  ctx.textAlign = 'right';
    for (let i = 0; i <= 5; i++) {
      const y = topPadding + (drawableHeight / 5) * i;
      ctx.beginPath();
      ctx.moveTo(leftPadding, y);
      ctx.lineTo(leftPadding + drawableWidth, y);
      ctx.stroke();

      // Y 轴标签改为由 UI 元素展示，此处不在 Canvas 内绘制
      // const value = maxValue - ((maxValue - minValue) / 5) * i;
      // let labelValue: string;
      // if (value >= 1000) {
      //   labelValue = `${(value / 1000).toFixed(1)}k`;
      // } else {
      //   labelValue = `${value.toFixed(0)}`;
      // }
      // const labelX = leftPadding - 8;
      // ctx.fillText(`${labelValue} lux`, labelX, y + 5);
    }

    // 根据模式决定显示的数据点数量
    let displayData: number[];
    if (this.isRealtimeMode) {
      // 实时模式：显示最近12个数据点
      displayData = data.length > 12 ? data.slice(-12) : data;
    } else {
      // 每日模式：显示24小时数据，每2小时显示一个点
      displayData = data.filter((_, index) => index % 2 === 0);
    }
    
    const displayLength = displayData.length;

    // 绘制折线图
    if (displayLength > 1) {
      ctx.strokeStyle = '#FFAA00';
      ctx.lineWidth = 2;
      ctx.beginPath();

      const valueRange = maxValue === minValue ? 1 : (maxValue - minValue);
      for (let i = 0; i < displayLength; i++) {
        const x = leftPadding + (drawableWidth / (displayLength - 1)) * i;
        const y = topPadding + (1 - (displayData[i] - minValue) / valueRange) * drawableHeight;

        if (i === 0) {
          ctx.moveTo(x, y);
        } else {
          ctx.lineTo(x, y);
        }
      }
      ctx.stroke();

      // 绘制数据点
  ctx.fillStyle = '#FFAA00';
  const pointInterval = Math.max(1, Math.floor(displayLength / 8));

      for (let i = 0; i < displayLength; i += pointInterval) {
        const x = leftPadding + (drawableWidth / (displayLength - 1)) * i;
        const y = topPadding + (1 - (displayData[i] - minValue) / valueRange) * drawableHeight;

        ctx.beginPath();
        ctx.arc(x, y, 3, 0, 2 * Math.PI);
        ctx.fill();

        // 白色边框
        ctx.strokeStyle = '#FFFFFF';
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }

      // 确保最后一个点总是显示
      if (displayLength > 1) {
        const lastIndex = displayLength - 1;
        const x = leftPadding + drawableWidth;
        const y = topPadding + (1 - (displayData[lastIndex] - minValue) / valueRange) * drawableHeight;

        ctx.fillStyle = '#FFAA00';
        ctx.beginPath();
        ctx.arc(x, y, 3, 0, 2 * Math.PI);
        ctx.fill();

        ctx.strokeStyle = '#FFFFFF';
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }
      
      // 绘制时间标签（仅在每日模式下）
      if (!this.isRealtimeMode && displayLength <= 12) {
        ctx.fillStyle = '#666666';
        ctx.font = `${Math.max(10, Math.round(12 * ilDpr))}px sans-serif`;
        ctx.textAlign = 'center';
        for (let i = 0; i < displayLength; i++) {
          const x = leftPadding + (drawableWidth / (displayLength - 1)) * i;
          const hour = i * 2; // 每2小时显示一个标签
          ctx.fillText(`${hour}:00`, x, topPadding + drawableHeight + 16);
        }
      }
    }
  }

  // 绘制降雨预测图表
  private drawRainfallChart(): void {
    const ctx = this.rainfallCanvasRef;
  const canvasWidth = (this.rainfallCanvasSize && this.rainfallCanvasSize.width) ? this.rainfallCanvasSize.width : 300;
  const canvasHeight = (this.rainfallCanvasSize && this.rainfallCanvasSize.height) ? this.rainfallCanvasSize.height : 150;
    const data = this.rainfallHistory;
    const maxValue = 100; // 降雨概率最大100%
    const minValue = 0;
    // 清空画布
    ctx.clearRect(0, 0, canvasWidth, canvasHeight);

    // 绘制背景
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, canvasWidth, canvasHeight);

    // 配置内边距
    const leftPadding = 48;
    const rightPadding = 10;
    const topPadding = 10;
    const bottomPadding = 24;
    const drawableWidth = canvasWidth - leftPadding - rightPadding;
    const drawableHeight = canvasHeight - topPadding - bottomPadding;

    // 绘制网格线
  ctx.strokeStyle = '#E0E0E0';
  ctx.lineWidth = 1;
  ctx.fillStyle = '#666666';
  const rDpr = (this.rainfallCanvasSize && this.rainfallCanvasSize.dpr) ? this.rainfallCanvasSize.dpr : 1;
  ctx.font = `${Math.max(12, Math.round(14 * rDpr))}px sans-serif`;
  ctx.textAlign = 'right';
    for (let i = 0; i <= 5; i++) {
      const y = topPadding + (drawableHeight / 5) * i;
      ctx.beginPath();
      ctx.moveTo(leftPadding, y);
      ctx.lineTo(leftPadding + drawableWidth, y);
      ctx.stroke();

      // Y 轴标签改为由 UI 元素展示，此处不在 Canvas 内绘制
      // const value = maxValue - Math.round((maxValue / 5) * i);
      // const labelX = leftPadding - 8;
      // ctx.fillText(`${value}%`, labelX, y + 5);
    }

    // 绘制折线图
    if (data.length > 1) {
      ctx.strokeStyle = '#00BCD4';
      ctx.lineWidth = 2;
      ctx.beginPath();

      const valueRange = maxValue - minValue;
      for (let i = 0; i < data.length; i++) {
        const x = leftPadding + (drawableWidth / (data.length - 1)) * i;
        const y = topPadding + (1 - (data[i] - minValue) / valueRange) * drawableHeight;

        if (i === 0) {
          ctx.moveTo(x, y);
        } else {
          ctx.lineTo(x, y);
        }
      }
      ctx.stroke();

      // 绘制数据点
      ctx.fillStyle = '#00BCD4';
      for (let i = 0; i < data.length; i++) {
        const x = leftPadding + (drawableWidth / (data.length - 1)) * i;
        const y = topPadding + (1 - (data[i] - minValue) / valueRange) * drawableHeight;

        ctx.beginPath();
        ctx.arc(x, y, 4, 0, 2 * Math.PI);
        ctx.fill();

        // 白色边框
        ctx.strokeStyle = '#FFFFFF';
        ctx.lineWidth = 2;
        ctx.stroke();
      }
    }
  }

  build() {
    Scroll() {
      Column({ space: 20 }) {
        // 头部区域
        Row({ space: 10 }) {
          Text('环境数据曲线图')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF9800')

          Row({ space: 10 }) {
            Text(this.isRealtimeMode ? '实时数据' : '每日数据')
              .fontSize(16)

            Toggle({ type: ToggleType.Switch, isOn: this.isRealtimeMode })
              .selectedColor('#0A59F7')
              .onChange((isOn) => {
                if (isOn) {
                  this.switchToRealtimeMode();
                } else {
                  this.switchToHourlyMode();
                }
              })
          }
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
        .padding({ left: 20, right: 20, top: 20 })

        // 降雨预测图表
        Column({ space: 15 }) {
          Row({ space: 10 }) {
            Text('降雨预测 (%)')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#00BCD4')

            Text('降雨概率')
              .fontSize(14)
              .fontColor('#666')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)

          // 图表区域（Y轴标签由左侧UI展示）
          Row() {
            // 左侧 Y 轴标签列
            Column() {
              Text(this.getRainfallYAxisLabels()[0]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getRainfallYAxisLabels()[1]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getRainfallYAxisLabels()[2]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getRainfallYAxisLabels()[3]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getRainfallYAxisLabels()[4]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getRainfallYAxisLabels()[5]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
            }
            .width(48)
            .height(150)
            .padding({ top: 10, bottom: 24 })
            .justifyContent(FlexAlign.SpaceBetween)

            // 右侧画布
            Stack() {
              Canvas(this.rainfallCanvasRef)
                .width('100%')
                .height(150)
                .backgroundColor('#FFFFFF')
                .onReady(() => {
                  this.setupCanvas(this.rainfallCanvasRef, this.rainfallCanvasSize, 300, 150);
                  this.chartsInitialized = true;
                  this.rainfallHistory = this.generateRainfallPredictionData(this.currentWeather);
                  this.drawRainfallChart();
                })
            }
            .width('100%')
            .height(150)
          }
          .width('100%')
          .height(150)
          .backgroundColor('#FFFFFF')
          .borderRadius(10)
          .shadow({ radius: 4, color: '#00000020' })
          .padding(20)

          // 统计信息
          Row({ space: 20 }) {
            Text(`最大值: ${Math.max(...this.rainfallHistory)}`)
              .fontSize(12)
              .fontColor('#00BCD4')

            Text(`最小值: ${Math.min(...this.rainfallHistory)}`)
              .fontSize(12)
              .fontColor('#00BCD4')

            Text(`平均值: ${(this.rainfallHistory.reduce((a, b) => a + b, 0) / this.rainfallHistory.length).toFixed(1)}`)
              .fontSize(12)
              .fontColor('#00BCD4')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
        }
        .width('100%')
        .backgroundColor('#FFFFFF')
        .borderRadius(10)
        .padding(20)
        .shadow({ radius: 4, color: '#00000020' })

        // 温度图表
        Column({ space: 15 }) {
          Row({ space: 10 }) {
            Text('温度 (°C)')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6600')

            Blank()

            Text(this.isRealtimeMode ? '实时' : '每日')
              .fontSize(14)
              .fontColor('#666')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)

          // 图表区域
          Row() {
            Column() {
              Text(this.getTemperatureYAxisLabels()[0]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getTemperatureYAxisLabels()[1]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getTemperatureYAxisLabels()[2]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getTemperatureYAxisLabels()[3]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getTemperatureYAxisLabels()[4]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getTemperatureYAxisLabels()[5]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
            }
            .width(48)
            .height(150)
            .padding({ top: 10, bottom: 24 })
            .justifyContent(FlexAlign.SpaceBetween)

            Stack() {
              Canvas(this.temperatureCanvasRef)
                .width('100%')
                .height(150)
                .backgroundColor('#FFFFFF')
                .onReady(() => {
                  this.setupCanvas(this.temperatureCanvasRef, this.temperatureCanvasSize, 300, 150);
                  this.drawTemperatureChart();
                })
            }
            .width('100%')
            .height(150)
          }
          .width('100%')
          .height(150)
          .backgroundColor('#FFFFFF')
          .borderRadius(10)
          .shadow({ radius: 4, color: '#00000020' })
          .padding(20)

          // 统计信息
          Row({ space: 20 }) {
            Text(`最大值: ${Math.max(...this.temperatureHistory)}`)
              .fontSize(12)
              .fontColor('#FF6600')

            Text(`最小值: ${Math.min(...this.temperatureHistory)}`)
              .fontSize(12)
              .fontColor('#FF6600')

            Text(`平均值: ${(this.temperatureHistory.reduce((a, b) => a + b, 0) / this.temperatureHistory.length).toFixed(1)}`)
              .fontSize(12)
              .fontColor('#FF6600')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
        }
        .width('100%')
        .backgroundColor('#FFFFFF')
        .borderRadius(10)
        .padding(20)
        .shadow({ radius: 4, color: '#00000020' })

        // 湿度图表
        Column({ space: 15 }) {
          Row({ space: 10 }) {
            Text('湿度 (%)')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#007DFF')

            Text(this.isRealtimeMode ? '实时' : '每日')
              .fontSize(14)
              .fontColor('#666')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)

          // 图表区域
          Row() {
            Column() {
              Text(this.getHumidityYAxisLabels()[0]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getHumidityYAxisLabels()[1]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getHumidityYAxisLabels()[2]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getHumidityYAxisLabels()[3]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getHumidityYAxisLabels()[4]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getHumidityYAxisLabels()[5]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
            }
            .width(48)
            .height(150)
            .padding({ top: 10, bottom: 24 })
            .justifyContent(FlexAlign.SpaceBetween)

            Stack() {
              Canvas(this.humidityCanvasRef)
                .width('100%')
                .height(150)
                .backgroundColor('#FFFFFF')
                .onReady(() => {
                  this.setupCanvas(this.humidityCanvasRef, this.humidityCanvasSize, 300, 150);
                  this.drawHumidityChart();
                })
            }
            .width('100%')
            .height(150)
          }
          .width('100%')
          .height(150)
          .backgroundColor('#FFFFFF')
          .borderRadius(10)
          .shadow({ radius: 4, color: '#00000020' })
          .padding(20)

          // 统计信息
          Row({ space: 20 }) {
            Text(`最大值: ${Math.max(...this.humidityHistory)}`)
              .fontSize(12)
              .fontColor('#007DFF')

            Text(`最小值: ${Math.min(...this.humidityHistory)}`)
              .fontSize(12)
              .fontColor('#007DFF')

            Text(`平均值: ${(this.humidityHistory.reduce((a, b) => a + b, 0) / this.humidityHistory.length).toFixed(1)}`)
              .fontSize(12)
              .fontColor('#007DFF')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
        }
        .width('100%')
        .backgroundColor('#FFFFFF')
        .borderRadius(10)
        .padding(20)
        .shadow({ radius: 4, color: '#00000020' })

        // 光照强度图表
        Column({ space: 15 }) {
          Row({ space: 10 }) {
            Text('光照强度 (lux)')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFAA00')

            Text(this.isRealtimeMode ? '实时' : '每日')
              .fontSize(14)
              .fontColor('#666')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)

          // 图表区域
          Row() {
            Column() {
              Text(this.getIlluminationYAxisLabels()[0]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getIlluminationYAxisLabels()[1]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getIlluminationYAxisLabels()[2]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getIlluminationYAxisLabels()[3]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getIlluminationYAxisLabels()[4]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
              Text(this.getIlluminationYAxisLabels()[5]).fontSize(12).fontColor('#666').textAlign(TextAlign.End)
            }
            .width(56)
            .height(150)
            .padding({ top: 10, bottom: 24 })
            .justifyContent(FlexAlign.SpaceBetween)

            Stack() {
              Canvas(this.illuminationCanvasRef)
                .width('100%')
                .height(150)
                .backgroundColor('#FFFFFF')
                .onReady(() => {
                  this.setupCanvas(this.illuminationCanvasRef, this.illuminationCanvasSize, 300, 150);
                  this.drawIlluminationChart();
                })
            }
            .width('100%')
            .height(150)
          }
          .width('100%')
          .height(150)
          .backgroundColor('#FFFFFF')
          .borderRadius(10)
          .shadow({ radius: 4, color: '#00000020' })
          .padding(20)

          // 统计信息
          Row({ space: 20 }) {
            Text(`最大值: ${Math.max(...this.illuminationHistory)}`)
              .fontSize(12)
              .fontColor('#FFAA00')

            Text(`最小值: ${Math.min(...this.illuminationHistory)}`)
              .fontSize(12)
              .fontColor('#FFAA00')

            Text(`平均值: ${(this.illuminationHistory.reduce((a, b) => a + b, 0) / this.illuminationHistory.length).toFixed(1)}`)
              .fontSize(12)
              .fontColor('#FFAA00')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
        }
        .width('100%')
        .backgroundColor('#FFFFFF')
        .borderRadius(10)
        .padding(20)
        .shadow({ radius: 4, color: '#00000020' })
        
        // 跳转到数据预览页面的按钮
        Button('查看详细数据')
          .width('80%')
          .height(45)
          .fontSize(16)
          .backgroundColor('#4CAF50')
          .borderRadius(22)
          .margin({ top: 30, bottom: 20 })
          .onClick(async () => {
            try {
              // 获取全部数据库数据
              const allData = await CloudDBService.queryCrop();
              console.log(`[TotalPage] 获取到全部数据，共${allData ? allData.length : 0}条`);

              // 传递数据到TotalPagePreview页面
              router.pushUrl({
                url: 'pages/TotalPagePreview',
                params: {
                  allSensorData: JSON.stringify(allData || [])
                }
              }).catch((err: Error) => {
                console.error('跳转失败:', err.message);
              });
            } catch (error) {
              console.error('[TotalPage] 获取数据失败:', error);
              // 如果获取失败，仍跳转页面但不传递数据
              router.pushUrl({
                url: 'pages/TotalPagePreview'
              }).catch((err: Error) => {
                console.error('跳转失败:', err.message);
              });
            }
          })
      }
      .width('100%')
      .padding({ top: 20, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}
