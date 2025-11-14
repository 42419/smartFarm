import router from '@ohos.router';
import http from '@ohos.net.http';
import { CommonConstants } from '../common/CommonConstants';

// 预警类型图标
const WarningIconWind = $r('app.media.ic_flag');
const WarningIconDefault = $r('app.media.ic_flag');

// 预警建议图标
const SuggestionIconDoor = $r('app.media.ic_duration');
const SuggestionIconMask = $r('app.media.ic_times');
const SuggestionIconDrive = $r('app.media.ic_org');
const SuggestionIconFalling = $r('app.media.ic_time');

// 预警建议项接口
interface WarningSuggestion {
  iconType: string;
  text: string;
}

interface WeatherWarning {
  type: string; // 预警类型（如"大风蓝色预警"）
  updateTime: string; // 更新时间（如"1天前更新"）
  content: string; // 预警详情
  suggestions: WarningSuggestion[]; // 预警建议列表
}

// 心知天气 alarms 响应结构
interface SeniverseAlarm {
  title?: string;
  type?: string;
  level?: string;
  status?: string;
  description?: string;
  pub_date?: string;
  pub_time?: string;
}

interface SeniverseLocation {
  id?: string;
  name?: string;
  country?: string;
  path?: string;
  timezone?: string;
  timezone_offset?: string;
}

interface SeniverseResultItem {
  location?: SeniverseLocation;
  alarms?: SeniverseAlarm[];
}

interface SeniverseAlarmsResponse {
  results?: SeniverseResultItem[];
}

@Entry
@Component
struct WeatherAlertDetailPage {
  @State warnings: WeatherWarning[] = [];
  @State loading: boolean = true;
  @State loadError: string = '';

  private getWarningIcon(warningType: string): Resource {
    switch (warningType) {
      case "大风":
        return WarningIconWind;
      default:
        return WarningIconDefault;
    }
  }

  private getSuggestionIcon(iconType: string): Resource {
    switch (iconType) {
      case "门窗":
        return SuggestionIconDoor;
      case "口罩":
        return SuggestionIconMask;
      case "驾驶":
        return SuggestionIconDrive;
      case "坠物":
        return SuggestionIconFalling;
      default:
        return SuggestionIconDoor;
    }
  }

  // 获取预警类型对应的颜色
  private getWarningColor(warningType: string): string {
    if (warningType.includes("红色")) {
      return "#FF3B30";
    }
    if (warningType.includes("橙色")) {
      return "#FF9500";
    }
    if (warningType.includes("黄色")) {
      return "#FFCC00";
    }
    if (warningType.includes("蓝色")) {
      return "#007AFF";
    }
    return "#34C759"; // 默认绿色
  }

  // 生成建议（数据源不含建议，这里基于类型映射）
  private generateSuggestions(type: string): WarningSuggestion[] {
    if (type.includes('暴雨')) {
      return [
        { iconType: '门窗', text: '疏通沟渠，确保农田排水系统畅通' },
        { iconType: '口罩', text: '加固高秆作物支架防倒伏' },
        { iconType: '驾驶', text: '提前抢收成熟或易受灾作物' },
        { iconType: '坠物', text: '雨后及时巡查病害并防治' }
      ];
    }
    if (type.includes('干旱')) {
      return [
        { iconType: '门窗', text: '采用滴灌/喷灌等节水灌溉方式' },
        { iconType: '口罩', text: '覆盖保墒降低土壤水分蒸发' },
        { iconType: '驾驶', text: '评估并调整种植结构' },
        { iconType: '坠物', text: '监测墒情并及时补水' }
      ];
    }
    if (type.includes('大风') || type.includes('雷雨大风')) {
      return [
        { iconType: '门窗', text: '加固棚架与临时设施' },
        { iconType: '口罩', text: '远离老化树木、广告牌' },
        { iconType: '驾驶', text: '暂停高空及露天机械作业' },
        { iconType: '坠物', text: '收拾易被吹走工具物资' }
      ];
    }
    return [
      { iconType: '门窗', text: '关注官方气象更新' },
      { iconType: '口罩', text: '检查农具与防护物资' },
      { iconType: '驾驶', text: '优化作业排程降低风险' },
      { iconType: '坠物', text: '整理现场防止次生隐患' }
    ];
  }

  // 拉取心知天气预警
  private fetchWarnings() {
    if (!CommonConstants.SENIVERSE_API_KEY) {
      this.loading = false;
      this.loadError = '未配置心知天气 API Key';
      return;
    }
    const url = `${CommonConstants.SENIVERSE_WARNING_ENDPOINT}?key=${CommonConstants.SENIVERSE_API_KEY}&location=${CommonConstants.SENIVERSE_LOCATION}`;
    const httpRequest = http.createHttp();
    httpRequest.request(url, { method: http.RequestMethod.GET, connectTimeout: 5000, readTimeout: 5000, expectDataType: http.HttpDataType.STRING }, (err: Error | undefined, data: http.HttpResponse) => {
      this.loading = false;
      if (err) {
        this.loadError = '请求失败:' + JSON.stringify(err);
        return;
      }
      try {
        const jsonText: string = (data.result as string) ?? '';
        const result = JSON.parse(jsonText) as SeniverseAlarmsResponse;
        const flattened: WeatherWarning[] = [];
        const now = Date.now();
        const windowDays = 7;
        const maxItems = 5;
        if (Array.isArray(result.results)) {
          result.results.forEach((city: SeniverseResultItem) => {
            const alarms: SeniverseAlarm[] = city.alarms ?? [];
            alarms.forEach((raw: SeniverseAlarm) => {
              const type: string = raw.type ?? '';
              const level: string = raw.level ?? '';
              const title: string = raw.title ?? '';
              const display = level ? `${type}${level}预警` : (title || `${type}预警`);
              const pubDateRaw: string = raw.pub_date ?? raw.pub_time ?? '';
              const iso = this.extractIsoTime(pubDateRaw);
              const relText = iso ? this.formatRelativeTime(iso) : '';
              const pubMs = iso ? Date.parse(iso) : NaN;
              const withinWindow = !isNaN(pubMs) ? (now - pubMs) <= windowDays * 24 * 3600 * 1000 : true;
              if (withinWindow) {
                flattened.push({
                  type: display,
                  updateTime: relText,
                  content: raw.description ?? '',
                  suggestions: this.generateSuggestions(display)
                });
              }
            });
          });
        }
        this.warnings = flattened.slice(0, maxItems);
        if (this.warnings.length === 0) this.loadError = '接口无预警数据';
      } catch (e) {
        this.loadError = '解析失败:' + (e as Error).message;
      } finally {
        httpRequest.destroy();
      }
    });
  }

  private formatRelativeTime(iso: string): string {
    const time = Date.parse(iso);
    if (isNaN(time)) return '刚刚更新';
    const diffMs = Date.now() - time;
    const diffHours = Math.floor(diffMs / 3600000);
    if (diffHours < 1) return '刚刚更新';
    if (diffHours < 24) return `${diffHours}小时前更新`;
    const diffDays = Math.floor(diffHours / 24);
    if (diffDays < 30) return `${diffDays}天前更新`;
    const diffMonths = Math.floor(diffDays / 30);
    return `${diffMonths}个月前更新`;
  }

  private extractIsoTime(input: string): string {
    if (!input) return '';
    const pure = input.split('（')[0].trim();
    const match = pure.match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:[+-]\d{2}:\d{2}|Z)/);
    return match ? match[0] : pure;
  }

  aboutToAppear() {
    this.fetchWarnings();
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Stack({ alignContent: Alignment.Center }) {
          Column()
            .width(40)
            .height(40)
            .backgroundColor(Color.White)
            .borderRadius(20)
            .shadow({
              radius: 6,
              color: '#1A000000',
              offsetX: 0,
              offsetY: 2
            })
            .onClick(() => router.back());
          Image($r('app.media.ic_back'))
            .width(24)
            .height(24)
            .objectFit(ImageFit.Contain)
            .onClick(() => router.back());

        }

        Text("预警详情")
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .flexGrow(1)
          .textAlign(TextAlign.Center);

        Stack({ alignContent: Alignment.Center }) {
          Column()
            .width(40)
            .height(40)
            .backgroundColor(Color.White)
            .borderRadius(20)
            .shadow({
              radius: 6,
              color: '#1A000000',
              offsetX: 0,
              offsetY: 2
            })
            .onClick(() => {
              // 分享功能
            });
          Image($r('app.media.ic_share'))
            .width(24)
            .height(24)
            .objectFit(ImageFit.Contain)
            .fillColor('#666666');
        }
      }
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 12,
        bottom: 12
      })
      .backgroundColor('#F5F5F5');

      Scroll() {
        Column({ space: 16 }) {
          // 动态预警卡片列表（保持原样式）
          if (this.loading) {
            Text('加载中...')
              .fontSize(16)
              .fontColor('#666666')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 40, bottom: 40 });
          } else if (this.loadError) {
            Text(this.loadError)
              .fontSize(15)
              .fontColor('#FF3B30')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 40, bottom: 40 });
          } else {
            ForEach(this.warnings, (item: WeatherWarning, warnIndex?: number) => {
              Column({ space: 0 }) {
                // 预警类型行
                Row({ space: 12 }) {
                  Stack() {
                    Column()
                      .width(48)
                      .height(48)
                      .backgroundColor(this.getWarningColor(item.type))
                      .borderRadius(12)
                      .shadow({ radius: 8, color: '#1A' + this.getWarningColor(item.type).slice(1), offsetX: 0, offsetY: 2 });

                    Image(this.getWarningIcon(item.type))
                      .width(28)
                      .height(28)
                      .objectFit(ImageFit.Contain)
                      .fillColor(Color.White);
                  }

                  Column({ space: 4 }) {
                    Text(item.type)
                      .fontSize(18)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(this.getWarningColor(item.type));

                    Text(item.updateTime)
                      .fontSize(12)
                      .fontColor('#999999');
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1);
                }
                .padding({ left: 20, right: 20, top: 20, bottom: 10 });

                // 预警内容
                Text(item.content)
                  .fontSize(15)
                  .lineHeight(24)
                  .fontColor('#333333')
                  .padding({ left: 20, right: 20, bottom: 10 });

                // 分割线
                Divider()
                  .height(1)
                  .color('#F0F0F0')
                  .margin({ left: 20, right: 20 });

                // 建议列表
                Column({ space: 0 }) {
                  ForEach(item.suggestions, (sugg: WarningSuggestion, index?: number) => {
                    Row({ space: 12 }) {
                      Stack() {
                        Column()
                          .width(36)
                          .height(36)
                          .backgroundColor('#F0F0F0')
                          .borderRadius(10);

                        Image(this.getSuggestionIcon(sugg.iconType))
                          .width(20)
                          .height(20)
                          .objectFit(ImageFit.Contain);
                      }

                      Text(sugg.text)
                        .fontSize(15)
                        .lineHeight(22)
                        .fontColor('#555555')
                        .layoutWeight(1);
                    }
                    .padding({ left: 20, right: 20, top: 8, bottom: 8 })
                    .width('100%');

                    if ((index ?? 0) !== item.suggestions.length - 1) {
                      Divider()
                        .height(1)
                        .color('#F5F5F5')
                        .margin({ left: 68, right: 20 });
                    }
                  });
                }
                .padding({ bottom: 20 });
              }
              .width('100%')
              .backgroundColor(Color.White)
              .borderRadius(16)
              .shadow({ radius: 10, color: '#0A000000', offsetX: 0, offsetY: 4 })
              .margin({ bottom: 16 });
            });
          }
          Column({ space: 0 }) {
            // 预警类型行
            Row({ space: 12 }) {
              Stack() {
                Column()
                  .width(48)
                  .height(48)
                  .backgroundColor(this.getWarningColor("暴雨红色预警"))
                  .borderRadius(12)
                  .shadow({
                    radius: 8,
                    color: '#1AFF3B30',
                    offsetX: 0,
                    offsetY: 2
                  });

                Image(this.getWarningIcon("暴雨"))
                  .width(28)
                  .height(28)
                  .objectFit(ImageFit.Contain)
                  .fillColor(Color.White);
              }

              Column({ space: 4 }) {
                Text("暴雨红色预警")
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.getWarningColor("暴雨红色预警"));

                Text("2个月前更新")
                  .fontSize(12)
                  .fontColor('#999999');
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1);
            }
            .padding({
              left: 20,
              right: 20,
              top: 20,
              bottom: 10
            });

            // 预警内容
            Text("河南气象台分发布农业暴雨洪涝橙色预警信号：预计未来 12 小时开封市农业产区将出现大到暴雨，累计降雨量 50～80 毫米，易引发农田积水、作物倒伏，请农户注意防范")
              .fontSize(15)
              .lineHeight(24)
              .fontColor('#333333')
              .padding({ left: 20, right: 20, bottom: 10 });

            // 分割线
            Divider()
              .height(1)
              .color('#F0F0F0')
              .margin({ left: 20, right: 20 });

            // 建议列表
            Column({ space: 0 }) {
              ForEach([
                { iconType: "门窗", text: "疏通沟渠，确保农田排水系统畅通" },
                { iconType: "口罩", text: "加固作物，对高秆作物进行支架固定" },
                { iconType: "驾驶", text: "抢收作物，提前收获成熟或易受灾作物" },
                { iconType: "坠物", text: "防范病害，雨后及时排查作物病害并做好防治" }
              ], (item: WarningSuggestion, index?: number) => {
                Row({ space: 12 }) {
                  Stack() {
                    Column()
                      .width(36)
                      .height(36)
                      .backgroundColor('#F0F0F0')
                      .borderRadius(10);

                    Image(this.getSuggestionIcon(item.iconType))
                      .width(20)
                      .height(20)
                      .objectFit(ImageFit.Contain);
                  }

                  Text(item.text)
                    .fontSize(15)
                    .lineHeight(22)
                    .fontColor('#555555')
                    .layoutWeight(1);
                }
                .padding({
                  left: 20,
                  right: 20,
                  top: 8,
                  bottom: 8
                })
                .width('100%')

                if ((index ?? 0) !== 3) {
                  Divider()
                    .height(1)
                    .color('#F5F5F5')
                    .margin({ left: 68, right: 20 });
                }
              });
            }
            .padding({ bottom: 20 });
          }
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius(16)
          .shadow({
            radius: 10,
            color: '#0A000000',
            offsetX: 0,
            offsetY: 4
          });

          // 第二个预警详情卡片
          Column({ space: 0 }) {
            // 预警类型行
            Row({ space: 12 }) {
              Stack() {
                Column()
                  .width(48)
                  .height(48)
                  .backgroundColor(this.getWarningColor("干旱黄色预警"))
                  .borderRadius(12)
                  .shadow({
                    radius: 8,
                    color: '#1AFFCC00',
                    offsetX: 0,
                    offsetY: 2
                  });

                Image(this.getWarningIcon("干旱"))
                  .width(28)
                  .height(28)
                  .objectFit(ImageFit.Contain)
                  .fillColor(Color.White);
              }

              Column({ space: 4 }) {
                Text("干旱黄色预警")
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.getWarningColor("干旱黄色预警"));

                Text("3个月前更新")
                  .fontSize(12)
                  .fontColor('#999999');
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1);
            }
            .padding({
              left: 20,
              right: 20,
              top: 20,
              bottom: 10
            });

            // 预警内容
            Text("河南气象台发布农业干旱红色预警信号：预计未来 7 天开封市农业种植区无有效降水，土壤墒情持续下降，将出现重度干旱，严重影响农作物生长，请农户注意防范。")
              .fontSize(15)
              .lineHeight(24)
              .fontColor('#333333')
              .padding({ left: 20, right: 20, bottom: 10 });

            // 分割线
            Divider()
              .height(1)
              .color('#F0F0F0')
              .margin({ left: 20, right: 20 });

            // 建议列表
            Column({ space: 0 }) {
              ForEach([
                { iconType: "门窗", text: "节水灌溉，采用滴灌、喷灌等高效节水方式" },
                { iconType: "口罩", text: "覆盖保墒，利用秸秆、地膜覆盖减少土壤水分蒸发" },
                { iconType: "驾驶", text: "调整种植，改种耐旱作物或调整种植结构" },
                { iconType: "坠物", text: "监测墒情，密切关注土壤水分变化并及时采取措施" }
              ], (item: WarningSuggestion, index?: number) => {
                Row({ space: 12 }) {
                  Stack() {
                    Column()
                      .width(36)
                      .height(36)
                      .backgroundColor('#F0F0F0')
                      .borderRadius(10);

                    Image(this.getSuggestionIcon(item.iconType))
                      .width(20)
                      .height(20)
                      .objectFit(ImageFit.Contain);
                  }

                  Text(item.text)
                    .fontSize(15)
                    .lineHeight(22)
                    .fontColor('#555555')
                    .layoutWeight(1);
                }
                .padding({
                  left: 20,
                  right: 20,
                  top: 8,
                  bottom: 8
                })
                .width('100%')

                if ((index ?? 0) !== 3) {
                  Divider()
                    .height(1)
                    .color('#F5F5F5')
                    .margin({ left: 68, right: 20 });
                }
              });
            }
            .padding({ bottom: 20 });
          }
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius(16)
          .shadow({
            radius: 10,
            color: '#0A000000',
            offsetX: 0,
            offsetY: 4
          });

          
        }
        .padding({
          left: 16,
          right: 16,
          top: 8,
          bottom: 24
        })
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring);
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}