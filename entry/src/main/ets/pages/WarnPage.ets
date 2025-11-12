import router from '@ohos.router';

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

@Entry
@Component
struct WeatherAlertDetailPage {
  @State warningData: WeatherWarning = {
    type: "病虫害蓝色预警",
    updateTime: "1个月前更新",
    content: "河南气象台发布农业病虫害蓝色预警信号：预计未来 3 天，开封市小麦、玉米、水稻种植区将发生条锈病、蚜虫等病虫害，发生程度为轻度至中度，可能对作物生长造成一定影响，请农户注意防范",
    suggestions: [
      { iconType: "门窗", text: "加强监测，定时查看作物病虫害发生情况" },
      { iconType: "口罩", text: "物理防治，利用杀虫灯、黄板等诱杀害虫" },
      { iconType: "驾驶", text: "生物防治，释放天敌昆虫或施用生物农药" },
      { iconType: "坠物", text: "科学用药，如需化学防治，选择高效低毒农药并严格按照说明使用" }
    ]
  };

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
          // 第一个预警详情卡片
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

                Text("3天前更新")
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

          // 第三个预警详情卡片
          Column({ space: 0 }) {
            // 预警类型行
            Row({ space: 12 }) {
              Stack() {
                Column()
                  .width(48)
                  .height(48)
                  .backgroundColor(this.getWarningColor(this.warningData.type))
                  .borderRadius(12)
                  .shadow({
                    radius: 8,
                    color: '#1A' + this.getWarningColor(this.warningData.type).slice(1),
                    offsetX: 0,
                    offsetY: 2
                  });

                Image(this.getWarningIcon(this.warningData.type))
                  .width(28)
                  .height(28)
                  .objectFit(ImageFit.Contain)
                  .fillColor(Color.White);
              }

              Column({ space: 4 }) {
                Text(this.warningData.type)
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.getWarningColor(this.warningData.type));

                Text(this.warningData.updateTime)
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
            Text(this.warningData.content)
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
              ForEach(this.warningData.suggestions, (item: WarningSuggestion, index?: number) => {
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

                if ((index ?? 0) !== this.warningData.suggestions.length - 1) {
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