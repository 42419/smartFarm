import router from '@ohos.router';
import { crop } from '../model/crop';

interface GrowthPeriod {
  current: number;
  total: number;
}

interface GrowthStatus {
  height: string;
  leafCount: string;
  health: string;
  yield: string;
}

interface EnvironmentAnalysis {
  labels: string[];
  values: number[];
}

interface Task {
  type: string;
  timeTag: string;
  desc: string;
  recommendation: string;
}

interface CropDetail {
  img: string;
  name: string;
  plantDate: string;
  harvestDate: string;
  area: number;
  growthPeriod: GrowthPeriod;
  growthStatus: GrowthStatus;
  environmentAnalysis: EnvironmentAnalysis;
  tasks: Task[];
}

// 定义与 crop 类属性匹配的接口
interface SerializedCrop {
  cropName: string;
  plantDate: string;
  harvestDate: string;
  area: number;
  current: number;
  total: number;
  height: string;
  leafCount: string;
  health: string;
  yield: string;
  environmentAnalysis1: number;
  environmentAnalysis2: number;
  environmentAnalysis3: number;
  environmentAnalysis4: number;
  environmentAnalysis5: number;
  desc1: string;
  recommendation1: string;
  desc2: string;
  recommendation2: string;
  cropImg: string;
  taskTime1: string;
  taskTime2: string;
}

@Entry
@Component
export struct ProfilePage {
  @State cropName: string = "黄瓜";
  @State cropHealth: string = "良好";
  @State isLoading: boolean = false;
  @State cropData: CropDetail = {
    img: 'app.media.p_wheat',
    name: this.cropName,
    plantDate: "2025-03-15",
    harvestDate: "2025-07-10",
    area: 4.32,
    growthPeriod: { current: 78, total: 120 },
    growthStatus: {
      height: "65cm",
      leafCount: "16μmol·m⁻²·s⁻¹",
      health: this.cropHealth,
      yield: "6.2吨/公顷"
    },
    environmentAnalysis: {
      labels: ["抗病性", "温度适应性", "湿度适应性", "光照适应性", "土壤适应性"],
      values: [85, 90, 95, 72, 85]
    },
    tasks: [
      {
        type: "施肥提醒",
        timeTag: "今日",
        desc: "根据土壤监测数据，当前氮含量偏低，建议追施钾肥。",
        recommendation: "推荐使用硫酸钾，每亩用量 10 - 15kg，可结合浇水施用，利于根系吸收。"
      },
      {
        type: "病虫害防治",
        timeTag: "3天后",
        desc: "当前监测到黄瓜霜霉病风险指数上升，建议进行预防性喷药。",
        recommendation: "推荐使用 72% 霜脲・锰锌可湿性粉剂，兑水喷雾，每亩用量 80 - 100g。"
      }
    ]
  };

  // 将数据库数据转换为界面数据
  private convertCropData(cropData: crop): CropDetail {
    const growthPeriod: GrowthPeriod = {
      current: cropData.getCurrent(),
      total: cropData.getTotal()
    };

    const growthStatus: GrowthStatus = {
      height: cropData.getHeight(),
      leafCount: cropData.getLeafCount(),
      health: cropData.getHealth(),
      yield: cropData.getYield()
    };

    const environmentAnalysis: EnvironmentAnalysis = {
      labels: ["抗病性", "温度适应性", "湿度适应性", "光照适应性", "土壤适应性"],
      values: [
        cropData.getEnvironmentAnalysis1(),
        cropData.getEnvironmentAnalysis2(),
        cropData.getEnvironmentAnalysis3(),
        cropData.getEnvironmentAnalysis4(),
        cropData.getEnvironmentAnalysis5()
      ]
    };

    const task1: Task = {
      type: "施肥提醒",
      timeTag: cropData.getTaskTime1() || "今日",
      desc: cropData.getDesc1() || "根据土壤监测数据，当前氮含量偏低，建议追施钾肥。",
      recommendation: cropData.getRecommendation1() || "推荐使用硫酸钾，每亩用量 10 - 15kg，可结合浇水施用，利于根系吸收。"
    };

    const task2: Task = {
      type: "病虫害防治",
      timeTag: cropData.getTaskTime2() || "3天后",
      desc: cropData.getDesc2() || "当前监测到黄瓜霜霉病风险指数上升，建议进行预防性喷药。",
      recommendation: cropData.getRecommendation2() || "推荐使用 72% 霜脲・锰锌可湿性粉剂，兑水喷雾，每亩用量 80 - 100g。"
    };

    const cropDetail: CropDetail = {
      img: cropData.getCropImg(),
      name: cropData.getCropName(),
      plantDate: cropData.getPlantDate(),
      harvestDate: cropData.getHarvestDate(),
      area: cropData.getArea(),
      growthPeriod: growthPeriod,
      growthStatus: growthStatus,
      environmentAnalysis: environmentAnalysis,
      tasks: [task1, task2]
    };

    return cropDetail;
  }

  private canvasRef = new CanvasRenderingContext2D();

  async aboutToAppear(): Promise<void> {
    console.log('ProfilePage 页面加载，准备接收路由参数');
  }

  private async loadCropData(): Promise<void> {
    try {
      this.isLoading = true;
      const params = router.getParams() as Record<string, string>;
      console.log('ProfilePage 接收的路由参数:', JSON.stringify(params));

      if (params && params.cropData && params.cropData.trim() !== 'undefined') {
        // 严格类型转换
        const serializedCrop = JSON.parse(params.cropData) as SerializedCrop;
        const originalCrop = new crop();

        // 逐个属性赋值（确保与 crop 类的 set 方法完全匹配）
        originalCrop.setCropName(serializedCrop.cropName);
        originalCrop.setPlantDate(serializedCrop.plantDate);
        originalCrop.setHarvestDate(serializedCrop.harvestDate);
        originalCrop.setArea(serializedCrop.area);
        originalCrop.setCurrent(serializedCrop.current);
        originalCrop.setTotal(serializedCrop.total);
        originalCrop.setHeight(serializedCrop.height);
        originalCrop.setLeafCount(serializedCrop.leafCount);
        originalCrop.setHealth(serializedCrop.health);
        originalCrop.setYield(serializedCrop.yield);
        originalCrop.setEnvironmentAnalysis1(serializedCrop.environmentAnalysis1);
        originalCrop.setEnvironmentAnalysis2(serializedCrop.environmentAnalysis2);
        originalCrop.setEnvironmentAnalysis3(serializedCrop.environmentAnalysis3);
        originalCrop.setEnvironmentAnalysis4(serializedCrop.environmentAnalysis4);
        originalCrop.setEnvironmentAnalysis5(serializedCrop.environmentAnalysis5);
        originalCrop.setDesc1(serializedCrop.desc1);
        originalCrop.setRecommendation1(serializedCrop.recommendation1);
        originalCrop.setDesc2(serializedCrop.desc2);
        originalCrop.setRecommendation2(serializedCrop.recommendation2);
        originalCrop.setCropImg(serializedCrop.cropImg);
        originalCrop.setTaskTime1(serializedCrop.taskTime1);
        originalCrop.setTaskTime2(serializedCrop.taskTime2);

        // 转换为界面数据并赋值
        this.cropData = this.convertCropData(originalCrop);
        this.cropName = originalCrop.getCropName();
        this.cropHealth = originalCrop.getHealth();
        console.log('ProfilePage 数据解析成功:', this.cropData.name);
      } else {
        console.error('未接收到有效 cropData，使用默认值');
        this.cropName = "黄瓜";
        this.cropHealth = "良好";
      }
    } catch (error) {
      console.error('解析路由参数失败:', error);
      this.cropName = "黄瓜";
      this.cropHealth = "良好";
    } finally {
      this.isLoading = false;
    }
  }

  // 页面显示时加载数据
  onPageShow(): void {
    console.log('ProfilePage onPageShow 被调用');
    this.isLoading = true;
    this.loadCropData();
  }

  // 简化页面离开逻辑：不关闭数据库
  async aboutToDisappear(): Promise<void> {
    console.log('ProfilePage 页面离开');
  }

  build() {
    Stack() {
      Column() {
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFFFFF')

      // 可滚动内容
      Scroll() {
        if (this.isLoading) {
          Column() {
            LoadingProgress()
              .width(60)
              .height(60)
              .color('#4CAF50')
              .margin({ top: 100 })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
        } else {
          Column({ space: 16 }) {
            Row() {
              Row() {
                Image($r('app.media.ic_back1'))
                  .width(28).height(20)
                  .onClick(() => router.back());
                Text('作物详情').fontSize(24).fontColor('#2E7D32').fontWeight(FontWeight.Bold).padding({ left: 12 })
              }

              Blank()
              Image($r('app.media.ic_share2')).width(23).height(23)
            }.width('90%').height(56)

            // 基本信息卡片
            Column({ space: 12 }) {
              Row({ space: 12 }) {
                Image(this.cropData.img)
                  .width(100)
                  .height(100)
                  .margin({ right: 8 });
                Column({ space: 8 }) {
                  // 1. 品种名
                  Text(this.cropData.name)
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .width('100%')
                  // 种植日期
                  Row({ space: 6 }) {
                    Image($r('app.media.p_calendar'))
                      .width(12)
                      .height(12)
                    Text("种植日期").fontSize(12).fontColor('#333333');
                    Text(this.cropData.plantDate).fontSize(12).fontColor('#333333');
                  }
                  .width('100%');

                  // 预计收获
                  Row({ space: 6 }) {
                    Image($r('app.media.p_calendar'))
                      .width(12)
                      .height(12)
                    Text("预计收获").fontSize(12).fontColor('#333333');
                    Text(this.cropData.harvestDate).fontSize(12).fontColor('#333333');
                  }
                  .width('100%');

                  // 种植面积
                  Row({ space: 6 }) {
                    Image($r('app.media.p_arrow'))
                      .width(12)
                      .height(12)
                    Text("种植面积").fontSize(12).fontColor('#333333');
                    Text(`${this.cropData.area}公顷`).fontSize(12).fontColor('#333333');
                  }
                  .width('100%');
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start);
              }
              .width('100%')
              .padding({ left: 16, right: 16 });

              // 生长期 + 进度
              Row() {
                Text(`生长期: 第${this.cropData.growthPeriod.current}天/${this.cropData.growthPeriod.total}天`)
                  .fontSize(14)
                  .fontColor('#333333');
                Blank();
                Text(`${Math.round((this.cropData.growthPeriod.current / this.cropData.growthPeriod.total) * 100)}%`)
                  .fontSize(14)
                  .fontColor('#333333')
                  .fontWeight(FontWeight.Medium);
              }
              .width('90%');

              // 3. 进度条
              Progress({
                value: this.cropData.growthPeriod.current,
                total: this.cropData.growthPeriod.total,
                type: ProgressType.Linear
              })
                .width('90%')
                .height(10)
                .color('#4CAF50')
                .backgroundColor('#E0E0E0')
                .borderRadius(5)
                .margin({ top: -10 })
                .alignSelf(ItemAlign.Center);
            }
            .width('90%')
            .backgroundColor('#E8F5E9')
            .borderRadius(12)
            .shadow({
              radius: 4,
              color: 0x1F000000,
              offsetX: 0,
              offsetY: 2
            })
            .padding({
              top: 16,
              bottom: 12,
              left: 8,
              right: 8
            });

            // 生长状态监测
            Column({ space: 12 }) {
              Text("生长状态监测")
                .fontSize(16)
                .fontColor("#4CAF50")
                .fontWeight(FontWeight.Bold)
                .width('100%')
                .padding({ left: 20, top: 10 });
              Row({ space: 60 }) {
                Column({ space: 20 }) {
                  Row({ space: 10 }) {
                    Image($r('app.media.p_ruler'))
                      .width(28)
                      .height(28)
                    Column({ space: 6 }) {
                      Text("生长高度")
                        .fontSize(12)
                        .fontColor('#666666');
                      Text(this.cropData.growthStatus.height)
                        .fontSize(16)
                        .fontColor('#333333')
                        .fontWeight(FontWeight.Medium);
                    }
                    .alignItems(HorizontalAlign.Start)
                  }

                  Row({ space: 10 }) {
                    Image($r('app.media.p_ok'))
                      .width(28)
                      .height(28)
                    Column({ space: 6 }) {
                      Text("健康状况")
                        .fontSize(12)
                        .fontColor('#666666');
                      Text(this.cropData.growthStatus.health)
                        .fontSize(16)
                        .fontColor('#333333')
                        .fontWeight(FontWeight.Medium);
                    }
                    .alignItems(HorizontalAlign.Start)
                  }
                }

                Column({ space: 20 }) {
                  Row({ space: 10 }) {
                    Image($r('app.media.p_leafs'))
                      .width(28)
                      .height(28)
                    Column({ space: 6 }) {
                      Text("光合速率(约)")
                        .fontSize(12)
                        .fontColor('#666666');
                      Text(this.cropData.growthStatus.leafCount)
                        .fontSize(16)
                        .fontColor('#333333')
                        .fontWeight(FontWeight.Medium);
                    }
                    .alignItems(HorizontalAlign.Start)
                  }
                  .margin({ left: 15 })

                  Row({ space: 10 }) {
                    Image($r('app.media.p_pr'))
                      .width(28)
                      .height(28)
                    Column({ space: 6 }) {
                      Text("预计产量")
                        .fontSize(12)
                        .fontColor('#666666');
                      Text(this.cropData.growthStatus.yield)
                        .fontSize(16)
                        .fontColor('#333333')
                        .fontWeight(FontWeight.Medium);
                    }
                    .alignItems(HorizontalAlign.Start)
                  }
                  .margin({ left: -20 })
                }
              }
              .justifyContent(FlexAlign.Center)
            }
            .width('90%')
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .border({ width: 1, color: '#EEEEEE' })
            .shadow({
              radius: 4,
              color: 0x1F000000,
              offsetX: 0,
              offsetY: 2
            })
            .padding({ bottom: 12, top: 8 });

            // 环境适应性分析
            Column({ space: 8 }) {
              Text("环境适应性分析")
                .fontSize(16)
                .fontColor("#4CAF50")
                .fontWeight(FontWeight.Bold)
                .width('90%')
                .padding({ top: 10 });
              Stack({ alignContent: Alignment.Center }) {
                Canvas(this.canvasRef)
                  .width('100%').height(250).backgroundColor('#FFFFFF')
                  .onReady(() => this.drawRadarChart());
                Text("该品种适应性良好，在当前环境下生长状况优异")
                  .fontSize(14).width('100%').textAlign(TextAlign.Center).margin({ top: 220 });
              }.width('100%').padding({ left: 16, right: 16, bottom: 12 });
            }
            .width('90%').backgroundColor('#FFFFFF').borderRadius(12).shadow({
              radius: 4,
              color: 0x1F000000,
              offsetX: 0,
              offsetY: 2
            });

            // 近期管理任务
            Column({ space: 12 }) {
              Text("近期管理任务").fontSize(16).fontWeight(FontWeight.Bold).fontColor("#4CAF50").width('90%');
              Column({ space: 8 }) {
                ForEach(this.cropData.tasks, (task: Task) => {
                  Column({ space: 12 }) {
                    Row({ space: 8 }) {
                      Text(task.type).fontSize(14).fontWeight(FontWeight.Medium).flexGrow(1);
                      Text(task.timeTag)
                        .fontSize(14)
                        .fontColor('#FFFFFF')
                        .backgroundColor(task.timeTag === "今日" ? "#FF9800" : "#4CAF50")
                        .padding({
                          left: 8,
                          right: 8,
                          top: 2,
                          bottom: 2
                        })
                        .borderRadius(8);
                    }.width('100%');

                    Text(task.desc).fontSize(13).width('100%');
                    Text(task.recommendation)
                      .fontSize(14)
                      .width('100%')
                      .backgroundColor('#F1F8E9')
                      .padding({
                        left: 8,
                        right: 8,
                        top: 4,
                        bottom: 4
                      })
                      .borderRadius(4);
                  }
                  .width('100%')
                  .padding({
                    top: 10,
                    left: 16,
                    right: 16,
                    bottom: 10
                  })
                  .borderRadius(12)
                  .border({ width: 1, color: '#EEEEEE' })
                  .shadow({
                    radius: 4,
                    color: 0x1F000000,
                    offsetX: 0,
                    offsetY: 2
                  })
                });
              }
              .width('90%').backgroundColor('#FFFFFF').borderRadius(12).shadow({
                radius: 4,
                color: 0x1F000000,
                offsetX: 0,
                offsetY: 2
              });
            }
          }
          .width('100%').backgroundColor(Color.Transparent).padding({ bottom: 16 });
        }
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  renderInfoItem(label: string, value: string) {
    Row({ space: 4 }) {
      Image($r('app.media.sun'))
        .width(16).height(16)
        .visibility(label.includes("日期") || label.includes("面积") ? Visibility.Visible : Visibility.Hidden);
      Text(label).fontSize(12).fontColor('#666666');
      Text(value).fontSize(12).fontColor('#333333');
    }
  }

  @Builder
  renderStatusItem(label: string, value: string) {
    Column({ space: 4 }) {
      Text(label)
        .fontSize(12)
        .fontColor('#666666')
        .textAlign(TextAlign.Center);
      Text(value)
        .fontSize(16)
        .fontColor('#333333')
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center);
    }
    .width('100%');
  }

  drawRadarChart() {
    const ctx = this.canvasRef;
    const centerX = 150;
    const centerY = 100;
    const maxRadius = 80;
    const labels = this.cropData.environmentAnalysis.labels;
    const values = this.cropData.environmentAnalysis.values;

    const rotationOffset = -163 * Math.PI / 180;

    ctx.strokeStyle = '#E0E0E0';
    ctx.lineWidth = 1;
    for (let i = 1; i <= 3; i++) {
      const radius = maxRadius * (i / 3);
      ctx.beginPath();
      ctx.arc(centerX, centerY, radius, 0, Math.PI * 2);
      ctx.stroke();
    }

    for (let i = 0; i < labels.length; i++) {
      const angle = (Math.PI * 2 / labels.length) * i + rotationOffset;
      const x = centerX + Math.cos(angle) * maxRadius;
      const y = centerY + Math.sin(angle) * maxRadius;
      ctx.beginPath();
      ctx.moveTo(centerX, centerY);
      ctx.lineTo(x, y);
      ctx.stroke();
      ctx.font = '35px HarmonyOS Sans';
      if (i == 0) {
        ctx.fillText(labels[i], x + Math.cos(angle) * 45, y + Math.sin(angle) * 10);
      } else if (i == 1) {
        ctx.fillText(labels[i], x + Math.cos(angle) * 10, y + Math.sin(angle) * 12);
      } else if (i == 2) {
        ctx.fillText(labels[i], x + Math.cos(angle) * 15, y + Math.sin(angle) * 1);
      } else if (i == 3) {
        ctx.fillText(labels[i], x + Math.cos(angle) * 18, y + Math.sin(angle) * 20);
      } else if (i == 4) {
        ctx.fillText(labels[i], x + Math.cos(angle) * 100, y + Math.sin(angle) * 20);
      }
    }
    ctx.fillStyle = 'rgba(76, 175, 80, 0.2)';
    ctx.beginPath();
    for (let i = 0; i < values.length; i++) {
      const angle = (Math.PI * 2 / labels.length) * i + rotationOffset;
      const radius = maxRadius * (values[i] / 100);
      const x = centerX + Math.cos(angle) * radius;
      const y = centerY + Math.sin(angle) * radius;
      if (i === 0) {
        ctx.moveTo(x, y);
      } else {
        ctx.lineTo(x, y);
      }
    }
    ctx.closePath();
    ctx.fill();
    ctx.strokeStyle = '#4CAF50';
    ctx.lineWidth = 2;
    ctx.stroke();
  }
}