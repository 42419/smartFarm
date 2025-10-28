import { SmartHome } from '../model/SmartHome'
import display from '@ohos.display';
import http from '@ohos.net.http';
import router from '@ohos.router';
import window from '@ohos.window';

/* ---------------- 数据模型定义 ---------------- */
export interface RainItem {
  time: string;
  probability: number
}

interface Point {
  x: number;
  y: number
}

/* ---------------- 降雨预测曲线图（保持不变） ---------------- */
@Component
struct RainCurveChart {
  @Link rainList: RainItem[]
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D()
  private chartHeight: number = 240

  build() {
    Column() {
      Text('未来24小时降雨预测')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
        .padding({ bottom: 12, left: 4 })
      Canvas(this.ctx)
        .width('100%')
        .height(this.chartHeight)
        .backgroundColor(Color.White)
        .borderRadius(12)
        .margin({ bottom: 8 })
        .onReady(() => this.draw())
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(16)
    .padding(16)
  }

  private draw(): void {
    const w = 350, h = this.chartHeight, pad = 30
    if (!this.rainList.length) {
      this.empty(w, h);
      return
    }
    const prob = this.rainList.map(v => v.probability)
    const labs = this.rainList.map(v => v.time)
    const ctx = this.ctx
    ctx.clearRect(0, 0, w, h)
    this.axes(ctx, w, h, pad)
    this.grid(ctx, w, h, pad, prob, labs)
    this.curve(ctx, w, h, pad, prob)
  }

  private empty(w: number, h: number) {
    const c = this.ctx
    c.fillStyle = '#999';
    c.font = '20px sans-serif';
    c.textAlign = 'center';
    c.textBaseline = 'middle'
    c.fillText('暂无降雨数据', w / 2, h / 2)
  }

  private axes(ctx: CanvasRenderingContext2D, w: number, h: number, p: number) {
    ctx.beginPath();
    ctx.strokeStyle = '#DDD';
    ctx.lineWidth = 2
    ctx.moveTo(p, h - p);
    ctx.lineTo(w - p, h - p)
    ctx.moveTo(p, h - p);
    ctx.lineTo(p, p);
    ctx.stroke()
  }

  private grid(ctx: CanvasRenderingContext2D, w: number, h: number, p: number, d: number[], labs: string[]) {
    ctx.strokeStyle = '#F5F5F5';
    ctx.lineWidth = 1.5
    for (let i = 0; i <= 100; i += 20) {
      const y = h - p - (i / 100) * (h - 2 * p)
      ctx.beginPath();
      ctx.moveTo(p, y);
      ctx.lineTo(w - p, y);
      ctx.stroke()
      ctx.fillStyle = '#555';
      ctx.font = '14px sans-serif';
      ctx.textAlign = 'right';
      ctx.textBaseline = 'middle'
      ctx.fillText(`${i}%`, p - 5, y)
    }
    const dw = w - 2 * p
    labs.forEach((t, i) => {
      const x = p + (d.length > 1 ? (i / (d.length - 1)) * dw : dw / 2)
      ctx.fillStyle = '#555';
      ctx.font = '14px sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'top'
      ctx.fillText(t, x, h - p + 8)
    })
  }

  private curve(ctx: CanvasRenderingContext2D, w: number, h: number, p: number, data: number[]) {
    const pts: Point[] = []
    const dw = w - 2 * p, dh = h - 2 * p
    data.forEach((v, i) => {
      const x = p + (data.length > 1 ? (i / (data.length - 1)) * dw : dw / 2)
      const y = h - p - (Math.max(0, Math.min(100, v)) / 100) * dh
      pts.push({ x, y })
    })
    if (pts.length >= 2) {
      ctx.beginPath();
      ctx.strokeStyle = '#2196F3';
      ctx.lineWidth = 3;
      ctx.lineCap = 'round';
      ctx.lineJoin = 'round'
      ctx.moveTo(pts[0].x, pts[0].y)
      for (let i = 0; i < pts.length - 1; i++) {
        const p0 = pts[i], p1 = pts[i + 1], prev = pts[i - 1] || p0, next = pts[i + 2] || p1
        const cp1x = p0.x + (p1.x - prev.x) / 6, cp1y = p0.y + (p1.y - prev.y) / 6
        const cp2x = p1.x - (next.x - p0.x) / 6, cp2y = p1.y - (next.y - p0.y) / 6
        ctx.bezierCurveTo(cp1x, cp1y, cp2x, cp2y, p1.x, p1.y)
      }
      ctx.stroke()
    }
    pts.forEach(pt => {
      ctx.beginPath();
      ctx.arc(pt.x, pt.y, 6, 0, Math.PI * 2);
      ctx.fillStyle = '#2196F3';
      ctx.fill()
      ctx.strokeStyle = '#FFF';
      ctx.lineWidth = 2;
      ctx.stroke()
    })
  }
}

/* ---------------- 农场概览（保持不变） ---------------- */
@Component
struct OverviewCard {
  icon?: Resource
  label?: string
  value?: string

  build() {
    Row({ space: 8 }) {
      Image(this.icon ?? $r('app.media.area_icon'))
        .width(24)
        .height(24)
        .fillColor('#2E7D32')
      Column({ space: 2 }) {
        Text(this.label ?? '').fontSize(12).fontColor('#666666')
        Text(this.value ?? '').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#212121')
      }
    }
    .width('100%').padding(12).backgroundColor(Color.White).borderRadius(10)
  }
}

@Builder
function FarmOverview() {
  Column({ space: 12 }) {
    Text('农场概览')
      .fontSize(18)
      .fontWeight(FontWeight.Medium)
      .fontColor('#212121')
      .width('100%')
      .padding({ left: 4 })
    Column({ space: 10 }) {
      Row({ space: 10 }) {
        OverviewCard({ icon: $r('app.media.area_icon'), label: '种植面积', value: '8.5公顷' }).layoutWeight(1)
        OverviewCard({ icon: $r('app.media.crop_icon'), label: '农作物', value: '小麦、大豆' }).layoutWeight(1)
      }

      Row({ space: 10 }) {
        OverviewCard({ icon: $r('app.media.cycle_icon'), label: '生长周期', value: '第45天' }).layoutWeight(1)
        OverviewCard({ icon: $r('app.media.yield_icon'), label: '预计产量', value: '6.8吨/公顷' }).layoutWeight(1)
      }
    }.width('100%')
  }
  .width('90%')
  .backgroundColor('#F0F9F0')
  .borderRadius(16)
  .border({ width: 1, color: '#D6E9D6' })
  .padding(16)
}

/* ---------------- 实时监控模块（核心修改：从SmartHome获取数据） ---------------- */
@Component
struct SoilHumidityCard {
  @Consume smartHome: SmartHome; // 消费全局SmartHome实例

  // 动态获取土壤湿度（默认50，空数据时显示"--"），限制小数点后两位
  private getHumidity(): number {
    const baseValue = this.smartHome.humidity ? parseFloat(this.smartHome.humidity) : 50;
    // 保留小数点后两位（四舍五入）
    return Math.round((baseValue + 20) * 100) / 100;
  }

  private color() {
    return this.getHumidity() < 60 ? '#FF5722' : '#00C853'
  }

  private text() {
    return this.getHumidity() < 60 ? '干旱' : '适宜'
  }

  build() {
    Column({ space: 12 }) {
      Text('土壤湿度')
        .fontSize(14)
        .fontColor('#666666')
        .width('100%')
        .textAlign(TextAlign.Center)

      Stack() {
        Circle()
          .width(90)
          .height(90)
          .stroke('#F0F0F0')
          .strokeWidth(12)
          .fill(Color.Transparent)
        Circle()
          .width(90)
          .height(90)
          .stroke(this.color())
          .strokeWidth(12)
          .fill(Color.Transparent)
          .strokeDashArray([this.len(this.getHumidity()), this.len(100 - this.getHumidity())])
          .rotate({ angle: -45 })
          .strokeLineCap(1)

        Column({ space: 2 }) {
          // 空数据显示"--"，有数据显示百分比（保留两位小数）
          Text(this.smartHome.humidity ? `${this.getHumidity().toFixed(2)}%` : "--")
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#212121')
          Text(this.text()).fontSize(12).fontColor(this.color())
        }
      }
      .width(90)
      .height(90)
      .alignContent(Alignment.Center)
    }
    // 左侧卡片固定高度（与右侧保持一致）
    .width('100%')
    .height(160)
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .border({ width: 1, color: '#EEEEEE' })
  }

  private len(p: number): number {
    return Math.PI * (90 - 12) * (p / 100)
  }
}

// 2. 通用环境卡片：添加固定高度，数值限制两位小数
@Component
struct CenteredEnvCard {
  icon?: Resource
  label: string = ''
  @Prop value: string = '' // 使用@Prop确保数据变化时重新渲染
  unit: string = ''

  // 处理数值：限制最多小数点后两位
  private formatValue(val: string): string {
    // 空值或非数字直接返回原内容
    if (!val || isNaN(parseFloat(val))) {
      return val;
    }
    const num = parseFloat(val);
    // 保留两位小数（去除末尾无用的0和小数点）
    return num.toFixed(2).replace(/\.?0*$/, '');
  }

  // 获取完整显示值（包含单位）
  private getDisplayValue(): string {
    // 如果值包含单位，直接返回
    if (this.value && (this.value.includes('Lux') || this.value.includes('℃') || this.value.includes('%'))) {
      return this.value;
    }
    // 否则格式化数值并添加单位
    const formattedValue = this.formatValue(this.value);
    if (formattedValue === '--' || formattedValue === '') {
      return `-- ${this.unit}`;
    }
    return `${formattedValue} ${this.unit}`;
  }

  build() {
    Row({ space: 8 }) {
      Image(this.icon).width(24).height(24)
      Column({ space: 2 }) {
        Text(this.label).fontSize(14).fontColor('#666666')
        // 数值加粗，显示处理后的两位小数格式（包含单位）
        Text(this.getDisplayValue())
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#212121')
      }
      .alignItems(HorizontalAlign.Center)
    }
    // 右侧卡片固定高度（与左侧土壤湿度卡片一致）
    .width('100%')
    .height(74)
    .justifyContent(FlexAlign.Center)
    .padding({
      top: 8,
      bottom: 8,
      left: 6,
      right: 8
    })
    .backgroundColor(Color.White)
    .borderRadius(12)
    .border({ width: 1, color: '#EEEEEE' })
  }
}

@Component
struct RealTimeMonitor {
  @Consume smartHome: SmartHome; // 消费全局SmartHome实例

  build() {
    Column({ space: 12 }) {
      // 标题
      Text('实时监控')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#212121')
        .width('100%')
        .padding({ left: 4 });
      // 主布局
      Row({ space: 12 }) {
        // 土壤湿度卡片（已添加固定高度）
        SoilHumidityCard().width('40%');
        // 右侧列（光照 + 温湿度）
        Column({ space: 12 }) {
          // 光照卡片（已添加固定高度和数值格式化）
          CenteredEnvCard({
            icon: $r('app.media.sun'),
            label: '光照',
            value: this.smartHome.illumination || "--",
            unit: 'Lux'
          }).width('100%');
          // 温湿度卡片（内联原TempHumidCard逻辑，已添加固定高度）
          Row({ space: 8 }) {
            // 温度卡片
            CenteredEnvCard({
              icon: $r('app.media.temp_icon'),
              label: '温度',
              value: this.smartHome.temperature || "--",
              unit: '℃'
            }).width('48%');
            // 湿度卡片
            CenteredEnvCard({
              icon: $r('app.media.humid_icon'),
              label: '湿度',
              value: this.smartHome.humidity || "--",
              unit: '%'
            }).width('48%');
          }
        }
        .width('60%')
        .justifyContent(FlexAlign.Center);
      }
      .width('100%');
    }
    .width('90%')
    .padding(0);
  }
}

/* ---------------- 预警信息（保持不变） ---------------- */
@Builder
function WarningInfo() {
  Column({ space: 12 }) {
    Text('预警信息')
      .fontSize(18)
      .fontWeight(FontWeight.Medium)
      .fontColor('#2E7D32')
      .width('100%')
      .padding({ left: 4 })
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        Image($r('app.media.warning_icon')).width(24).height(24).fillColor('#FF5722')
        Column({ space: 2 }) {
          Text('干旱预警').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#212121')
          Text('未来7天降雨量不足，建议增加灌溉频次').fontSize(14).fontColor('#666666')
          Text('今天 08:15').fontSize(12).fontColor('#999999')
        }.width('100%').alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding(12)
      .backgroundColor('#FFF3E0')
      .borderRadius(12)
      .border({ width: 1, color: '#EEEEEE' })

      Text('查看全部 >').fontSize(14).fontColor('#2E7D32').width('100%').textAlign(TextAlign.Center)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .border({ width: 1, color: '#EEEEEE' })
  }.width('90%')
}

/* ---------------- 天气数据模型 ---------------- */
interface WeatherData {
  city: string
  weather: string
  temperature: string
  humidity: string
  windpower: string
  reporttime: string
}

/* ---------------- 天气卡片（使用高德天气API） ---------------- */
@Component
struct WeatherCardComponent {
  @State weatherData: WeatherData = {
    city: '星露谷',
    weather: '--',
    temperature: '--℃',
    humidity: '--%',
    windpower: '--km/h',
    reporttime: ''
  }
  @State isLoading: boolean = false
  @State hasError: boolean = false
  // 高德API Key - 实际项目中应该从配置文件或环境变量中获取
  private readonly API_KEY = 'f3e88543b19d734be2c0bcfac502a88a'
  private readonly CITY_CODE = '410202'

  aboutToAppear() {
    this.fetchWeatherData()
    // 每30分钟更新一次天气数据
    setInterval(() => this.fetchWeatherData(), 30 * 60 * 1000)
  }

  private formatTime(timeString: string): string {
    const reportTime = new Date(timeString)
    return `${reportTime.getHours().toString().padStart(2, '0')}:${reportTime.getMinutes().toString().padStart(2, '0')}`
  }

  // 根据天气状况返回对应的图标资源
  private getWeatherIcon(weather: string): Resource {
    const weatherLower = weather.toLowerCase()
    if (weatherLower.includes('雨') || weatherLower.includes('shower') || weatherLower.includes('rain')) {
      return $r('app.media.rain')
    } else if (weatherLower.includes('阴') || weatherLower.includes('overcast') || weatherLower.includes('yin')) {
      return $r('app.media.yin')
    } else if (weatherLower.includes('雪') || weatherLower.includes('snow')) {
      return $r('app.media.snow')
    } else if (weatherLower.includes('雾') || weatherLower.includes('fog') || weatherLower.includes('mist') ||
    weatherLower.includes('haze')) {
      return $r('app.media.fog')
    } else if (weatherLower.includes('晴') || weatherLower.includes('sunny') || weatherLower.includes('clear') ||
    weatherLower.includes('sun')) {
      return $r('app.media.sun')
    } else if (weatherLower.includes('多云') || weatherLower.includes('cloudy') || weatherLower.includes('cloud')) {
      return $r('app.media.cloudy')
    } else if (weatherLower.includes('冰雹') || weatherLower.includes('hail') || weatherLower.includes('bingbao')) {
      return $r('app.media.bingbao')
    } else {
      // 默认返回晴天图标
      return $r('app.media.sun')
    }
  }

  private async fetchWeatherData(): Promise<void> {
    if (this.isLoading) {
      return
    }

    this.isLoading = true
    this.hasError = false

    try {
      // 使用鸿蒙系统的http模块发送请求
      const httpRequest = http.createHttp()
      const response: http.HttpResponse = await httpRequest.request(
        `https://restapi.amap.com/v3/weather/weatherInfo?city=${this.CITY_CODE}&extensions=base&output=JSON&key=${this.API_KEY}`,
        {
          method: http.RequestMethod.GET,
          header: {
            'Content-Type': 'application/json'
          },
          readTimeout: 10000,
          connectTimeout: 10000
        }
      )

      if (response.responseCode === 200 && response.result) {
        const data: ESObject = JSON.parse(response.result.toString())
        if (data.status === '1' && data.lives && data.lives.length > 0) {
          const weather: ESObject = data.lives[0]
          // 根据高德API响应格式正确解析数据
          this.weatherData = {
            city: weather.city ? `${weather.province || ''}${weather.city}` : '星露谷',
            weather: weather.weather || '未知',
            temperature: `${weather.temperature}℃`,
            humidity: `${weather.humidity}%`,
            windpower: weather.windpower.includes('≤') ? `${weather.windpower}级` : `${weather.windpower}级`,
            reporttime: weather.reporttime || ''
          }
          console.log('天气数据更新成功:', this.weatherData)
        } else {
          throw new Error(`API返回错误: ${data.info || '未知错误'}`)
        }
      } else {
        throw new Error(`HTTP请求失败: ${response.responseCode}`)
      }

      httpRequest.destroy()
    } catch (error) {
      console.error('获取天气数据失败:', error)
      this.hasError = true
      // 保持默认数据，不更新UI
    } finally {
      this.isLoading = false
    }
  }

  build() {
    Column({ space: 0 }) {
      Row({ space: 0 }) {
        Column({ space: 10 }) {
          Row({ space: 8 }) {
            Image(this.getWeatherIcon(this.weatherData.weather)).width(32).height(32)
            if (this.isLoading) {
              Text('加载中...').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#212121')
            } else {
              Text(this.weatherData.weather).fontSize(16).fontWeight(FontWeight.Bold).fontColor('#212121')
              Text(this.weatherData.temperature).fontSize(16).fontWeight(FontWeight.Bold).fontColor('#212121')
            }
          }

          Row({ space: 16 }) {
            Text(`湿度 ${this.weatherData.humidity}`).fontSize(14).fontColor('#212121')
            Text(`风速 ${this.weatherData.windpower}`).fontSize(14).fontColor('#212121')
          }
        }
        .width('55%').padding(16).justifyContent(FlexAlign.Center)

        Divider().width(1).height('16%')
        Column({ space: 8 }) {
          Text(this.weatherData.city).fontSize(15).fontColor('#212121').fontWeight(FontWeight.Bold)
          if (this.weatherData.reporttime) {
            Text(`更新于 ${this.formatTime(this.weatherData.reporttime)}`)
              .fontSize(13).fontColor('#212121')
          } else {
            Text(`更新于 ${new Date().getHours().toString().padStart(2, '0')}:${new Date().getMinutes()
              .toString()
              .padStart(2, '0')}`)
              .fontSize(13).fontColor('#212121')
          }
          if (this.hasError) {
            Text('天气获取失败').fontSize(12).fontColor('#FF5722').margin({ top: 4 })
          }
        }
        .width('45%').padding(16).justifyContent(FlexAlign.Center)
      }
    }
    .width('90%')
    .backgroundColor('#F0F9F0')
    .borderRadius(16)
    .border({ width: 1, color: '#D6E9D6' })
    .onClick(() => {
      // 点击刷新天气数据
      if (!this.isLoading) {
        this.fetchWeatherData()
      }
    })
  }
}

@Builder
function WeatherCard() {
  WeatherCardComponent()
}

@Component
struct Images {
  @State showOverlay: boolean = false

  build() {
    Row() {
      Stack() {
        Image($r('app.media.bg_off'))
          .width('90%')
          .height(200) // 设置固定高度，确保图片有明确的高度
          .borderRadius(16)
          .border({ width: 1, color: '#D6E9D6' })

        // 半透明黑色毛玻璃遮罩 - 使用透明度和毛玻璃实现淡入淡出效果
        Column()
          .width('90%')
          .height(200) // 与图片相同的高度
          .borderRadius(16)
          .backgroundColor(Color.Black)
          .opacity(this.showOverlay ? 0.6 : 0) // 增加不透明度，使毛玻璃效果更明显
          .backdropBlur(this.showOverlay ? 15 : 0) // 增强毛玻璃效果
          .blur(20) // 添加额外的模糊效果，增强毛玻璃质感
          .animation({
            duration: 300, // 动画持续时间300ms
            curve: Curve.EaseInOut, // 使用缓动函数使动画更平滑
            delay: 0 // 无延迟
          })

        // 中间的图标和文字 - 只使用透明度实现淡入淡出效果，与遮罩同步
        Column({ space: 8 }) {
          Row({ space: 8 }) {
            Image($r('app.media.eye'))
              .width(24)
              .height(24)
              .fillColor(Color.White)
            Text('点击进入实时预览')
              .fontSize(16)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Medium)
          }
        }
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .opacity(this.showOverlay ? 1 : 0) // 透明度从0到1实现淡入淡出
        .animation({
          duration: 300, // 动画持续时间300ms
          curve: Curve.EaseInOut, // 使用缓动函数使动画更平滑
          delay: 0 // 无延迟，与遮罩同步出现
        })
      }
      .width('100%')
      .height(200) // Stack也设置相同高度，确保布局一致
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          // 手指按下时显示遮罩
          this.showOverlay = true
        } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
          // 手指抬起或取消时隐藏遮罩
          this.showOverlay = false
        }
      })
      .onHover((isHovering: boolean) => {
        // 鼠标悬停时显示/隐藏遮罩（适用于支持鼠标的设备）
        this.showOverlay = isHovering
      })
      .onClick(() => {
        // 点击缩放效果
        animateTo({
          duration: 200,
          curve: Curve.EaseInOut,
        }, () => {
          // 先旋转屏幕再跳转到横屏预览页面
          window.getLastWindow(getContext()).then((windowClass: window.Window) => {
            // 先设置横屏
            windowClass.setPreferredOrientation(window.Orientation.LANDSCAPE).then(() => {
              console.log('屏幕已设置为横屏');
              // 延迟一小段时间确保屏幕旋转完成
              setTimeout(() => {
                router.pushUrl({
                  url: 'pages/PreviewPage',
                  params: {}
                }).catch((err: Error) => {
                  console.error('路由跳转失败:', err);
                });
              }, 300); // 延迟300ms确保旋转动画完成
            }).catch((err: Error) => {
              console.error('设置横屏失败:', err);
              // 即使旋转失败也尝试跳转
              router.pushUrl({
                url: 'pages/PreviewPage',
                params: {}
              }).catch((jumpErr: Error) => {
                console.error('路由跳转失败:', jumpErr);
              });
            });
          }).catch((err: Error) => {
            console.error('获取窗口失败:', err);
            // 即使获取窗口失败也尝试跳转
            router.pushUrl({
              url: 'pages/PreviewPage',
              params: {}
            }).catch((jumpErr: Error) => {
              console.error('路由跳转失败:', jumpErr);
            });
          });
        })
      })
    }
    .width('100%')
    .height(200) // Row也设置相同高度，确保整个组件高度固定
    .justifyContent(FlexAlign.Center)
  }
}


/* ---------------- 主页面（核心：提供SmartHome实例，与第二个文档逻辑一致） ---------------- */
@Entry
@Component
export struct HomePage {
  // 1. 定义SmartHome实例（与第二个文档一致，可从华为云/传感器赋值）
  @Consume smartHome: SmartHome;
  // 降雨预测数据
  @State rainList: RainItem[] = [
    { time: '00:00', probability: 20 }, { time: '02:00', probability: 40 },
    { time: '04:00', probability: 70 }, { time: '06:00', probability: 90 },
    { time: '08:00', probability: 80 }, { time: '10:00', probability: 50 },
    { time: '12:00', probability: 20 }
  ]
  // 实时时间（保持不变）
  @State realTime: string = this.fmt()
  private timer: number = 0

  aboutToAppear() {
    // 1. 模拟从华为云获取数据（与第二个文档逻辑一致，实际项目替换为真实接口）
    // this.smartHome = new SmartHome("245Lux", "26℃", "58%", "20.00", "OFF", "ON", "OFF", "OFF");
    // 2. 实时时间更新
    this.timer = setInterval(() => this.realTime = this.fmt(), 1000)
  }

  aboutToDisappear() {
    clearInterval(this.timer)
  }

  private fmt(): string {
    const d = new Date()
    return `${d.getHours().toString().padStart(2, '0')}:${d.getMinutes().toString().padStart(2, '0')}`
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        // 标题栏（保持不变）
        Row() {
          Row() {
            Text('智慧农业').fontSize(24).fontColor('#2E7D32').fontWeight(FontWeight.Bold)
            Text('- 星露谷').fontSize(18).fontColor('#ff0090ff').fontWeight(FontWeight.Normal)
              .margin({ left: 8 })
          }
          .alignItems(VerticalAlign.Bottom)
          .layoutWeight(1)

          Blank()
          Image($r('app.media.bell_icon')).width(30).height(30)
          Image($r('app.media.setting_icon')).width(24).height(24).margin({ left: 12 })
        }.width('90%').height(56)

        Images()
        // 天气卡片（使用系统实时时间）
        WeatherCard()
        // 农场概览（保持不变）
        FarmOverview()
        // 实时监控（使用修改后的动态数据组件）
        RealTimeMonitor()
        // 降雨预测（保持不变）
        RainCurveChart({ rainList: $rainList })
        // 预警信息（保持不变）
        WarningInfo()
      }
      .width('100%').padding({ top: 12, bottom: 24 })
    }
    .backgroundColor(Color.White).scrollBar(BarState.Off)
  }
}