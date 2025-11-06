import { SmartFarm } from '../model/SmartFarm'

interface HourlyData {
  temperature: number[];
  humidity: number[];
  illumination: number[];
  rainfall: number[];
}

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
  // 数据历史记录
  @State temperatureHistory: Array<number> = [];
  @State humidityHistory: Array<number> = [];
  @State illuminationHistory: Array<number> = [];
  @State rainfallHistory: Array<number> = [];
  // 定时器
  private dataUpdateInterval: number = -1;
  // 模式状态：true为实时模式，false为每小时模式
  @State isRealtimeMode: boolean = true;
  // 图表是否已初始化
  private chartsInitialized: boolean = false;

  aboutToAppear() {
    this.initializeHistoryData();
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

  aboutToDisappear(): void {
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

  // 更新所有图表
  private updateCharts(): void {
    if (this.chartsInitialized) {
      this.drawTemperatureChart();
      this.drawHumidityChart();
      this.drawIlluminationChart();
    }
  }

  // 切换到每小时数据模式
  private switchToHourlyMode(): void {
    this.isRealtimeMode = false;

    // 停止定时器，防止实时数据更新
    if (this.dataUpdateInterval !== -1) {
      clearInterval(this.dataUpdateInterval);
      this.dataUpdateInterval = -1;
    }

    // 使用每小时数据（24小时数据）
    this.temperatureHistory = [...this.henanAutumnHourlyData.temperature];
    this.humidityHistory = [...this.henanAutumnHourlyData.humidity];
    this.illuminationHistory = [...this.henanAutumnHourlyData.illumination];

    // 强制更新图表
    this.updateCharts();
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
    const canvasWidth = 300;
    const canvasHeight = 150;
    const data = this.temperatureHistory;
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
    }

    // 只显示最近12个数据点，避免右侧点太多
    const displayData = data.length > 12 ? data.slice(-12) : data;
    const displayLength = displayData.length;

    // 绘制折线图
    if (displayLength > 1) {
      ctx.strokeStyle = '#FF6600';
      ctx.lineWidth = 2;
      ctx.beginPath();

      for (let i = 0; i < displayLength; i++) {
        const x = (canvasWidth / (displayLength - 1)) * i;
        const y = canvasHeight - ((displayData[i] - minValue) / (maxValue - minValue)) * canvasHeight;

        if (i === 0) {
          ctx.moveTo(x, y);
        } else {
          ctx.lineTo(x, y);
        }
      }
      ctx.stroke();

      // 绘制数据点 - 只在关键位置显示点，避免拥挤
      ctx.fillStyle = '#FF6600';
      const pointInterval = Math.max(1, Math.floor(displayLength / 8)); // 最多显示8个点

      for (let i = 0; i < displayLength; i += pointInterval) {
        const x = (canvasWidth / (displayLength - 1)) * i;
        const y = canvasHeight - ((displayData[i] - minValue) / (maxValue - minValue)) * canvasHeight;

        ctx.beginPath();
        ctx.arc(x, y, 3, 0, 2 * Math.PI); // 减小点的大小
        ctx.fill();

        // 白色边框
        ctx.strokeStyle = '#FFFFFF';
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }

      // 确保最后一个点总是显示
      if (displayLength > 1) {
        const lastIndex = displayLength - 1;
        const x = canvasWidth;
        const y = canvasHeight - ((displayData[lastIndex] - minValue) / (maxValue - minValue)) * canvasHeight;

        ctx.fillStyle = '#FF6600';
        ctx.beginPath();
        ctx.arc(x, y, 3, 0, 2 * Math.PI);
        ctx.fill();

        ctx.strokeStyle = '#FFFFFF';
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }
    }
  }

  // 绘制湿度图表
  private drawHumidityChart(): void {
    const ctx = this.humidityCanvasRef;
    const canvasWidth = 300;
    const canvasHeight = 150;
    const data = this.humidityHistory;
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
    }

    // 只显示最近12个数据点，避免右侧点太多
    const displayData = data.length > 12 ? data.slice(-12) : data;
    const displayLength = displayData.length;

    // 绘制折线图
    if (displayLength > 1) {
      ctx.strokeStyle = '#007DFF';
      ctx.lineWidth = 2;
      ctx.beginPath();

      for (let i = 0; i < displayLength; i++) {
        const x = (canvasWidth / (displayLength - 1)) * i;
        const y = canvasHeight - ((displayData[i] - minValue) / (maxValue - minValue)) * canvasHeight;

        if (i === 0) {
          ctx.moveTo(x, y);
        } else {
          ctx.lineTo(x, y);
        }
      }
      ctx.stroke();

      // 绘制数据点 - 只在关键位置显示点，避免拥挤
      ctx.fillStyle = '#007DFF';
      const pointInterval = Math.max(1, Math.floor(displayLength / 8)); // 最多显示8个点

      for (let i = 0; i < displayLength; i += pointInterval) {
        const x = (canvasWidth / (displayLength - 1)) * i;
        const y = canvasHeight - ((displayData[i] - minValue) / (maxValue - minValue)) * canvasHeight;

        ctx.beginPath();
        ctx.arc(x, y, 3, 0, 2 * Math.PI); // 减小点的大小
        ctx.fill();

        // 白色边框
        ctx.strokeStyle = '#FFFFFF';
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }

      // 确保最后一个点总是显示
      if (displayLength > 1) {
        const lastIndex = displayLength - 1;
        const x = canvasWidth;
        const y = canvasHeight - ((displayData[lastIndex] - minValue) / (maxValue - minValue)) * canvasHeight;

        ctx.fillStyle = '#007DFF';
        ctx.beginPath();
        ctx.arc(x, y, 3, 0, 2 * Math.PI);
        ctx.fill();

        ctx.strokeStyle = '#FFFFFF';
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }
    }
  }

  // 绘制光照强度图表
  private drawIlluminationChart(): void {
    const ctx = this.illuminationCanvasRef;
    const canvasWidth = 300;
    const canvasHeight = 150;
    const data = this.illuminationHistory;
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
    }

    // 只显示最近12个数据点，避免右侧点太多
    const displayData = data.length > 12 ? data.slice(-12) : data;
    const displayLength = displayData.length;

    // 绘制折线图
    if (displayLength > 1) {
      ctx.strokeStyle = '#FFAA00';
      ctx.lineWidth = 2;
      ctx.beginPath();

      for (let i = 0; i < displayLength; i++) {
        const x = (canvasWidth / (displayLength - 1)) * i;
        const y = canvasHeight - ((displayData[i] - minValue) / (maxValue - minValue)) * canvasHeight;

        if (i === 0) {
          ctx.moveTo(x, y);
        } else {
          ctx.lineTo(x, y);
        }
      }
      ctx.stroke();

      // 绘制数据点 - 只在关键位置显示点，避免拥挤
      ctx.fillStyle = '#FFAA00';
      const pointInterval = Math.max(1, Math.floor(displayLength / 8)); // 最多显示8个点

      for (let i = 0; i < displayLength; i += pointInterval) {
        const x = (canvasWidth / (displayLength - 1)) * i;
        const y = canvasHeight - ((displayData[i] - minValue) / (maxValue - minValue)) * canvasHeight;

        ctx.beginPath();
        ctx.arc(x, y, 3, 0, 2 * Math.PI); // 减小点的大小
        ctx.fill();

        // 白色边框
        ctx.strokeStyle = '#FFFFFF';
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }

      // 确保最后一个点总是显示
      if (displayLength > 1) {
        const lastIndex = displayLength - 1;
        const x = canvasWidth;
        const y = canvasHeight - ((displayData[lastIndex] - minValue) / (maxValue - minValue)) * canvasHeight;

        ctx.fillStyle = '#FFAA00';
        ctx.beginPath();
        ctx.arc(x, y, 3, 0, 2 * Math.PI);
        ctx.fill();

        ctx.strokeStyle = '#FFFFFF';
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }
    }
  }

  // 绘制降雨预测图表
  private drawRainfallChart(): void {
    const ctx = this.rainfallCanvasRef;
    const canvasWidth = 300;
    const canvasHeight = 150;
    const data = this.rainfallHistory;
    const maxValue = 100; // 降雨概率最大100%
    const minValue = 0;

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
    }

    // 绘制折线图
    if (data.length > 1) {
      ctx.strokeStyle = '#00BCD4';
      ctx.lineWidth = 2;
      ctx.beginPath();

      for (let i = 0; i < data.length; i++) {
        const x = (canvasWidth / (data.length - 1)) * i;
        const y = canvasHeight - ((data[i] - minValue) / (maxValue - minValue)) * canvasHeight;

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
        const x = (canvasWidth / (data.length - 1)) * i;
        const y = canvasHeight - ((data[i] - minValue) / (maxValue - minValue)) * canvasHeight;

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
            Text(this.isRealtimeMode ? '实时数据' : '小时数据')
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

          // 图表区域
          Stack() {
            Canvas(this.rainfallCanvasRef)
              .width('100%')
              .height(150)
              .backgroundColor('#FFFFFF')
              .onReady(() => {
                this.chartsInitialized = true;
                this.rainfallHistory = this.generateRainfallPredictionData(this.currentWeather);
                this.drawRainfallChart();
              })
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

            Text(this.isRealtimeMode ? '实时' : '每小时')
              .fontSize(14)
              .fontColor('#666')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)

          // 图表区域
          Stack() {
            Canvas(this.temperatureCanvasRef)
              .width('100%')
              .height(150)
              .backgroundColor('#FFFFFF')
              .onReady(() => {
                this.drawTemperatureChart();
              })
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

            Text(this.isRealtimeMode ? '实时' : '每小时')
              .fontSize(14)
              .fontColor('#666')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)

          // 图表区域
          Stack() {
            Canvas(this.humidityCanvasRef)
              .width('100%')
              .height(150)
              .backgroundColor('#FFFFFF')
              .onReady(() => {
                this.drawHumidityChart();
              })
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

            Text(this.isRealtimeMode ? '实时' : '每小时')
              .fontSize(14)
              .fontColor('#666')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)

          // 图表区域
          Stack() {
            Canvas(this.illuminationCanvasRef)
              .width('100%')
              .height(150)
              .backgroundColor('#FFFFFF')
              .onReady(() => {
                this.drawIlluminationChart();
              })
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
