import { SmartFarm } from '../model/SmartFarm'
import { webview } from '@kit.ArkWeb';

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
  // Web控制器
  private webController: webview.WebviewController = new webview.WebviewController();
  // 数据历史记录
  @State temperatureHistory: Array<number> = [];
  @State humidityHistory: Array<number> = [];
  @State illuminationHistory: Array<number> = [];
  @State rainfallHistory: Array<number> = [];
  // 定时器
  private dataUpdateInterval: number = -1;
  // 模式状态：true为实时模式，false为每小时模式
  @State isRealtimeMode: boolean = true;
  // 降雨预测图表是否已初始化
  private rainfallChartInitialized: boolean = false;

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
    // 初始化10个数据点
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
    const humidity = this.smartFarm.humidity ? parseFloat(this.smartFarm.humidity) : 0;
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

    // 更新Web页面中的数据（排除降雨预测）
    this.updateWebChartDataWithoutRainfall();
  }

  // 更新Web图表数据（排除降雨预测）
  private updateWebChartDataWithoutRainfall(): void {
    const script = `
        // 检查是否为实时模式
        if (window.isRealtimeMode) {
          // 更新温度数据
          window.temperatureData = [${this.temperatureHistory.join(',')}];
          if (window.temperatureChart) {
            window.temperatureChart.data.datasets[0].data = window.temperatureData;
            window.temperatureChart.data.labels = Array.from({length: 10}, (_, i) => i + 1);
            window.temperatureChart.update();
            
            // 更新统计信息
            const max = Math.max(...window.temperatureData);
            const min = Math.min(...window.temperatureData);
            const avg = (window.temperatureData.reduce((a, b) => a + b, 0) / window.temperatureData.length).toFixed(1);
            
            document.getElementById('tempMax').textContent = max;
            document.getElementById('tempMin').textContent = min;
            document.getElementById('tempAvg').textContent = avg;
          }
          
          // 更新湿度数据
          window.humidityData = [${this.humidityHistory.join(',')}];
          if (window.humidityChart) {
            window.humidityChart.data.datasets[0].data = window.humidityData;
            window.humidityChart.data.labels = Array.from({length: 10}, (_, i) => i + 1);
            window.humidityChart.update();
            
            // 更新统计信息
            const max = Math.max(...window.humidityData);
            const min = Math.min(...window.humidityData);
            const avg = (window.humidityData.reduce((a, b) => a + b, 0) / window.humidityData.length).toFixed(1);
            
            document.getElementById('humMax').textContent = max;
            document.getElementById('humMin').textContent = min;
            document.getElementById('humAvg').textContent = avg;
          }
          
          // 更新光照强度数据
          window.illuminationData = [${this.illuminationHistory.join(',')}];
          if (window.illuminationChart) {
            window.illuminationChart.data.datasets[0].data = window.illuminationData;
            window.illuminationChart.data.labels = Array.from({length: 10}, (_, i) => i + 1);
            window.illuminationChart.update();
            
            // 更新统计信息
            const max = Math.max(...window.illuminationData);
            const min = Math.min(...window.illuminationData);
            const avg = (window.illuminationData.reduce((a, b) => a + b, 0) / window.illuminationData.length).toFixed(1);
            
            document.getElementById('illMax').textContent = max;
            document.getElementById('illMin').textContent = min;
            document.getElementById('illAvg').textContent = avg;
          }
          
          // 降雨预测数据保持不变，不通过此方法更新
        }
    `;

    this.webController.runJavaScript(script);
  }

  // 更新Web图表数据（包含降雨预测）
  private updateWebChartData(): void {
    const script = `
        // 检查是否为实时模式
        if (window.isRealtimeMode) {
          // 更新温度数据
          window.temperatureData = [${this.temperatureHistory.join(',')}];
          if (window.temperatureChart) {
            window.temperatureChart.data.datasets[0].data = window.temperatureData;
            window.temperatureChart.data.labels = Array.from({length: 10}, (_, i) => i + 1);
            window.temperatureChart.update();
            
            // 更新统计信息
            const max = Math.max(...window.temperatureData);
            const min = Math.min(...window.temperatureData);
            const avg = (window.temperatureData.reduce((a, b) => a + b, 0) / window.temperatureData.length).toFixed(1);
            
            document.getElementById('tempMax').textContent = max;
            document.getElementById('tempMin').textContent = min;
            document.getElementById('tempAvg').textContent = avg;
          }
          
          // 更新湿度数据
          window.humidityData = [${this.humidityHistory.join(',')}];
          if (window.humidityChart) {
            window.humidityChart.data.datasets[0].data = window.humidityData;
            window.humidityChart.data.labels = Array.from({length: 10}, (_, i) => i + 1);
            window.humidityChart.update();
            
            // 更新统计信息
            const max = Math.max(...window.humidityData);
            const min = Math.min(...window.humidityData);
            const avg = (window.humidityData.reduce((a, b) => a + b, 0) / window.humidityData.length).toFixed(1);
            
            document.getElementById('humMax').textContent = max;
            document.getElementById('humMin').textContent = min;
            document.getElementById('humAvg').textContent = avg;
          }
          
          // 更新光照强度数据
          window.illuminationData = [${this.illuminationHistory.join(',')}];
          if (window.illuminationChart) {
            window.illuminationChart.data.datasets[0].data = window.illuminationData;
            window.illuminationChart.data.labels = Array.from({length: 10}, (_, i) => i + 1);
            window.illuminationChart.update();
            
            // 更新统计信息
            const max = Math.max(...window.illuminationData);
            const min = Math.min(...window.illuminationData);
            const avg = (window.illuminationData.reduce((a, b) => a + b, 0) / window.illuminationData.length).toFixed(1);
            
            document.getElementById('illMax').textContent = max;
            document.getElementById('illMin').textContent = min;
            document.getElementById('illAvg').textContent = avg;
          }
          
          // 更新降雨预测数据
          window.rainfallData = [${this.rainfallHistory.join(',')}];
          if (window.rainfallChart) {
            window.rainfallChart.data.datasets[0].data = window.rainfallData;
            window.rainfallChart.data.labels = Array.from({length: 24}, (_, i) => i + '时');
            window.rainfallChart.update();
            
            // 更新统计信息
            const max = Math.max(...window.rainfallData);
            const min = Math.min(...window.rainfallData);
            const avg = (window.rainfallData.reduce((a, b) => a + b, 0) / window.rainfallData.length).toFixed(1);
            
            document.getElementById('rainMax').textContent = max;
            document.getElementById('rainMin').textContent = min;
            document.getElementById('rainAvg').textContent = avg;
          }
      }
    `;

    this.webController.runJavaScript(script);
  }

  // 切换到每小时数据模式
  private switchToHourlyMode(): void {
    this.isRealtimeMode = false;

    // 停止定时器，防止实时数据更新
    if (this.dataUpdateInterval !== -1) {
      clearInterval(this.dataUpdateInterval);
      this.dataUpdateInterval = -1;
    }

    const script = `
      // 设置Web端模式状态
      window.isRealtimeMode = false;
      
      // 河南秋天每小时平均数据
      const henanAutumnHourlyData = {
        temperature: [${this.henanAutumnHourlyData.temperature.join(',')}],
        humidity: [${this.henanAutumnHourlyData.humidity.join(',')}],
        illumination: [${this.henanAutumnHourlyData.illumination.join(',')}],
        rainfall: [${this.henanAutumnHourlyData.rainfall.join(',')}]
      };
      
      // 更新温度数据
      window.temperatureData = [...henanAutumnHourlyData.temperature];
      if (window.temperatureChart) {
        window.temperatureChart.data.datasets[0].data = window.temperatureData;
        window.temperatureChart.data.labels = Array.from({length: 24}, (_, i) => \`\${i}时\`);
        window.temperatureChart.update();
        
        // 更新统计信息
        const max = Math.max(...window.temperatureData);
        const min = Math.min(...window.temperatureData);
        const avg = (window.temperatureData.reduce((a, b) => a + b, 0) / window.temperatureData.length).toFixed(1);
        
        document.getElementById('tempMax').textContent = max;
        document.getElementById('tempMin').textContent = min;
        document.getElementById('tempAvg').textContent = avg;
      }
      
      // 更新湿度数据
      window.humidityData = [...henanAutumnHourlyData.humidity];
      if (window.humidityChart) {
        window.humidityChart.data.datasets[0].data = window.humidityData;
        window.humidityChart.data.labels = Array.from({length: 24}, (_, i) => \`\${i}时\`);
        window.humidityChart.update();
        
        // 更新统计信息
        const max = Math.max(...window.humidityData);
        const min = Math.min(...window.humidityData);
        const avg = (window.humidityData.reduce((a, b) => a + b, 0) / window.humidityData.length).toFixed(1);
        
        document.getElementById('humMax').textContent = max;
        document.getElementById('humMin').textContent = min;
        document.getElementById('humAvg').textContent = avg;
      }
      
      // 更新光照强度数据
      window.illuminationData = [...henanAutumnHourlyData.illumination];
      if (window.illuminationChart) {
        window.illuminationChart.data.datasets[0].data = window.illuminationData;
        window.illuminationChart.data.labels = Array.from({length: 24}, (_, i) => i + '时');
        window.illuminationChart.update();
        
        // 更新统计信息
        const max = Math.max(...window.illuminationData);
        const min = Math.min(...window.illuminationData);
        const avg = (window.illuminationData.reduce((a, b) => a + b, 0) / window.illuminationData.length).toFixed(1);
        
        document.getElementById('illMax').textContent = max;
        document.getElementById('illMin').textContent = min;
        document.getElementById('illAvg').textContent = avg;
      }
      
      // 降雨预测数据保持不变，不通过每小时模式更新
      
      // 更新图表标题
      document.querySelectorAll('.chart-header span').forEach((header, index) => {
        // 第一个图表（降雨预测）保持"降雨概率"，其他图表更新为"每小时"
        if (index === 0) {
          header.textContent = '降雨概率';
        } else {
          header.textContent = '每小时';
        }
      });
    `;

    this.webController.runJavaScript(script);
  }

  // 更新天气数据（从HomePage调用）- 只更新降雨预测
  updateWeatherData(weather: string): void {
    this.currentWeather = weather;
    
    // 只更新降雨预测数据，不影响其他图表
    const rainfall = this.generateRainfallPredictionData(this.currentWeather);
    this.rainfallHistory = rainfall;
    
    // 只更新降雨预测图表
    this.updateRainfallChartOnly();
  }

  // 只更新降雨预测图表
  private updateRainfallChartOnly(): void {
    const script = `
        // 更新降雨预测数据
        window.rainfallData = [${this.rainfallHistory.join(',')}];
        if (window.rainfallChart) {
          window.rainfallChart.data.datasets[0].data = window.rainfallData;
          window.rainfallChart.data.labels = Array.from({length: 24}, (_, i) => i + '时');
          window.rainfallChart.update();
          
          // 更新统计信息
          const max = Math.max(...window.rainfallData);
          const min = Math.min(...window.rainfallData);
          const avg = (window.rainfallData.reduce((a, b) => a + b, 0) / window.rainfallData.length).toFixed(1);
          
          document.getElementById('rainMax').textContent = max;
          document.getElementById('rainMin').textContent = min;
          document.getElementById('rainAvg').textContent = avg;
        }
    `;

    this.webController.runJavaScript(script);
  }

  // 切换到实时数据模式
  private switchToRealtimeMode(): void {
    this.isRealtimeMode = true;

    // 重新启动定时器
    if (this.dataUpdateInterval === -1) {
      this.startDataUpdate();
    }

    // 更新图表标题和Web端模式状态
    const script = `
      // 设置Web端模式状态
      window.isRealtimeMode = true;
      
      // 更新图表标题
      document.querySelectorAll('.chart-header span').forEach((header, index) => {
        // 第一个图表（降雨预测）保持"降雨概率"，其他图表更新为"实时"
        if (index === 0) {
          header.textContent = '降雨概率';
        } else {
          header.textContent = '实时';
        }
      });
    `;

    this.webController.runJavaScript(script);

    // 立即更新一次数据
    this.updateDataFromSmartFarm();
  }

  build() {
    Stack() {
      // 固定背景
      Column() {
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFFFFF')

      Scroll() {
        Column() {
          Web({ src: $rawfile('control_page.html'), controller: this.webController })
            .width('100%')
            .height('100%')
            .domStorageAccess(true)
            .fileAccess(true)
            .javaScriptAccess(true)
            .javaScriptProxy({
              object: this,
              name: "controlPageProxy",
              methodList: ["switchToRealtimeMode", "switchToHourlyMode", "updateWeatherData"],
              controller: this.webController
            })
            .onPageEnd((event) => {
              console.log('页面加载完成');
              // 页面加载完成后，初始化降雨预测图表（只初始化一次）
              if (!this.rainfallChartInitialized) {
                this.rainfallChartInitialized = true;
                // 生成降雨预测数据
                this.rainfallHistory = this.generateRainfallPredictionData(this.currentWeather);
                setTimeout(() => {
                  this.updateRainfallChartOnly();
                }, 500);
              }
              
              // 初始化其他数据（不包含降雨预测）
              setTimeout(() => {
                this.updateDataFromSmartFarm();
              }, 1000);

              // 初始化Web端模式状态
              this.webController.runJavaScript(`
            // 初始化Web端模式状态
            window.isRealtimeMode = true;
          `);
            })
        }
        .width('100%')
        .height('100%')
        .backgroundColor("#fff")
      }
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
  }
}