import { CloudDBService } from '../service/CloudDBService';
import { sensor_data } from '../model/sensor_data';
import router from '@ohos.router';
import {
  drawTemperatureChart,
  drawHumidityChart,
  drawIlluminationChart,
  findNearestDataPoint
} from '../components/ChartDrawer';

// 定义日期选择器选项的接口
interface DateSelectOption {
  value: string;
  text: string;
}

@Entry
@Component
struct TotalPagePreview {
  // Canvas上下文
  private temperatureCanvasRef: CanvasRenderingContext2D = new CanvasRenderingContext2D();
  private humidityCanvasRef: CanvasRenderingContext2D = new CanvasRenderingContext2D();
  private illuminationCanvasRef: CanvasRenderingContext2D = new CanvasRenderingContext2D();
  // Canvas就绪标志
  private tempCanvasReady: boolean = false;
  private humCanvasReady: boolean = false;
  private illuCanvasReady: boolean = false;
  // 状态管理
  @State allSensorData: sensor_data[] = [];
  @State selectedDate: string = '';
  @State availableDates: string[] = [];
  @State dateOptions: DateSelectOption[] = [];
  @State isLoading: boolean = false;
  // 24小时数据
  @State temperatureData: number[] = [];
  @State humidityData: number[] = [];
  @State illuminationData: number[] = [];
  // 选中的数据点索引
  @State selectedTempIndex: number = -1;
  @State selectedHumIndex: number = -1;
  @State selectedIlluIndex: number = -1;

  // 页面加载
  async aboutToAppear() {
    console.log('[TotalPagePreview] 页面加载');

    // 初始化数据库
    const initSuccess = await CloudDBService.init(getContext(this));
    if (!initSuccess) {
      console.error('[TotalPagePreview] 数据库初始化失败');
      return;
    }

    console.log('[TotalPagePreview] 数据库初始化成功，开始查询数据');

    // 查询所有数据
    await this.loadAllData();
  }

  // 查询所有数据
  private async loadAllData() {
    this.isLoading = true;
    try {
      // 查询所有数据
      const result = await CloudDBService.queryCrop('');
      if (result && result.length > 0) {
        this.allSensorData = result;
        console.log(`[loadAllData] 查询到${result.length}条数据`);

        // 提取可用日期
        this.extractAvailableDates();

        // 选择最新日期
        if (this.availableDates.length > 0) {
          this.selectedDate = this.availableDates[this.availableDates.length - 1];
          console.log(`[loadAllData] 默认选择日期: ${this.selectedDate}`);

          // 处理该日期的数据
          this.processDateData(this.selectedDate);
        }
      } else {
        console.log('[loadAllData] 没有查询到数据');
      }
    } catch (err) {
      console.error('[loadAllData] 查询失败:', JSON.stringify(err));
    } finally {
      this.isLoading = false;
    }
  }

  // 提取可用日期列表
  private extractAvailableDates() {
    const dateSet = new Set<string>();

    this.allSensorData.forEach((item: sensor_data) => {
      const recTime = this.getRecTime(item);
      if (recTime && recTime.length >= 10) {
        // 提取日期部分 "YYYY-MM-DD"
        const dateStr = recTime.substring(0, 10);
        dateSet.add(dateStr);
      }
    });

    // 转换为数组并排序
    this.availableDates = Array.from(dateSet).sort();

    // 更新下拉选项
    this.dateOptions = this.availableDates.map(date => {
      const option: DateSelectOption = {
        value: date,
        text: date
      };
      return option;
    });

    console.log(`[extractAvailableDates] 找到${this.availableDates.length}个日期: ${this.availableDates.join(', ')}`);
  }

  // 处理指定日期的数据
  private processDateData(date: string) {
    console.log(`[processDateData] 处理日期: ${date}`);

    // 初始化24小时数组
    const tempArray: number[] = new Array(24).fill(0);
    const humArray: number[] = new Array(24).fill(0);
    const illuArray: number[] = new Array(24).fill(0);
    const counts: number[] = new Array(24).fill(0);

    let matchCount = 0;

    // 遍历所有数据，筛选指定日期
    this.allSensorData.forEach((item: sensor_data) => {
      const recTime = this.getRecTime(item);
      if (!recTime || recTime.length < 13) {
        return;
      }

      // 提取日期和小时
      const dateStr = recTime.substring(0, 10);
      if (dateStr !== date) {
        return;
      }

      matchCount++;

      const hour = parseInt(recTime.substring(11, 13));
      if (isNaN(hour) || hour < 0 || hour >= 24) {
        return;
      }

      // 获取数据
      const temp = this.getTemperature(item);
      const hum = this.getHumidity(item);
      const illu = this.getLightIntensity(item);

      // 累加
      tempArray[hour] += temp;
      humArray[hour] += hum;
      illuArray[hour] += illu;
      counts[hour]++;
    });

    console.log(`[processDateData] 找到${matchCount}条数据`);

    // 计算平均值
    for (let i = 0; i < 24; i++) {
      if (counts[i] > 0) {
        tempArray[i] = Math.round((tempArray[i] / counts[i]) * 10) / 10;
        humArray[i] = Math.round((humArray[i] / counts[i]) * 10) / 10;
        illuArray[i] = Math.round((illuArray[i] / counts[i]) * 10) / 10;
      }
    }

    // 更新状态
    this.temperatureData = tempArray;
    this.humidityData = humArray;
    this.illuminationData = illuArray;

    console.log(`[processDateData] 温度: [${tempArray.slice(0, 5).join(', ')}...], 湿度: [${humArray.slice(0, 5)
      .join(', ')}...], 光照: [${illuArray.slice(0, 5).join(', ')}...]`);

    // 绘制图表
    this.drawAllCharts();
  }

  // 绘制所有图表
  private drawAllCharts() {
    console.log(`[drawAllCharts] Canvas状态 - 温度:${this.tempCanvasReady}, 湿度:${this.humCanvasReady}, 光照:${this.illuCanvasReady}`);

    if (this.tempCanvasReady && this.temperatureData.length > 0) {
      console.log('[drawAllCharts] 绘制温度图表');
      drawTemperatureChart(this.temperatureCanvasRef, 300, 150, this.temperatureData, this.selectedTempIndex);
    }

    if (this.humCanvasReady && this.humidityData.length > 0) {
      console.log('[drawAllCharts] 绘制湿度图表');
      drawHumidityChart(this.humidityCanvasRef, 300, 150, this.humidityData, this.selectedHumIndex);
    }

    if (this.illuCanvasReady && this.illuminationData.length > 0) {
      console.log('[drawAllCharts] 绘制光照图表');
      drawIlluminationChart(this.illuminationCanvasRef, 300, 150, this.illuminationData, this.selectedIlluIndex);
    }
  }

  // 温度图表触摸事件
  private onTempChartTouch(event: TouchEvent) {
    if (event.type === TouchType.Down || event.type === TouchType.Move) {
      const touch = event.touches[0];
      const index = findNearestDataPoint(touch.x, touch.y, 300, 150, this.temperatureData);
      if (index >= 0) {
        this.selectedTempIndex = index;
        this.drawAllCharts();
      }
    } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
      // 触摸结束后延迟清除选中状态
      setTimeout(() => {
        this.selectedTempIndex = -1;
        this.drawAllCharts();
      }, 1500);
    }
  }

  // 湿度图表触摸事件
  private onHumChartTouch(event: TouchEvent) {
    if (event.type === TouchType.Down || event.type === TouchType.Move) {
      const touch = event.touches[0];
      const index = findNearestDataPoint(touch.x, touch.y, 300, 150, this.humidityData);
      if (index >= 0) {
        this.selectedHumIndex = index;
        this.drawAllCharts();
      }
    } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
      setTimeout(() => {
        this.selectedHumIndex = -1;
        this.drawAllCharts();
      }, 1500);
    }
  }

  // 光照图表触摸事件
  private onIlluChartTouch(event: TouchEvent) {
    if (event.type === TouchType.Down || event.type === TouchType.Move) {
      const touch = event.touches[0];
      const index = findNearestDataPoint(touch.x, touch.y, 300, 150, this.illuminationData);
      if (index >= 0) {
        this.selectedIlluIndex = index;
        this.drawAllCharts();
      }
    } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
      setTimeout(() => {
        this.selectedIlluIndex = -1;
        this.drawAllCharts();
      }, 1500);
    }
  }

  // 日期选择变化
  private onDateChange(index: number) {
    if (index >= 0 && index < this.availableDates.length) {
      this.selectedDate = this.availableDates[index];
      console.log(`[onDateChange] 选择日期: ${this.selectedDate}`);
      this.processDateData(this.selectedDate);
    }
  }

  // 获取数据的辅助方法
  private getRecTime(item: sensor_data): string {
    try {
      return item.getRec_time() || '';
    } catch (e) {
      return '';
    }
  }

  private getTemperature(item: sensor_data): number {
    try {
      const val = item.getTemperature();
      return typeof val === 'number' ? val : 0;
    } catch (e) {
      return 0;
    }
  }

  private getHumidity(item: sensor_data): number {
    try {
      const val = item.getHumidity();
      return typeof val === 'number' ? val : 0;
    } catch (e) {
      return 0;
    }
  }

  private getLightIntensity(item: sensor_data): number {
    try {
      const val = item.getLight_intensity();
      return typeof val === 'number' ? val : 0;
    } catch (e) {
      return 0;
    }
  }

  // 计算平均值
  private calculateAverage(data: number[]): number {
    if (!data || data.length === 0) {
      return 0;
    }
    const validData = data.filter(v => v > 0);
    if (validData.length === 0) {
      return 0;
    }
    const sum = validData.reduce((a, b) => a + b, 0);
    return Math.round((sum / validData.length) * 10) / 10;
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .onClick(() => {
            router.back();
          })

        Text('环境数据总览')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('')
          .width(24)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FFFFFF')

      Scroll() {
        Column() {
          // 日期选择区域
          Column() {
            Row({ space: 10 }) {
              Text('选择日期:')
                .fontSize(16)
                .fontColor('#666666')

              Select(this.dateOptions)
                .selected(this.availableDates.indexOf(this.selectedDate))
                .value(this.selectedDate)
                .font({ size: 16 })
                .optionFont({ size: 16 })
                .layoutWeight(1)
                .onSelect((index: number) => {
                  this.onDateChange(index);
                })
            }
            .width('100%')
            .padding(16)

            Text(`所选日期: ${this.selectedDate}`)
              .fontSize(14)
              .fontColor('#999999')
              .padding({ left: 16, bottom: 16 })
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .margin({ bottom: 12 })

          // 统计数据卡片
          Row({ space: 12 }) {
            Column() {
              Text('温度')
                .fontSize(12)
                .fontColor('#999999')
              Text(`${this.calculateAverage(this.temperatureData)}°C`)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FF6600')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .padding(12)
            .backgroundColor('#FFFFFF')
            .borderRadius(8)

            Column() {
              Text('湿度')
                .fontSize(12)
                .fontColor('#999999')
              Text(`${this.calculateAverage(this.humidityData)}%`)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#007DFF')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .padding(12)
            .backgroundColor('#FFFFFF')
            .borderRadius(8)

            Column() {
              Text('光照')
                .fontSize(12)
                .fontColor('#999999')
              Text(`${this.calculateAverage(this.illuminationData)}lux`)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#4CAF50')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .padding(12)
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
          }
          .width('100%')
          .padding({ left: 12, right: 12 })
          .margin({ bottom: 16 })

          // 24小时数据趋势
          Text('24小时数据趋势')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .padding({ left: 16, bottom: 12 })

          // 温度图表
          Column() {
            Text('温度变化')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ bottom: 12 })

            Canvas(this.temperatureCanvasRef)
              .width('100%')
              .height(150)
              .backgroundColor('#F5F5F5')
              .onReady(() => {
                console.log('[Canvas] 温度Canvas就绪');
                this.tempCanvasReady = true;
                this.drawAllCharts();
              })
              .onTouch((event: TouchEvent) => {
                this.onTempChartTouch(event);
              })
          }
          .width('90%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ bottom: 16 })

          // 湿度图表
          Column() {
            Text('湿度变化')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ bottom: 12 })

            Canvas(this.humidityCanvasRef)
              .width('100%')
              .height(150)
              .backgroundColor('#F5F5F5')
              .onReady(() => {
                console.log('[Canvas] 湿度Canvas就绪');
                this.humCanvasReady = true;
                this.drawAllCharts();
              })
              .onTouch((event: TouchEvent) => {
                this.onHumChartTouch(event);
              })
          }
          .width('90%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ bottom: 16 })

          // 光照图表
          Column() {
            Text('光照变化')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ bottom: 12 })

            Canvas(this.illuminationCanvasRef)
              .width('100%')
              .height(150)
              .backgroundColor('#F5F5F5')
              .onReady(() => {
                console.log('[Canvas] 光照Canvas就绪');
                this.illuCanvasReady = true;
                this.drawAllCharts();
              })
              .onTouch((event: TouchEvent) => {
                this.onIlluChartTouch(event);
              })
          }
          .width('90%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ bottom: 16 })
        }
        .width('100%')
      }
      .layoutWeight(1)
      .backgroundColor('#F0F0F0')
    }
    .width('100%')
    .height('100%')
  }
}
