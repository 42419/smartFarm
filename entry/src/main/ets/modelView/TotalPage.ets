import { SmartFarm } from '../model/SmartFarm'
import router from '@ohos.router'
import { CloudDBService } from '../service/CloudDBService'
import { sensor_data } from '../model/sensor_data'
import {
  drawTemperatureChart,
  drawHumidityChart,
  drawIlluminationChart,
  drawRainfallChart,
  CanvasSize
} from '../components/ChartDrawer'

// 扩展Canvas尺寸接口，添加缩放状态标记
interface ExtendedCanvasSize extends CanvasSize {
  scaled?: boolean;  // 是否已按设备像素比缩放
}

// 小时数据接口：存储各类传感器的小时级数据
interface HourlyData {
  temperature: number[];   // 温度数据数组
  humidity: number[];      // 湿度数据数组
  illumination: number[];  // 光照数据数组
  rainfall: number[];      // 降雨量数据数组
}

// 数据总览页面组件
@Component
export struct TotalPage {
  // 静态方法：供其他组件调用来更新天气状态
  static updateWeatherFromExternal(weather: string): void {
    console.log('外部天气更新:', weather);
  }

  @Consume smartFarm: SmartFarm;  // 农场数据模型
  @StorageLink("token") token: string = "";  // 认证令牌
  @StorageLink("currentWeather") @Watch('onWeatherChange') currentWeather: string = '晴';  // 当前天气状态
  
  // Canvas绘图上下文引用
  private temperatureCanvasRef = new CanvasRenderingContext2D();    // 温度图表画布
  private humidityCanvasRef = new CanvasRenderingContext2D();       // 湿度图表画布
  private illuminationCanvasRef = new CanvasRenderingContext2D();   // 光照图表画布
  private rainfallCanvasRef = new CanvasRenderingContext2D();       // 降雨量图表画布
  
  // Canvas尺寸与设备像素比信息（CSS像素为主，绘制时会按DPR缩放）
  private temperatureCanvasSize: ExtendedCanvasSize = { width: 300, height: 150, dpr: 1 };
  private humidityCanvasSize: ExtendedCanvasSize = { width: 300, height: 150, dpr: 1 };
  private illuminationCanvasSize: ExtendedCanvasSize = { width: 300, height: 150, dpr: 1 };
  private rainfallCanvasSize: ExtendedCanvasSize = { width: 300, height: 150, dpr: 1 };
  
  // 历史数据记录（用于图表显示）
  @State temperatureHistory: Array<number> = [];    // 温度历史记录
  @State humidityHistory: Array<number> = [];       // 湿度历史记录
  @State illuminationHistory: Array<number> = [];   // 光照历史记录
  @State rainfallHistory: Array<number> = [];       // 降雨量历史记录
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
    // 测试不同天气条件下的降雨预测数据
    this.testRainfallData();
  }

  // 监听天气数据变化
  onWeatherChange() {
    // 当天气数据变化时，更新降雨预测
    this.rainfallHistory = this.generateRainfallPredictionData(this.currentWeather);
    this.updateRainfallChartOnly();
    console.log(`天气变化为: ${this.currentWeather}，降雨预测数据已更新`);
  }

  // 测试不同天气条件下的降雨预测数据
  private testRainfallData() {
    const weatherTypes = ['晴', '多云', '阴', '小雨', '大雨'];
    weatherTypes.forEach(weather => {
      const data = this.generateRainfallPredictionData(weather);
      console.log(`${weather}天气下的降雨预测数据:`, data);
      console.log(`最大值: ${Math.max(...data)}%, 最小值: ${Math.min(...data)}%, 平均值: ${(data.reduce((a, b) => a + b,
        0) / data.length).toFixed(1)}%`);
    });
  }

  async aboutToDisappear(): Promise<void> {
    // 清理定时器
    if (this.dataUpdateInterval !== -1) {
      clearInterval(this.dataUpdateInterval);
    }
  }

  // 初始化历史数据数组
  private initializeHistoryData(): void {
    // 清空现有数据并初始化10个数据点，用于图表显示
    this.temperatureHistory = [];
    this.humidityHistory = [];
    this.illuminationHistory = [];
    this.rainfallHistory = [];

    // 初始化10个零值数据点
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
    // 生成最近7天的日期列表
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
    // 从数据库查询实际有数据的日期（确保显示真实可用日期）
    await this.queryAvailableDates();
  }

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

    // 将数据存储到当前页面状态（数据由数据库实时提供）
    this.temperatureHistory = dailyTemperatures;
    this.humidityHistory = dailyHumidity;
    this.illuminationHistory = dailyIllumination;

    console.log(`[extractDailyDataFromDate] 提取的24小时数据(${targetDate}): 温度范围[${Math.min(...dailyTemperatures)}-${Math.max(...dailyTemperatures)}], 湿度范围[${Math.min(...dailyHumidity)}-${Math.max(...dailyHumidity)}], 光照范围[${Math.min(...dailyIllumination)}-${Math.max(...dailyIllumination)}]`);
  }

  // 安全获取item属性值的辅助方法
  private getItemValue(item: sensor_data, key: string, defaultValue: string | number = ''): string | number {
    if (!item) {
      return defaultValue;
    }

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

  // 根据 min/max 生成 Y 轴刻度标签（包含 endpoints，count 默认为5分格 -> 6个标签）
  private getYAxisLabelsFromRange(minValue: number, maxValue: number, segments: number = 5,
    unit: string = ''): string[] {
    const labels: string[] = [];
    const range = (maxValue - minValue) || 1;
    for (let i = 0; i <= segments; i++) {
      const v = maxValue - (range / segments) * i;
      // 对百分比显示整数，对其他值保留一位小数
      if (unit === '%') {
        labels.push(`${Math.round(v)}${unit}`);
      } else if (unit === 'lux') {
        // 光照显示为整数或带 k
        if (v >= 1000) {
          labels.push(`${(v / 1000).toFixed(1)}k`);
        } else {
          labels.push(`${Math.round(v)}`);
        }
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
    return this.getYAxisLabelsFromRange(0, 100, 5, '%');
  }

  // 根据选择的日期获取数据
  private async loadDataByDate(date: string): Promise<void> {
    if (!date) {
      return;
    }

    try {
      // 实时从数据库查询指定日期的24小时数据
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
    } else if (weatherLower.includes('晴') || weatherLower.includes('sunny') || weatherLower.includes('clear') ||
    weatherLower.includes('sun')) {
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
      // 添加一些时间变化趋势
      const trend = Math.sin(i * 0.3) * 2;
      const randomVariation = (Math.random() - 0.5) * variation * 2;
      let rainfall = baseRainfall + trend + randomVariation;

      // 确保降雨概率在0-100%范围内
      rainfall = Math.max(0, Math.min(100, rainfall));

      result.push(Math.round(rainfall));
    }
    return result;
  }

  // 从SmartFarm获取最新数据并更新历史记录
  private updateDataFromSmartFarm(): void {
    // 获取最新数据
    const temp = this.smartFarm.temperature ? parseFloat(this.smartFarm.temperature) : 0;
    const humidity = this.smartFarm.airHumidity ? parseFloat(this.smartFarm.airHumidity) : 0;
    const illumination = this.smartFarm.illumination ? parseFloat(this.smartFarm.illumination) : 0;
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

    // 更新图表
    this.updateCharts();
  }

  // 初始化并适配 Canvas，使其按 devicePixelRatio 缩放，只执行一次 scale
  private setupCanvas(ctx: CanvasRenderingContext2D, sizeStore: ExtendedCanvasSize, defaultCssWidth = 300,
    defaultCssHeight = 150): void {
    try {
      const dpr = 1; // 使用固定值避免类型错误
      sizeStore.width = Math.max(1, Math.floor(defaultCssWidth));
      sizeStore.height = Math.max(1, Math.floor(defaultCssHeight));
      sizeStore.dpr = dpr;

      if (!sizeStore.scaled) {
        try {
          ctx.scale(sizeStore.dpr, sizeStore.dpr);
          sizeStore.scaled = true;
        } catch (e) {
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

  // 绘制温度图表（使用封装的绘图组件）
  private drawTemperatureChart(): void {
    const ctx = this.temperatureCanvasRef;
    if (!ctx) {
      return;
    }

    const canvasWidth =
      (this.temperatureCanvasSize && this.temperatureCanvasSize.width) ? this.temperatureCanvasSize.width : 300;
    const canvasHeight =
      (this.temperatureCanvasSize && this.temperatureCanvasSize.height) ? this.temperatureCanvasSize.height : 150;

    // 根据模式决定显示的数据
    let displayData: number[];
    if (this.isRealtimeMode) {
      // 实时模式：显示最近12个数据点
      displayData = this.temperatureHistory.length > 12 ? this.temperatureHistory.slice(-12) : this.temperatureHistory;
    } else {
      // 每日模式：显示24小时数据
      displayData = this.temperatureHistory;
    }

    // 使用封装的温度图表绘制函数
    drawTemperatureChart(ctx, canvasWidth, canvasHeight, displayData);
  }

  // 绘制湿度图表（使用封装的绘图组件）
  private drawHumidityChart(): void {
    const ctx = this.humidityCanvasRef;
    if (!ctx) {
      return;
    }

    const canvasWidth =
      (this.humidityCanvasSize && this.humidityCanvasSize.width) ? this.humidityCanvasSize.width : 300;
    const canvasHeight =
      (this.humidityCanvasSize && this.humidityCanvasSize.height) ? this.humidityCanvasSize.height : 150;

    // 根据模式决定显示的数据
    let displayData: number[];
    if (this.isRealtimeMode) {
      // 实时模式：显示最近12个数据点
      displayData = this.humidityHistory.length > 12 ? this.humidityHistory.slice(-12) : this.humidityHistory;
    } else {
      // 每日模式：显示24小时数据
      displayData = this.humidityHistory;
    }

    // 使用封装的湿度图表绘制函数
    drawHumidityChart(ctx, canvasWidth, canvasHeight, displayData);
  }

  // 绘制光照强度图表
  // 绘制光照图表（使用封装的绘图组件）
  private drawIlluminationChart(): void {
    const ctx = this.illuminationCanvasRef;
    if (!ctx) {
      return;
    }

    const canvasWidth =
      (this.illuminationCanvasSize && this.illuminationCanvasSize.width) ? this.illuminationCanvasSize.width : 300;
    const canvasHeight =
      (this.illuminationCanvasSize && this.illuminationCanvasSize.height) ? this.illuminationCanvasSize.height : 150;

    // 根据模式决定显示的数据
    let displayData: number[];
    if (this.isRealtimeMode) {
      // 实时模式：显示最近12个数据点
      displayData =
        this.illuminationHistory.length > 12 ? this.illuminationHistory.slice(-12) : this.illuminationHistory;
    } else {
      // 每日模式：显示24小时数据
      displayData = this.illuminationHistory;
    }

    // 使用封装的光照图表绘制函数
    drawIlluminationChart(ctx, canvasWidth, canvasHeight, displayData);
  }

  // 绘制降雨预测图表（使用封装的绘图组件）
  private drawRainfallChart(): void {
    const ctx = this.rainfallCanvasRef;
    if (!ctx) {
      return;
    }

    const canvasWidth =
      (this.rainfallCanvasSize && this.rainfallCanvasSize.width) ? this.rainfallCanvasSize.width : 300;
    const canvasHeight =
      (this.rainfallCanvasSize && this.rainfallCanvasSize.height) ? this.rainfallCanvasSize.height : 150;

    // 使用封装的降雨图表绘制函数
    drawRainfallChart(ctx, canvasWidth, canvasHeight, this.rainfallHistory);
  }

  build() {
    Scroll() {
      Column({ space: 20 }) {
        // 头部区域
        Row({ space: 10 }) {
          Text('环境数据曲线图')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.huawei_orange'))

          Row({ space: 10 }) {
            Text(this.isRealtimeMode ? '实时数据' : '每日数据')
              .fontSize(16)

            Toggle({ type: ToggleType.Switch, isOn: this.isRealtimeMode })
              .selectedColor($r('app.color.secondary'))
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
              .fontColor($r('app.color.huawei_cyan'))

            Text('降雨概率')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)

          // 图表区域
          Row() {
            Stack() {
              Canvas(this.rainfallCanvasRef)
                .width('100%')
                .height(150)
                .backgroundColor($r('app.color.card_background_light'))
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
          .backgroundColor($r('app.color.card_background_light'))
          .borderRadius(10)
          .shadow({ radius: 4, color: $r('app.color.shadow_light') })
          .padding(20)

          // 统计信息
          Row({ space: 20 }) {
            Text(`最大值: ${Math.max(...this.rainfallHistory)}`)
              .fontSize(12)
              .fontColor($r('app.color.huawei_cyan'))

            Text(`最小值: ${Math.min(...this.rainfallHistory)}`)
              .fontSize(12)
              .fontColor($r('app.color.huawei_cyan'))

            Text(`平均值: ${(this.rainfallHistory.reduce((a, b) => a + b, 0) /
            this.rainfallHistory.length).toFixed(1)}`)
              .fontSize(12)
              .fontColor($r('app.color.huawei_cyan'))
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
        }
        .width('100%')
        .backgroundColor($r('app.color.card_background_light'))
        .borderRadius(10)
        .padding(20)
        .shadow({ radius: 4, color: $r('app.color.shadow_light') })

        // 温度图表
        Column({ space: 15 }) {
          Row({ space: 10 }) {
            Text('温度 (°C)')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.huawei_temperature'))

            Blank()

            Text(this.isRealtimeMode ? '实时' : '每日')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)

          // 图表区域
          Row() {
            Stack() {
              Canvas(this.temperatureCanvasRef)
                .width('100%')
                .height(150)
                .backgroundColor($r('app.color.card_background_light'))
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
          .backgroundColor($r('app.color.card_background_light'))
          .borderRadius(10)
          .shadow({ radius: 4, color: $r('app.color.shadow_light') })
          .padding(20)

          // 统计信息
          Row({ space: 20 }) {
            Text(`最大值: ${Math.max(...this.temperatureHistory)}`)
              .fontSize(12)
              .fontColor($r('app.color.huawei_temperature'))

            Text(`最小值: ${Math.min(...this.temperatureHistory)}`)
              .fontSize(12)
              .fontColor($r('app.color.huawei_temperature'))

            Text(`平均值: ${(this.temperatureHistory.reduce((a, b) => a + b, 0) /
            this.temperatureHistory.length).toFixed(1)}`)
              .fontSize(12)
              .fontColor($r('app.color.huawei_temperature'))
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
        }
        .width('100%')
        .backgroundColor($r('app.color.card_background_light'))
        .borderRadius(10)
        .padding(20)
        .shadow({ radius: 4, color: $r('app.color.shadow_light') })

        // 湿度图表
        Column({ space: 15 }) {
          Row({ space: 10 }) {
            Text('湿度 (%)')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.huawei_humidity'))

            Text(this.isRealtimeMode ? '实时' : '每日')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)

          // 图表区域
          Row() {
            Stack() {
              Canvas(this.humidityCanvasRef)
                .width('100%')
                .height(150)
                .backgroundColor($r('app.color.card_background_light'))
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
          .backgroundColor($r('app.color.card_background_light'))
          .borderRadius(10)
          .shadow({ radius: 4, color: $r('app.color.shadow_light') })
          .padding(20)

          // 统计信息
          Row({ space: 20 }) {
            Text(`最大值: ${Math.max(...this.humidityHistory)}`)
              .fontSize(12)
              .fontColor($r('app.color.huawei_humidity'))

            Text(`最小值: ${Math.min(...this.humidityHistory)}`)
              .fontSize(12)
              .fontColor($r('app.color.huawei_humidity'))

            Text(`平均值: ${(this.humidityHistory.reduce((a, b) => a + b, 0) /
            this.humidityHistory.length).toFixed(1)}`)
              .fontSize(12)
              .fontColor($r('app.color.huawei_humidity'))
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
        }
        .width('100%')
        .backgroundColor($r('app.color.card_background_light'))
        .borderRadius(10)
        .padding(20)
        .shadow({ radius: 4, color: $r('app.color.shadow_light') })

        // 光照强度图表
        Column({ space: 15 }) {
          Row({ space: 10 }) {
            Text('光照强度 (lux)')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.huawei_illumination'))

            Text(this.isRealtimeMode ? '实时' : '每日')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)

          // 图表区域
          Row() {
            Stack() {
              Canvas(this.illuminationCanvasRef)
                .width('100%')
                .height(150)
                .backgroundColor($r('app.color.card_background_light'))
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
          .backgroundColor($r('app.color.card_background_light'))
          .borderRadius(10)
          .shadow({ radius: 4, color: $r('app.color.shadow_light') })
          .padding(20)

          // 统计信息
          Row({ space: 20 }) {
            Text(`最大值: ${Math.max(...this.illuminationHistory)}`)
              .fontSize(12)
              .fontColor($r('app.color.huawei_illumination'))

            Text(`最小值: ${Math.min(...this.illuminationHistory)}`)
              .fontSize(12)
              .fontColor($r('app.color.huawei_illumination'))

            Text(`平均值: ${(this.illuminationHistory.reduce((a, b) => a + b, 0) /
            this.illuminationHistory.length).toFixed(1)}`)
              .fontSize(12)
              .fontColor($r('app.color.huawei_illumination'))
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
        }
        .width('100%')
        .backgroundColor($r('app.color.card_background_light'))
        .borderRadius(10)
        .padding(20)
        .shadow({ radius: 4, color: $r('app.color.shadow_light') })

        // 跳转到数据预览页面的按钮
        Button('查看详细数据')
          .width('80%')
          .height(45)
          .fontSize(16)
          .backgroundColor($r('app.color.success'))
          .borderRadius(22)
          .margin({ top: 30, bottom: 20 })
          .clickEffect({ level: ClickEffectLevel.HEAVY })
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
          .backgroundColor($r('app.color.page_background'))
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
        }
      }
