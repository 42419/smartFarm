import { SmartFarm } from "../model/SmartFarm";
import { webview } from '@kit.ArkWeb';

interface HourlyData {
  temperature: number[];
  humidity: number[];
  illumination: number[];
}

@Component
export struct ControlPage {
  @Consume smartFarm: SmartFarm;
  @StorageLink("token") token: string = "";
  // Web控制器
  private webController: webview.WebviewController = new webview.WebviewController();
  // 数据历史记录
  @State temperatureHistory: Array<number> = [];
  @State humidityHistory: Array<number> = [];
  @State illuminationHistory: Array<number> = [];
  // 定时器
  private dataUpdateInterval: number = -1;
  // 模式状态：true为实时模式，false为每小时模式
  @State isRealtimeMode: boolean = true;

  aboutToAppear(): void {
    // 初始化历史数据
    this.initializeHistoryData();

    // 开始定时更新数据
    this.startDataUpdate();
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
    }
  }

  // 秋天每小时平均数据
  private readonly henanAutumnHourlyData: HourlyData = {
    temperature: [16, 15, 15, 14, 14, 15, 16, 18, 20, 22, 24, 25, 26, 27, 27, 26, 25, 23, 21, 19, 18, 17, 17, 16],
    humidity: [75, 77, 78, 80, 82, 80, 75, 70, 65, 60, 55, 52, 50, 48, 48, 50, 55, 60, 65, 70, 72, 73, 74, 75],
    illumination: [0, 0, 0, 0, 10, 50, 200, 500, 800, 1200, 1500, 1800, 2000, 2100, 2000, 1800, 1200, 600, 200, 50, 10,
      0, 0, 0]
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

  // 从SmartFarm获取最新数据并更新历史记录
  private updateDataFromSmartFarm(): void {
    // 获取最新数据
    const temp = this.smartFarm.temperature ? parseFloat(this.smartFarm.temperature) : 0;
    const humidity = this.smartFarm.humidity ? parseFloat(this.smartFarm.humidity) : 0;
    const illumination = this.smartFarm.illumination ? parseFloat(this.smartFarm.illumination) : 0;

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

    // 更新Web页面中的数据（Web端会检查是否为实时模式）
    this.updateWebChartData();
  }

  // 更新Web页面中的图表数据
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
        illumination: [${this.henanAutumnHourlyData.illumination.join(',')}]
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
        window.illuminationChart.data.labels = Array.from({length: 24}, (_, i) => \`\${i}时\`);
        window.illuminationChart.update();
        
        // 更新统计信息
        const max = Math.max(...window.illuminationData);
        const min = Math.min(...window.illuminationData);
        const avg = (window.illuminationData.reduce((a, b) => a + b, 0) / window.illuminationData.length).toFixed(1);
        
        document.getElementById('illMax').textContent = max;
        document.getElementById('illMin').textContent = min;
        document.getElementById('illAvg').textContent = avg;
      }
      
      // 更新图表标题
      document.querySelectorAll('.chart-header span').forEach(header => {
        header.textContent = '每小时';
      });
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
      document.querySelectorAll('.chart-header span').forEach(header => {
        header.textContent = '实时';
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
              methodList: ["switchToRealtimeMode", "switchToHourlyMode"],
              controller: this.webController
            })
            .onPageEnd((event) => {
              console.log('页面加载完成');
              // 页面加载完成后，初始化数据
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