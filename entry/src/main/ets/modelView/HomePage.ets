import { SmartFarm } from '../model/SmartFarm'
import http from '@ohos.net.http';
import router from '@ohos.router';
import window from '@ohos.window';

/* ---------------- 数据模型定义 ---------------- */
export interface RainItem {
  time: string;
  probability: number
}

/* ---------------- 农场概览 ---------------- */
@Component
struct OverviewCard {
  icon?: Resource  // 图标资源
  label?: string   // 标签文本
  value?: string   // 数值文本

  build() {
    Row({ space: 8 }) {
      Image(this.icon ?? $r('app.media.area_icon'))
        .width(24)
        .height(24)
        .fillColor($r('app.color.huawei_green_light'))
      Column({ space: 2 }) {
        Text(this.label ?? '').fontSize(12).fontColor($r('app.color.text_secondary'))
        Text(this.value ?? '').fontSize(14).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
      }
    }
    .width('100%').padding(12).backgroundColor($r('app.color.background_gray')).borderRadius(10)
  }
}

@Builder
function FarmOverview() {
  Column({ space: 12 }) {
    Text('农场概览')
      .fontSize(18)
      .fontWeight(FontWeight.Medium)
      .fontColor($r('app.color.text_primary'))
      .width('100%')
      .padding({ left: 4 })
    Column({ space: 10 }) {
      Row({ space: 10 }) {
        OverviewCard({ icon: $r('app.media.area_icon'), label: '种植面积', value: '8.5公顷' }).layoutWeight(1)
        OverviewCard({ icon: $r('app.media.crop_icon'), label: '农作物', value: '黄瓜、茄子...' }).layoutWeight(1)
      }

      Row({ space: 10 }) {
        OverviewCard({ icon: $r('app.media.cycle_icon'), label: '生长周期', value: '第45天' }).layoutWeight(1)
        OverviewCard({ icon: $r('app.media.yield_icon'), label: '预计产量', value: '6.8吨/公顷' }).layoutWeight(1)
      }
    }.width('100%')
  }
  .width('90%')
  .backgroundColor($r('app.color.card_background_secondary_light'))
  .borderRadius(16)
  .padding(16)
}

/* ---------------- 实时监控模块 ---------------- */
@Component
struct SoilHumidityCard {
  @Consume smartFarm: SmartFarm;

  private color() {
    const humidity = this.smartFarm.soilHumidity ? parseFloat(this.smartFarm.soilHumidity) : 50;
    return humidity < 60 ? '#FF5722' : '#00C853'
  }

  private text() {
    const humidity = this.smartFarm.soilHumidity ? parseFloat(this.smartFarm.soilHumidity) : 50;
    return humidity < 60 ? '干旱' : '适宜'
  }

  build() {
    Column({ space: 12 }) {
      Text('土壤湿度')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .textAlign(TextAlign.Center)

      Stack() {
        Circle()
          .width(90)
          .height(90)
          .stroke($r('app.color.border_secondary_light'))
          .strokeWidth(12)
          .fill(Color.Transparent)
        Circle()
          .width(90)
          .height(90)
          .stroke(this.color())
          .strokeWidth(12)
          .fill(Color.Transparent)
          .strokeDashArray([this.len(this.smartFarm.soilHumidity ? parseFloat(this.smartFarm.soilHumidity) : 50),
            this.len(100 - (this.smartFarm.soilHumidity ? parseFloat(this.smartFarm.soilHumidity) : 50))])
          .rotate({ angle: -45 })
          .strokeLineCap(1)

        Column({ space: 2 }) {
          // 空数据显示"--"，有数据显示百分比（保留两位小数）
          Text(this.smartFarm.soilHumidity ? `${this.smartFarm.soilHumidity}%` : "--")
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text(this.text()).fontSize(12).fontColor(this.color())
        }
      }
      .width(90)
      .height(90)
      .alignContent(Alignment.Center)
    }
    // 左侧卡片固定高度
    .width('100%')
    .height(147)
    .padding(8)
    .backgroundColor($r('app.color.background_gray'))
    .borderRadius(16)
    .border({ width: 1, color: $r('app.color.border_light') })
  }

  private len(p: number): number {
    return Math.PI * (90 - 12) * (p / 100)
  }
}

// 通用环境卡片组件：显示环境数据（温度、湿度等）
@Component
struct CenteredEnvCard {
  icon?: Resource
  label: string = ''     // 数据标签（如"温度"、"湿度"）
  @Prop value: string = '' // 数据值，使用@Prop确保数据变化时重新渲染
  unit: string = ''      // 数据单位（如"℃"、"%"）

  // 格式化数值：限制最多小数点后两位，提高显示一致性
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
        Text(this.label).fontSize(14).fontColor($r('app.color.text_secondary'))
        // 数值加粗，显示处理后的两位小数格式（包含单位）
        Text(this.getDisplayValue())
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
      }
      .alignItems(HorizontalAlign.Center)
    }
    // 右侧卡片固定高度
    .width('100%')
    .height(68)
    .justifyContent(FlexAlign.Center)
    .padding({
      top: 8,
      bottom: 8,
      left: 2,
      right: 8
    })
    .backgroundColor($r('app.color.background_gray'))
    .borderRadius(12)
    .border({ width: 1, color: $r('app.color.border_light') })
  }
}

@Component
struct RealTimeMonitor {
  @Consume smartFarm: SmartFarm;

  build() {
    Column({ space: 12 }) {
      Text('实时监控')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .padding({ left: 4 });
      // 主布局
      Row({ space: 8 }) {
        // 土壤湿度卡片
        SoilHumidityCard().width('37%');
        // 右侧列
        Column({ space: 8 }) {
          // 光照卡片
          CenteredEnvCard({
            icon: $r('app.media.sun'),
            label: '光照',
            value: this.smartFarm.illumination || "--",
            unit: 'Lux'
          }).width('102%');
          // 温湿度卡片
          Row({ space: 6 }) {
            // 温度卡片
            CenteredEnvCard({
              icon: $r('app.media.temp_icon'),
              label: '温度',
              value: this.smartFarm.temperature || "--",
              unit: '℃'
            }).width('49%');
            // 湿度卡片
            CenteredEnvCard({
              icon: $r('app.media.humid_icon'),
              label: '湿度',
              value: this.smartFarm.airHumidity || "--",
              unit: '%'
            }).width('49%');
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

/* ---------------- 天气数据模型 ---------------- */
interface WeatherData {
  city: string
  weather: string
  temperature: string
  humidity: string
  windpower: string
  reporttime: string
}

/* ---------------- 天气卡片 ---------------- */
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
  // 高德API Key
  private readonly API_KEY = 'f3e88543b19d734be2c0bcfac502a88a'
  private readonly CITY_CODE = '410202'
  // 回调函数，用于更新HomePage的降雨数据
  private onWeatherUpdate?: (weather: string) => void
  // 回调函数，用于更新ControlPage的天气数据
  onControlPageWeatherUpdate?: (weather: string) => void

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
          // 将天气数据存储到AppStorage，供TotalPage使用
          if (weather.weather) {
            AppStorage.SetOrCreate('currentWeather', weather.weather);
            console.log('天气数据已存储到AppStorage:', weather.weather);
          }
          // 通知HomePage更新降雨预测数据
          if (this.onWeatherUpdate && weather.weather) {
            this.onWeatherUpdate(weather.weather)
          }
          // 通知TotalPage更新天气数据（只影响降雨预测）
          if (this.onControlPageWeatherUpdate && weather.weather) {
            this.onControlPageWeatherUpdate(weather.weather)
          }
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
              Text('加载中...').fontSize(16).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
            } else {
              Text(this.weatherData.weather).fontSize(16).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
              Text(this.weatherData.temperature).fontSize(16).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
            }
          }

          Row({ space: 16 }) {
            Text(`湿度 ${this.weatherData.humidity}`).fontSize(14).fontColor($r('app.color.text_primary'))
            Text(`风速 ${this.weatherData.windpower}`).fontSize(14).fontColor($r('app.color.text_primary'))
          }
        }
        .width('55%').padding(16).justifyContent(FlexAlign.Center)

        Divider().width(1).height('16%').color($r('app.color.border_light'))
        Column({ space: 8 }) {
          Text(this.weatherData.city).fontSize(15).fontColor($r('app.color.text_primary')).fontWeight(FontWeight.Bold)
          if (this.weatherData.reporttime) {
            Text(`更新于 ${this.formatTime(this.weatherData.reporttime)}`)
              .fontSize(13).fontColor($r('app.color.text_primary'))
          } else {
            Text(`更新于 ${new Date().getHours().toString().padStart(2, '0')}:${new Date().getMinutes()
              .toString()
              .padStart(2, '0')}`)
              .fontSize(13).fontColor($r('app.color.text_primary'))
          }
          if (this.hasError) {
            Text('天气获取失败').fontSize(12).fontColor($r('app.color.danger')).margin({ top: 4 })
          }
        }
        .width('45%').padding(16).justifyContent(FlexAlign.Center)
      }
    }
    .width('90%')
    .backgroundColor($r('app.color.card_background_secondary_light'))
    .borderRadius(16)
    // .border({ width: 1, color: '#D6E9D6' })
    .onClick(() => {
      if (!this.isLoading) {
        this.fetchWeatherData()
      }
    })
  }
}

@Builder
function WeatherCard(onWeatherUpdate?: (weather: string) => void) {
  WeatherCardComponent({ onControlPageWeatherUpdate: onWeatherUpdate })
}

@Component
struct Images {
  @State showOverlay: boolean = false

  build() {
    Row() {
      Stack() {
        Image($r('app.media.bg_off'))
          .width('90%')
          .height(200)
          .borderRadius(16)
          .border({ width: 1, color: $r('app.color.border_light') })

        // 半透明黑色毛玻璃遮罩 - 使用透明度和毛玻璃实现淡入淡出效果
        Column()
          .width('90%')
          .height(200)
          .borderRadius(16)
          .backgroundColor(Color.Black)
          .opacity(this.showOverlay ? 0.6 : 0)
          .backdropBlur(this.showOverlay ? 15 : 0)
          .blur(20)
          .animation({
            duration: 300,
            curve: Curve.EaseInOut,
            delay: 0
          })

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
          duration: 300,
          curve: Curve.EaseInOut, // 使用缓动函数使动画更平滑
          delay: 0
        })
      }
      .width('100%')
      .height(200)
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
        this.showOverlay = isHovering
      })
      .onClick(() => {
        // 先设置屏幕为横屏，然后跳转，使旋转和进入动画同时进行
        window.getLastWindow(getContext()).then((windowClass: window.Window) => {
          windowClass.setPreferredOrientation(window.Orientation.LANDSCAPE)
            .then(() => {
              console.log('HomePage: 屏幕已设置为横屏，准备跳转到预览页面');
              // 屏幕旋转后立即跳转
              router.pushUrl({
                url: 'pages/PreviewPage',
                params: {}
              }).catch((err: Error) => {
                console.error('路由跳转失败:', err);
              });
            })
            .catch((err: Error) => {
              console.error('HomePage: 设置横屏失败:', err);
              router.pushUrl({
                url: 'pages/PreviewPage',
                params: {}
              }).catch((err: Error) => {
                console.error('路由跳转失败:', err);
              });
            });
        }).catch((err: Error) => {
          console.error('HomePage: 获取窗口失败:', err);
          router.pushUrl({
            url: 'pages/PreviewPage',
            params: {}
          }).catch((err: Error) => {
            console.error('路由跳转失败:', err);
          });
        });
      })
    }
    .width('100%')
    .height(200)
    .justifyContent(FlexAlign.Center)
  }
}


/* ---------------- 主页面 ---------------- */
@Component
export struct HomePage {
  @Consume smartFarm: SmartFarm;  // 农场数据模型
  @State realTime: string = this.fmt()  // 实时时间显示
  private timer: number = 0  // 定时器ID

  // 悬浮球的拖拽偏移量
  @State private offsetX: number = 0
  @State private offsetY: number = 0
  @State private positionX: number = 0
  @State private positionY: number = 0

  private screenW: number = 0;
  private screenH: number = 0;

  aboutToAppear() {
    // 启动定时器，每秒更新一次实时时间
    this.timer = setInterval(() => this.realTime = this.fmt(), 1000)

    // 确保页面为竖屏（从PreviewPage返回时，确保屏幕是竖屏状态）
    window.getLastWindow(getContext()).then((windowClass: window.Window) => {
      // 立即设置屏幕方向
      windowClass.setPreferredOrientation(window.Orientation.PORTRAIT)
        .then(() => {
          console.log('HomePage: 屏幕已设置为竖屏');
        })
        .catch((err: Error) => {
          console.error('HomePage: 设置竖屏失败:', err);
        });

      // 短暂延迟后再次设置，确保生效
      setTimeout(() => {
        windowClass.setPreferredOrientation(window.Orientation.PORTRAIT)
          .then(() => {
            console.log('HomePage: 屏幕已设置为竖屏（确认）');
          })
          .catch((err: Error) => {
            console.error('HomePage: 确认设置竖屏失败:', err);
          });
      }, 150); // 减少延迟时间，提高响应速度
    }).catch((err: Error) => {
      console.error('HomePage: 获取窗口失败:', err);
    });
  }

  aboutToDisappear() {
    clearInterval(this.timer)
  }

  private fmt(): string {
    const d = new Date()
    return `${d.getHours().toString().padStart(2, '0')}:${d.getMinutes().toString().padStart(2, '0')}`
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Scroll() {
        Column({ space: 12 }) {
          Row() {
            Row() {
              Text('丰年知物').fontSize(24).fontColor($r('app.color.huawei_green_light')).fontWeight(FontWeight.Bold)
              Text('- 星露谷').fontSize(18).fontColor('#ff0090ff').fontWeight(FontWeight.Normal)
                .margin({ left: 8 })
            }
            .alignItems(VerticalAlign.Bottom)
            .layoutWeight(1)

            Blank()
            Image($r('app.media.bell_icon')).width(30).height(30)
              .clickEffect({ level: ClickEffectLevel.HEAVY })
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/WarnPage',
                  params: {}
                }).catch((err: Error) => {
                  console.error('跳转到预警页面失败:', err);
                });
              })
          }.width('90%').height(56)

          Images()
          // 天气卡片（使用系统实时时间）
          WeatherCard((weather: string) => {
            // 将天气数据传递给TotalPage
            console.log('天气更新:', weather);
            try {
              // 存储天气数据供后续使用
              console.log('准备更新降雨预测，天气：', weather);
            } catch (error) {
              console.log('天气数据传递失败:', error);
            }
          })
          FarmOverview()
          RealTimeMonitor()
        }
        .width('100%').padding({ top: 12, bottom: 24 }) // 改回原来的底部留白宽度
      }
      .backgroundColor($r('app.color.page_background')).scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .width('100%')
      .height('100%')

      // AI助理悬浮球
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.AI_fill'))
          .width(36)
          .height(36)
          .objectFit(ImageFit.Contain)
      }
      .width(56)
      .height(56)
      .backgroundColor($r('app.color.card_background_light'))
      .shadow({ radius: 6, color: '#33000000', offsetX: 0, offsetY: 3 })
      .margin({ right: 24, bottom: 24 })
      // 设置悬浮球的拖拽交互支持
      .translate({ x: this.offsetX + this.positionX, y: this.offsetY + this.positionY })
      .gesture(
        PanGesture()
          .onActionUpdate((event: GestureEvent) => {
            let tempX = event.offsetX;
            let tempY = event.offsetY;

            // 根据屏幕宽高限制悬浮球不出界 (悬浮球宽56，初始margin 24，内缩余量 16)
            let maxX = 24 - 16; 
            let minX = this.screenW > 0 ? -(this.screenW - 56 - 24) + 16 : -2000;
            let maxY = 24 - 16;
            let minY = this.screenH > 0 ? -(this.screenH - 56 - 24) + 16 : -2000;

            if (this.positionX + tempX > maxX) {
              tempX = maxX - this.positionX;
            } else if (this.positionX + tempX < minX) {
              tempX = minX - this.positionX;
            }

            if (this.positionY + tempY > maxY) {
              tempY = maxY - this.positionY;
            } else if (this.positionY + tempY < minY) {
              tempY = minY - this.positionY;
            }

            this.offsetX = tempX;
            this.offsetY = tempY;
          })
          .onActionEnd(() => {
            this.positionX += this.offsetX;
            this.positionY += this.offsetY;
            this.offsetX = 0;
            this.offsetY = 0;
          })
      )
      .onClick(() => {
        router.pushUrl({
          url: 'pages/AIPage'
        }).catch((err: Error) => {
          console.error('跳转到AI页面失败:', err);
        });
      })
    }
    .onAreaChange((oldValue: Area, newValue: Area) => {
      this.screenW = newValue.width as number;
      this.screenH = newValue.height as number;
    })
    .width('100%')
    .height('100%')
  }
}
