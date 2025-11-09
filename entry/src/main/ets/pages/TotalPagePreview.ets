import { CloudDBService } from '../service/CloudDBService';
import { sensor_data } from '../model/sensor_data';
import router from '@ohos.router';
// import { CanvasRenderingContext2D } from '@ohos/util';

// 定义每小时数据接口
interface HourlyData {
  temperature: number[];
  humidity: number[];
  illumination: number[];
}
// import { Color, Progress, LoadingProgress } from '@ohos.prompt';

// 定义画布相关类型
type CanvasContext = CanvasRenderingContext2D;

// 定义日期选择器选项的接口
interface DateSelectOption {
  value: string;
  text: string;
}

// 明确列出的普通数据记录类型（避免使用索引签名或内联对象类型）
interface PlainSensorRecord {
  temperature?: number | string;
  humidity?: number | string;
  light_intensity?: number | string;
  lightIntensity?: number | string;
  rec_time?: string;
  recTime?: string;
}


@Entry
@Component
struct TotalPagePreview {
  // 画布相关
  private temperatureCanvasRef: CanvasContext | undefined = undefined;
  private humidityCanvasRef: CanvasContext | undefined = undefined;
  private illuminationCanvasRef: CanvasContext | undefined = undefined;
  private chartsInitialized: boolean = false;

  // 状态管理
  @State sensorDataList: sensor_data[] = [];
  @State dateOptions: DateSelectOption[] = [];
  @State searchKey: string = '';
  @State isLoading: boolean = false;
  @State toastMessage: string = '';
  @State showToast: boolean = false;
  @State selectedDate: string = '';
  @State availableDates: string[] = [];

  // 页面加载时初始化数据库并查询数据
  async aboutToAppear() {
    // 优先通过 CloudDBService 初始化并查询数据库中的数据（不要直接使用导出的 JSON）
    const initSuccess = await CloudDBService.init(getContext(this));
    if (initSuccess) {
      // 从数据库查询并初始化页面数据
      await this.querySensorData();
      // 更新可用日期
      this.updateAvailableDates();
      // 默认选择最新日期并提取数据
      if (this.availableDates.length > 0) {
        this.selectedDate = this.availableDates[this.availableDates.length - 1];
        this.extractDailyData(this.selectedDate);
      }
    } else {
      this.showToastMessage('数据库初始化失败');
    }
  }

  // 页面消失时关闭数据库连接
  async aboutToDisappear() {
  }

  // 查询传感器数据列表
  async querySensorData() {
    this.isLoading = true;
    try {
      // 调用CloudDBService查询传感器数据
      // 当searchKey为空时，查询所有数据
      console.log(`[querySensorData] 开始查询，searchKey: "${this.searchKey}"`);
      const searchKeyStr = this.searchKey.trim();
      const result = await CloudDBService.queryCrop(searchKeyStr);

      // 确保结果是数组类型
      if (Array.isArray(result)) {
        this.sensorDataList = result;
        console.log(`[querySensorData] 查询成功，返回${result.length}条数据`);
        // 提取每日24小时数据
        this.extractDailyData();
      } else {
        this.sensorDataList = [];
        console.warn('[querySensorData] 查询结果不是数组');
      }

      this.isLoading = false;

      if (this.sensorDataList.length === 0) {
        if (searchKeyStr) {
          this.showToastMessage('未找到匹配的记录');
        } else {
          this.showToastMessage('暂无数据');
        }
      }
    } catch (err) {
      this.isLoading = false;
      const errorMessage = err instanceof Error ? err.message : String(err);
      console.error(`[querySensorData] 查询异常: ${errorMessage}`);
      this.showToastMessage('查询失败：' + errorMessage);
    }
  }

  // 提取每日24小时数据
  private extractDailyData(targetDate?: string) {
    // 初始化24小时数据数组
    const dailyTemperatures: number[] = new Array(24).fill(0);
    const dailyHumidity: number[] = new Array(24).fill(0);
    const dailyIllumination: number[] = new Array(24).fill(0);
    const hourCounts: number[] = new Array(24).fill(0);

    // 遍历所有数据，按小时分组
  this.sensorDataList.forEach((item: sensor_data) => {
      const recTime = this.getItemValue(item, 'rec_time', '') as string;
      if (recTime) {
        // 从时间字符串中提取日期和小时 (格式: "YYYY-MM-DD HH:mm:ss")
        const dateStr = recTime.substring(0, 10);
        const hour = parseInt(recTime.substring(11, 13));

        // 如果指定了目标日期，只处理该日期的数据
        if (targetDate && dateStr !== targetDate) {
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

    // 将数据存储到全局状态中，供TotalPage使用
    const storageKeyPrefix = targetDate ? `daily_${targetDate}_` : 'daily_';
    AppStorage.SetOrCreate(`${storageKeyPrefix}TemperatureData`, dailyTemperatures);
    AppStorage.SetOrCreate(`${storageKeyPrefix}HumidityData`, dailyHumidity);
    AppStorage.SetOrCreate(`${storageKeyPrefix}IlluminationData`, dailyIllumination);

    // 如果没有指定日期，同时存储到默认键值，保持向后兼容
    if (!targetDate) {
      AppStorage.SetOrCreate('dailyTemperatureData', dailyTemperatures);
      AppStorage.SetOrCreate('dailyHumidityData', dailyHumidity);
      AppStorage.SetOrCreate('dailyIlluminationData', dailyIllumination);
    }

    console.log(`[extractDailyData] 提取的24小时数据(${targetDate || '默认'}): 温度范围[${Math.min(...dailyTemperatures)}-${Math.max(...dailyTemperatures)}], 湿度范围[${Math.min(...dailyHumidity)}-${Math.max(...dailyHumidity)}], 光照范围[${Math.min(...dailyIllumination)}-${Math.max(...dailyIllumination)}]`);
  }

  // 从 AppStorage 中加载可用日期，并设置为当前选中日期（默认最新）
  private loadAvailableDatesFromStorage() {
    const storedDates = AppStorage.Get('availableDates') as string[] || [];
    this.availableDates = storedDates;
    if (this.availableDates && this.availableDates.length > 0) {
      // 默认选择最后一个（最新）日期
      const latest = this.availableDates[this.availableDates.length - 1];
      this.selectedDate = latest;
      // 查询并提取最新日期的数据
      this.queryAndExtractDataByDate(latest);
    }
  }

  // 按日期查询数据并提取
  private queryAndExtractDataByDate(date: string) {
    // 格式化日期为YYYY-MM-DD
    const formattedDate = this.formatDate(date);

    // 查询指定日期的数据
    this.querySensorDataByDate(formattedDate).then(() => {
      // 提取该日期的24小时数据
      this.extractDailyData(formattedDate);

      // 更新可用日期列表
      this.updateAvailableDates();
    }).catch((err: Error) => {
      console.error(`[queryAndExtractDataByDate] 查询日期${formattedDate}数据失败:`, err);
      this.showToastMessage(`查询${formattedDate}数据失败`);
    });
  }

  // 按日期查询传感器数据
  private async querySensorDataByDate(date: string) {
    this.isLoading = true;

    try {
      // 构建查询条件，查询指定日期的数据
      const queryCondition = `rec_time LIKE '${date}%'`;

      // 使用CloudDBService查询指定日期的数据
      const result = await CloudDBService.queryCrop(queryCondition);

      if (result && result.length > 0) {
        this.sensorDataList = result;
        console.log(`[querySensorDataByDate] 查询到${date}的数据，共${result.length}条`);
      } else {
        this.sensorDataList = [];
        console.log(`[querySensorDataByDate] 未查询到${date}的数据`);
      }

      this.isLoading = false;
    } catch (err) {
      this.isLoading = false;
      const errorMessage = err instanceof Error ? err.message : String(err);
      console.error(`[querySensorDataByDate] 查询异常: ${errorMessage}`);
      this.showToastMessage('查询失败：' + errorMessage);
    }
  }

  // 格式化日期为YYYY-MM-DD
  private formatDate(date: string): string {
    // 如果已经是YYYY-MM-DD格式，直接返回
    if (/^\d{4}-\d{2}-\d{2}$/.test(date)) {
      return date;
    }

    // 尝试解析其他格式的日期
    const parsedDate = new Date(date);
    if (isNaN(parsedDate.getTime())) {
      return date; // 无法解析，返回原始值
    }

    const year = parsedDate.getFullYear();
    const month = String(parsedDate.getMonth() + 1).padStart(2, '0');
    const day = String(parsedDate.getDate()).padStart(2, '0');

    return `${year}-${month}-${day}`;
  }

  // 更新可用日期列表
  private updateAvailableDates() {
    // 从AppStorage获取已存储的日期列表
    const storedDates = AppStorage.Get('availableDates') as string[] || [];

    // 获取当前数据的日期
    const dataDates = new Set<string>();
  this.sensorDataList.forEach((item: sensor_data) => {
      const recTime = this.getItemValue(item, 'rec_time', '') as string;
      if (recTime) {
        const dateStr = recTime.substring(0, 10);
        dataDates.add(dateStr);
      }
    });

    // 合并日期列表
    const allDates: string[] = [];
    // 添加存储的日期
    for (let i = 0; i < storedDates.length; i++) {
      if (allDates.indexOf(storedDates[i]) === -1) {
        allDates.push(storedDates[i]);
      }
    }
    // 添加数据中的日期
    const dataDatesArray = Array.from(dataDates);
    for (let i = 0; i < dataDatesArray.length; i++) {
      if (allDates.indexOf(dataDatesArray[i]) === -1) {
        allDates.push(dataDatesArray[i]);
      }
    }

    // 按日期排序
    allDates.sort();

    // 存储到AppStorage
    AppStorage.SetOrCreate('availableDates', allDates);

    // 更新组件状态中的可用日期和选项
    this.availableDates = allDates;
    this.dateOptions = allDates.map(date => {
      const option: DateSelectOption = {
        value: date,
        text: date
      };
      return option;
    });

    // 如果当前没有选中日期，则默认设置为最新日期
    if (!this.selectedDate && allDates.length > 0) {
      this.selectedDate = allDates[allDates.length - 1];
    }

    console.log(`[updateAvailableDates] 更新可用日期列表: ${allDates.join(', ')}`);
  }

  // 显示提示信息
  private showToastMessage(message: string) {
    this.toastMessage = message;
    this.showToast = true;
    // 使用clearTimeout防止多次点击导致的问题
    setTimeout(() => {
      this.showToast = false;
    }, 2000);
  }

  // 安全获取item属性值的辅助方法（使用显式字段访问，兼容 ORM getter 或 PlainSensorRecord）
  private getItemValue(item: sensor_data | PlainSensorRecord | null, key: string, defaultValue: string | number = ''): string | number {
    if (!item) return defaultValue;

    let value: string | number | undefined = undefined;
    try {
      // 优先尝试 ORM getter
      if (item instanceof Object && typeof (item as sensor_data).getTemperature === 'function') {
        const orm = item as sensor_data;
        switch (key) {
          case 'temperature':
            value = orm.getTemperature();
            break;
          case 'humidity':
            value = orm.getHumidity();
            break;
          case 'light_intensity':
          case 'lightIntensity':
            value = orm.getLight_intensity();
            break;
          case 'rec_time':
            value = orm.getRec_time();
            break;
          default:
            value = undefined;
        }
      } else {
        // 普通 POJO，显式读取字段（避免动态索引/hasOwnProperty）
        const record = item as PlainSensorRecord;
        switch (key) {
          case 'temperature':
            value = record.temperature !== undefined ? record.temperature : undefined;
            break;
          case 'humidity':
            value = record.humidity !== undefined ? record.humidity : undefined;
            break;
          case 'light_intensity':
            value = record.light_intensity !== undefined ? record.light_intensity : (record.lightIntensity !== undefined ? record.lightIntensity : undefined);
            break;
          case 'lightIntensity':
            value = record.lightIntensity !== undefined ? record.lightIntensity : (record.light_intensity !== undefined ? record.light_intensity : undefined);
            break;
          case 'rec_time':
            value = record.rec_time !== undefined ? record.rec_time : (record.recTime !== undefined ? record.recTime : undefined);
            break;
          default:
            value = undefined;
        }
      }
    } catch (e) {
      // ignore
    }

    // 对于数字类型，确保返回数字
    if (['temperature', 'humidity', 'light_intensity', 'lightIntensity'].indexOf(key) >= 0) {
      if (typeof value === 'number') return value;
      const n = Number(String(value));
      return !isNaN(n) && n !== 0 ? n : (defaultValue as number);
    }

    return value !== undefined ? String(value) : (defaultValue as string);
  }

  // 当用户从下拉框中选择日期
  private onDateSelected(date: string) {
    if (!date) return;
    this.selectedDate = date;
    // 由于已经加载了所有数据，这里只需要重新提取对应日期的数据即可
    this.extractDailyData(date);
    // 更新图表显示
    this.updateCharts();
  }

  // 从 AppStorage 中读取某日的24小时数据数组（带回退）
  private getDailyArray(date: string, suffix: 'TemperatureData' | 'HumidityData' | 'IlluminationData'): number[] {
    if (date) {
      const arr = AppStorage.Get(`daily_${date}_${suffix}`) as number[];
      if (Array.isArray(arr) && arr.length === 24) return arr;
    }
    // 回退到默认键
    let fallback = 'dailyTemperatureData';
    if (suffix === 'TemperatureData') fallback = 'dailyTemperatureData';
    else if (suffix === 'HumidityData') fallback = 'dailyHumidityData';
    else if (suffix === 'IlluminationData') fallback = 'dailyIlluminationData';
    const fallbackArr = AppStorage.Get(fallback) as number[];
    return Array.isArray(fallbackArr) ? fallbackArr : new Array(24).fill(0);
  }

  // 获取最新一条记录（避免在 UI 中直接用索引）
  private getLatestItem(): sensor_data | null {
    if (this.sensorDataList && this.sensorDataList.length > 0) {
      return this.sensorDataList[0];
    }
    return null;
  }

  // 计算数组平均值（忽略0）
  private computeAvgFromArray(arr: number[]): number {
    if (!arr || arr.length === 0) return 0;
    const vals: number[] = [];
    for (let i = 0; i < arr.length; i++) {
      const v = arr[i];
      if (typeof v === 'number' && v !== 0) {
        vals.push(v);
      }
    }
    if (vals.length === 0) return 0;
    let sum = 0;
    for (let i = 0; i < vals.length; i++) sum += vals[i];
    return Math.round((sum / vals.length) * 10) / 10;
  }

  private getDailyAvgTemp(date: string): number {
    return this.computeAvgFromArray(this.getDailyArray(date, 'TemperatureData'));
  }

  private getDailyAvgHum(date: string): number {
    return this.computeAvgFromArray(this.getDailyArray(date, 'HumidityData'));
  }

  private getDailyAvgIllum(date: string): number {
    return this.computeAvgFromArray(this.getDailyArray(date, 'IlluminationData'));
  }

  // 返回前6小时简要字符串
  private getHourlySummaryString(date: string): string {
    const temps = this.getDailyArray(date, 'TemperatureData');
    const parts: string[] = [];
    for (let i = 0; i < Math.min(6, temps.length); i++) {
      parts.push(i + 'h:' + temps[i]);
    }
    return parts.join(' | ');
  }

  // 绘制温度图表
  private drawTemperatureChart(): void {
    const ctx = this.temperatureCanvasRef;
      if (!ctx) return;
      const canvasWidth = 300;
      const canvasHeight = 150;
    const data = this.getDailyArray(this.selectedDate, 'TemperatureData');
    
    // 如果没有数据，显示空图表
    if (!data || data.length === 0) {
      ctx.clearRect(0, 0, canvasWidth, canvasHeight);
      ctx.fillStyle = '#FFFFFF';
      ctx.fillRect(0, 0, canvasWidth, canvasHeight);
      ctx.fillStyle = '#999999';
      ctx.font = '14px sans-serif';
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

    // 绘制网格线
    ctx.strokeStyle = '#E0E0E0';
    ctx.lineWidth = 1;
    for (let i = 0; i <= 5; i++) {
      const y = (canvasHeight / 5) * i;
      ctx.beginPath();
      ctx.moveTo(0, y);
      ctx.lineTo(canvasWidth, y);
      ctx.stroke();
      
      // 绘制Y轴标签（温度值）
      const value = maxValue - ((maxValue - minValue) / 5) * i;
      ctx.fillStyle = '#666666';
      ctx.font = '12px sans-serif';
      ctx.textAlign = 'right';
      ctx.fillText(`${value.toFixed(1)}°C`, 25, y + 5);
    }

    // 绘制折线图
    ctx.strokeStyle = '#FF6600';
    ctx.lineWidth = 2;
    ctx.beginPath();

    const step = canvasWidth / 23;  // 24小时数据
    for (let i = 0; i < data.length; i++) {
      const x = i * step;
      const y = canvasHeight - ((data[i] - minValue) / (maxValue - minValue)) * canvasHeight;
      
      if (i === 0) {
        ctx.moveTo(x, y);
      } else {
        ctx.lineTo(x, y);
      }

      // 每隔3小时绘制一个数据点
      if (i % 3 === 0) {
        ctx.fillStyle = '#FF6600';
        ctx.beginPath();
        ctx.arc(x, y, 3, 0, Math.PI * 2);
        ctx.fill();
        
        // 添加温度值标签
        ctx.fillStyle = '#666666';
        ctx.font = '12px sans-serif';
        ctx.textAlign = 'center';
        ctx.fillText(`${data[i]}°`, x, y - 10);
      }
    }
    ctx.stroke();
    
    // 绘制X轴时间标签
    ctx.fillStyle = '#666666';
    ctx.font = '12px sans-serif';
    ctx.textAlign = 'center';
    for (let i = 0; i < 24; i += 6) {
      const x = (i * canvasWidth) / 23;
      ctx.fillText(`${i}时`, x, canvasHeight - 5);
    }
  }

  // 绘制湿度图表
  private drawHumidityChart(): void {
    const ctx = this.humidityCanvasRef;
      if (!ctx) return;
      const canvasWidth = 300;
      const canvasHeight = 150;
    const data = this.getDailyArray(this.selectedDate, 'HumidityData');
    
    if (!data || data.length === 0) {
      ctx.clearRect(0, 0, canvasWidth, canvasHeight);
      ctx.fillStyle = '#FFFFFF';
      ctx.fillRect(0, 0, canvasWidth, canvasHeight);
      ctx.fillStyle = '#999999';
      ctx.font = '14px sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText('暂无数据', canvasWidth / 2, canvasHeight / 2);
      return;
    }
    
    const maxValue = Math.max(...data);
    const minValue = Math.min(...data);

    // 清空画布并绘制背景
    ctx.clearRect(0, 0, canvasWidth, canvasHeight);
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, canvasWidth, canvasHeight);

    // 绘制网格线和Y轴标签
    ctx.strokeStyle = '#E0E0E0';
    ctx.lineWidth = 1;
    for (let i = 0; i <= 5; i++) {
      const y = (canvasHeight / 5) * i;
      ctx.beginPath();
      ctx.moveTo(0, y);
      ctx.lineTo(canvasWidth, y);
      ctx.stroke();
      
      const value = maxValue - ((maxValue - minValue) / 5) * i;
      ctx.fillStyle = '#666666';
      ctx.font = '12px sans-serif';
      ctx.textAlign = 'right';
      ctx.fillText(`${value.toFixed(1)}%`, 25, y + 5);
    }

    // 绘制折线图
    ctx.strokeStyle = '#007DFF';
    ctx.lineWidth = 2;
    ctx.beginPath();

    const step = canvasWidth / 23;
    for (let i = 0; i < data.length; i++) {
      const x = i * step;
      const y = canvasHeight - ((data[i] - minValue) / (maxValue - minValue)) * canvasHeight;
      
      if (i === 0) {
        ctx.moveTo(x, y);
      } else {
        ctx.lineTo(x, y);
      }

      if (i % 3 === 0) {
        ctx.fillStyle = '#007DFF';
        ctx.beginPath();
        ctx.arc(x, y, 3, 0, Math.PI * 2);
        ctx.fill();
        
        ctx.fillStyle = '#666666';
        ctx.font = '12px sans-serif';
        ctx.textAlign = 'center';
        ctx.fillText(`${data[i]}%`, x, y - 10);
      }
    }
    ctx.stroke();
    
    // 绘制X轴时间标签
    ctx.fillStyle = '#666666';
    ctx.font = '12px sans-serif';
    ctx.textAlign = 'center';
    for (let i = 0; i < 24; i += 6) {
      const x = (i * canvasWidth) / 23;
      ctx.fillText(`${i}时`, x, canvasHeight - 5);
    }
  }

  // 绘制光照图表
  private drawIlluminationChart(): void {
    const ctx = this.illuminationCanvasRef;
      if (!ctx) return;
      const canvasWidth = 300;
      const canvasHeight = 150;
    const data = this.getDailyArray(this.selectedDate, 'IlluminationData');
    
    if (!data || data.length === 0) {
      ctx.clearRect(0, 0, canvasWidth, canvasHeight);
      ctx.fillStyle = '#FFFFFF';
      ctx.fillRect(0, 0, canvasWidth, canvasHeight);
      ctx.fillStyle = '#999999';
      ctx.font = '14px sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText('暂无数据', canvasWidth / 2, canvasHeight / 2);
      return;
    }
    
    const maxValue = Math.max(...data);
    const minValue = Math.min(...data);

    // 清空画布并绘制背景
    ctx.clearRect(0, 0, canvasWidth, canvasHeight);
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, canvasWidth, canvasHeight);

    // 绘制网格线和Y轴标签
    ctx.strokeStyle = '#E0E0E0';
    ctx.lineWidth = 1;
    for (let i = 0; i <= 5; i++) {
      const y = (canvasHeight / 5) * i;
      ctx.beginPath();
      ctx.moveTo(0, y);
      ctx.lineTo(canvasWidth, y);
      ctx.stroke();
      
      const value = maxValue - ((maxValue - minValue) / 5) * i;
      ctx.fillStyle = '#666666';
      ctx.font = '12px sans-serif';
      ctx.textAlign = 'right';
      ctx.fillText(`${value.toFixed(0)}lux`, 25, y + 5);
    }

    // 绘制折线图
    ctx.strokeStyle = '#4CAF50';
    ctx.lineWidth = 2;
    ctx.beginPath();

    const step = canvasWidth / 23;
    for (let i = 0; i < data.length; i++) {
      const x = i * step;
      const y = canvasHeight - ((data[i] - minValue) / (maxValue - minValue)) * canvasHeight;
      
      if (i === 0) {
        ctx.moveTo(x, y);
      } else {
        ctx.lineTo(x, y);
      }

      if (i % 3 === 0) {
        ctx.fillStyle = '#4CAF50';
        ctx.beginPath();
        ctx.arc(x, y, 3, 0, Math.PI * 2);
        ctx.fill();
        
        ctx.fillStyle = '#666666';
        ctx.font = '12px sans-serif';
        ctx.textAlign = 'center';
        ctx.fillText(`${data[i]}`, x, y - 10);
      }
    }
    ctx.stroke();
    
    // 绘制X轴时间标签
    ctx.fillStyle = '#666666';
    ctx.font = '12px sans-serif';
    ctx.textAlign = 'center';
    for (let i = 0; i < 24; i += 6) {
      const x = (i * canvasWidth) / 23;
      ctx.fillText(`${i}时`, x, canvasHeight - 5);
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

  // 数据预览组件
  @Builder
  dataPreview() {
    Column() {
      // 顶部：日期选择器
      Row() {
        Text(this.selectedDate || '未选择日期')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .margin({ right: 12 })

        Select(this.dateOptions)
          .selected(this.availableDates.indexOf(this.selectedDate))
          .value(this.selectedDate)
          .font({ size: 14 })
          .selectedOptionFont({ size: 14 })
          .optionFont({ size: 14 })
          .width('60%')
          .height(36)
          .onSelect((index: number) => {
            this.onDateSelected(this.availableDates[index]);
          })
      }
      .width('100%')
      .margin({ bottom: 12 })

      // 标题
      Text('数据概览 ' + (this.selectedDate ? `(${this.selectedDate})` : ''))
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .margin({ bottom: 12 })

      // 数据展示区域：最新值 + 日均值（通过方法获取，避免在 UI 内写复杂 JS）
      Row() {
        Column() {
          Text('最新')
            .fontSize(12)
            .fontColor('#666666')
          Text(this.getLatestItem() ? (this.getItemValue(this.getLatestItem() as sensor_data, 'temperature', 0) + ' °C') : '--')
            .fontSize(16)
            .fontColor('#FF5722')
            .fontWeight(FontWeight.Bold)
          Text(this.getLatestItem() ? (this.getItemValue(this.getLatestItem() as sensor_data, 'humidity', 0) + ' %') : '--')
            .fontSize(12)
            .fontColor('#2196F3')
            .margin({ top: 6 })
          Text(this.getLatestItem() ? (this.getItemValue(this.getLatestItem() as sensor_data, 'light_intensity', 0) + ' lux') : '--')
            .fontSize(12)
            .fontColor('#4CAF50')
            .margin({ top: 6 })
        }
        .width('33%')
        .alignItems(HorizontalAlign.Center)

        Column() {
          Text('日均')
            .fontSize(12)
            .fontColor('#666666')
          Text(this.getDailyAvgTemp(this.selectedDate) + ' °C')
            .fontSize(16)
            .fontColor('#FF8A65')
            .fontWeight(FontWeight.Bold)
          Text(this.getDailyAvgHum(this.selectedDate) + ' %')
            .fontSize(12)
            .fontColor('#64B5F6')
            .margin({ top: 6 })
          Text(this.getDailyAvgIllum(this.selectedDate) + ' lux')
            .fontSize(12)
            .fontColor('#A5D6A7')
            .margin({ top: 6 })
        }
        .width('33%')
        .alignItems(HorizontalAlign.Center)

        Column() {
          Text('24小时简要')
            .fontSize(12)
            .fontColor('#666666')
          Text(this.getHourlySummaryString(this.selectedDate))
            .fontSize(12)
            .fontColor('#999999')
            .margin({ top: 6 })
        }
        .width('34%')
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .margin({ bottom: 12 })
    }
  .width('100%')
  .padding(16)
  .backgroundColor('#FFFFFF')
  .borderRadius(12)
  .shadow({ radius: 6, color: '#00000014' })
  }

  build() {
    // 全新重构的页面布局：顶部日期选择，中部大卡片显示最新/平均/24小时概览，底部小时网格
    Stack() {
      Scroll() {
        Column() {
          // Header（美化）
          Row() {
            Column() {
              Text('环境数据总览')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#212121')
                .margin({ bottom: 4 })

              Text(this.selectedDate ? `所选日期：${this.selectedDate}` : '未选择日期')
                .fontSize(12)
                .fontColor('#757575')
            }

            Blank()
          }
          .width('100%')
          .padding({ left: 18, right: 18, top: 14, bottom: 14 })

          // 日期选择区域（改进：垂直居中、避免溢出）
          Row() {
            Text('选择日期：')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ right: 8 })

            Select(this.dateOptions)
              .selected(this.availableDates.indexOf(this.selectedDate))
              .value(this.selectedDate)
              .font({ size: 16 })
              .selectedOptionFont({ size: 16 })
              .optionFont({ size: 16 })
              .flexGrow(1)
              .height(40)
              .margin({ right: 8 })
              .onSelect((index: number) => {
                this.onDateSelected(this.availableDates[index]);
              })

            Button('今天')
              .width(64)
              .height(36)
              .backgroundColor('#1976D2')
              .fontColor('#FFFFFF')
              .borderRadius(18)
              .onClick(() => { 
                const today = this.formatDate(new Date().toISOString());
                if (this.availableDates.includes(today)) {
                  this.onDateSelected(today);
                } else {
                  this.showToastMessage('今日暂无数据');
                }
              })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          .padding({ left: 12, right: 12, bottom: 8 })

          // 将“最新值”卡片移除；让“日均”卡片占满横向空间
          Row() {
            Column() {
              // 卡片：日均（占满整行）
              Column() {
                Text('日均')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#666')

                Row() {
                  Column() {
                    Text('温度')
                      .fontSize(12)
                      .fontColor('#FF8A65')
                    Text(this.getDailyAvgTemp(this.selectedDate) + ' °C')
                      .fontSize(18)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#FF8A65')
                  }
                  .width('33%')

                  Column() {
                    Text('湿度')
                      .fontSize(12)
                      .fontColor('#64B5F6')
                    Text(this.getDailyAvgHum(this.selectedDate) + ' %')
                      .fontSize(18)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#64B5F6')
                  }
                  .width('33%')

                  Column() {
                    Text('光照')
                      .fontSize(12)
                      .fontColor('#A5D6A7')
                    Text(this.getDailyAvgIllum(this.selectedDate) + ' lux')
                      .fontSize(18)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#A5D6A7')
                  }
                  .width('34%')
                }
                .width('100%')
                .margin({ top: 8 })
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .shadow({ radius: 4, color: '#00000010' })
            }
            .width('100%')
          }
          .width('100%')
          .padding({ left: 12, right: 12, bottom: 12 })

          

          // 24小时数据曲线图
          Column() {
            Text('24小时数据趋势')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 20, bottom: 12 })
            
            // 温度曲线（卡片化）
            Column() {
              Text('温度变化')
                .fontSize(14)
                .fontColor('#424242')
                .margin({ bottom: 8 })
              
              Row() {
                Canvas()
                  .width('100%')
                  .height(150)
                  .onReady(() => {
                    // 遵循项目中其他页面的模式：在 onReady 内部创建 CanvasRenderingContext2D
                    this.temperatureCanvasRef = new CanvasRenderingContext2D();
                    this.chartsInitialized = true;
                    this.drawTemperatureChart();
                  })
              }
              .width('100%')
              .height(150)
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .padding(12)
              .shadow({ radius: 6, color: '#00000012' })
            }
            .margin({ bottom: 16 })
            
            // 湿度曲线（卡片化）
            Column() {
              Text('湿度变化')
                .fontSize(14)
                .fontColor('#424242')
                .margin({ bottom: 8 })
              
              Row() {
                Canvas()
                  .width('100%')
                  .height(150)
                  .onReady(() => {
                    this.humidityCanvasRef = new CanvasRenderingContext2D();
                    this.chartsInitialized = true;
                    this.drawHumidityChart();
                  })
              }
              .width('100%')
              .height(150)
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .padding(12)
              .shadow({ radius: 6, color: '#00000012' })
            }
            .margin({ bottom: 16 })
            
            // 光照曲线（卡片化）
            Column() {
              Text('光照变化')
                .fontSize(14)
                .fontColor('#424242')
                .margin({ bottom: 8 })
              
              Row() {
                Canvas()
                  .width('100%')
                  .height(150)
                  .onReady(() => {
                    this.illuminationCanvasRef = new CanvasRenderingContext2D();
                    this.chartsInitialized = true;
                    this.drawIlluminationChart();
                  })
              }
              .width('100%')
              .height(150)
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .padding(12)
              .shadow({ radius: 6, color: '#00000012' })
            }
          }
          .width('100%')
          .padding({ left: 12, right: 12, bottom: 40 })
        }
        .width('100%')
      }

      // Toast
      if (this.showToast) {
        Text(this.toastMessage)
          .fontSize(14)
          .backgroundColor(Color.Black)
          .opacity(0.8)
          .padding({ left: 15, right: 15, top: 8, bottom: 8 })
          .borderRadius(20)
          .position({ bottom: 50 })
          .zIndex(1000)
          .fontColor(Color.White)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F8F8')
    .padding({ bottom: 10 })
  }
}
