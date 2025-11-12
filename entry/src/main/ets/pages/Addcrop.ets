import router from '@ohos.router';
import { CloudDBService } from '../service/CloudDBService1';
import { crop } from '../model/crop';

interface SelectOption {
  label: string;
  value: string;
}

@Entry
@Component
struct AddcropPage {
  // 表单数据
  @State cropName: string = '';
  @State plantDate: string = '';
  @State harvestDate: string = '';
  @State area: number = 0;
  @State current: number = 0;
  @State total: number = 0;
  @State cropHeight: string = '';
  @State leafCount: string = '';
  @State health: string = '良好';
  @State yield: string = '';
  @State environmentAnalysis1: number = 0;
  @State environmentAnalysis2: number = 0;
  @State environmentAnalysis3: number = 0;
  @State environmentAnalysis4: number = 0;
  @State environmentAnalysis5: number = 0;
  @State desc1: string = '';
  @State recommendation1: string = '';
  @State desc2: string = '';
  @State recommendation2: string = '';
  @State cropImg: string = '';
  @State taskTime1: string = '';
  @State taskTime2: string = '';
  // 加载状态
  @State isLoading: boolean = false;
  @State showToast: boolean = false;
  @State toastMessage: string = '';

  // 页面加载时初始化数据库
  async aboutToAppear() {
    const initSuccess = await CloudDBService.init(getContext(this));
    if (!initSuccess) {
      this.showToastMessage('数据库初始化失败');
    }
  }

  // 页面消失时关闭数据库连接
  async aboutToDisappear() {
  }

  // 表单验证
  private validateForm(): boolean {
    if (!this.cropName?.trim()) {
      this.showToastMessage('作物名称不能为空');
      return false;
    }
    if (!this.plantDate) {
      this.showToastMessage('种植日期不能为空');
      return false;
    }
    if (!this.harvestDate) {
      this.showToastMessage('收获日期不能为空');
      return false;
    }
    if (this.area <= 0) {
      this.showToastMessage('种植面积必须大于0');
      return false;
    }
    if (this.current < 0 || this.total <= 0 || this.current > this.total) {
      this.showToastMessage('生长天数设置不正确');
      return false;
    }
    return true;
  }

  // 创建作物对象
  private createCropData(): crop {
    const newCrop = new crop();
    newCrop.setCropName(this.cropName);
    newCrop.setPlantDate(this.plantDate);
    newCrop.setHarvestDate(this.harvestDate);
    newCrop.setArea(this.area);
    newCrop.setCurrent(this.current);
    newCrop.setTotal(this.total);
    newCrop.setHeight(this.cropHeight);
    newCrop.setLeafCount(this.leafCount);
    newCrop.setHealth(this.health);
    newCrop.setYield(this.yield);
    newCrop.setEnvironmentAnalysis1(this.environmentAnalysis1);
    newCrop.setEnvironmentAnalysis2(this.environmentAnalysis2);
    newCrop.setEnvironmentAnalysis3(this.environmentAnalysis3);
    newCrop.setEnvironmentAnalysis4(this.environmentAnalysis4);
    newCrop.setEnvironmentAnalysis5(this.environmentAnalysis5);
    newCrop.setDesc1(this.desc1);
    newCrop.setRecommendation1(this.recommendation1);
    newCrop.setDesc2(this.desc2);
    newCrop.setRecommendation2(this.recommendation2);
    newCrop.setCropImg(this.cropImg);
    newCrop.setTaskTime1(this.taskTime1);
    newCrop.setTaskTime2(this.taskTime2);
    return newCrop;
  }

  // 提交表单
  async submitForm() {
    if (!this.validateForm()) {
      return;
    }
    const existCrops = await CloudDBService.queryCrop(this.cropName.trim());
    if (existCrops.length > 0) {
      this.showToastMessage('作物名称已存在，请修改');
      return;
    }
    try {
      const cropData = this.createCropData();
      const success = await CloudDBService.insertCrop(cropData);

      this.isLoading = false;
      if (success) {
        this.showToastMessage('添加成功');
        // 清空表单
        this.resetForm();
        // 延迟跳转回列表页
        setTimeout(() => {
          router.back();
        }, 1500);
      } else {
        this.showToastMessage('添加失败');
      }
    } catch (err) {
      this.isLoading = false;
      this.showToastMessage('添加失败：' + JSON.stringify(err));
    }
  }

  // 重置表单
  private resetForm() {
    this.cropName = '';
    this.plantDate = '';
    this.harvestDate = '';
    this.area = 0;
    this.current = 0;
    this.total = 0;
    this.cropHeight = '';
    this.leafCount = '';
    this.health = '良好';
    this.yield = '';
    this.environmentAnalysis1 = 0;
    this.environmentAnalysis2 = 0;
    this.environmentAnalysis3 = 0;
    this.environmentAnalysis4 = 0;
    this.environmentAnalysis5 = 0;
    this.desc1 = '';
    this.recommendation1 = '';
    this.desc2 = '';
    this.recommendation2 = '';
    this.cropImg = '';
    this.taskTime1 = '';
    this.taskTime2 = '';
  }

  // 显示提示信息
  private showToastMessage(message: string) {
    this.toastMessage = message;
    this.showToast = true;
    setTimeout(() => {
      this.showToast = false;
    }, 2000);
  }

  // 获取健康状态选项
  private getHealthOptions(): SelectOption[] {
    return [
      { label: '优秀', value: '优秀' },
      { label: '良好', value: '良好' },
      { label: '一般', value: '一般' },
      { label: '较差', value: '较差' }
    ];
  }

  build() {
    Stack() {
      Scroll() {
        Column() {
          // 标题栏
          Row() {
            Image($r('app.media.ic_back1'))
              .width(28)
              .height(20)
              .onClick(() => router.back());

            Text('添加作物')
              .fontSize(24)
              .fontColor('#2E7D32')
              .fontWeight(FontWeight.Bold)
              .margin({ left: 12 })

            Blank()
          }
          .width('90%')
          .height(56)
          .margin({ top: 10, bottom: 20 })

          // 表单内容
          Column({ space: 16 }) {
            // 基本信息
            Text('基本信息')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .width('100%')
              .margin({ bottom: 10 })

            // 作物名称
            this.buildFormItem('作物名称', '请输入作物名称', (value: string) => {
              this.cropName = value;
            }, this.cropName)

            // 日期和面积
            Row({ space: 12 }) {
              this.buildFormItem('种植日期', 'YYYY-MM-DD', (value: string) => {
                this.plantDate = value;
              }, this.plantDate, 48)

              this.buildFormItem('收获日期', 'YYYY-MM-DD', (value: string) => {
                this.harvestDate = value;
              }, this.harvestDate, 48)
            }
            .width('100%')

            // 生长进度
            Row({ space: 12 }) {
              this.buildFormItem('种植面积（亩）', '请输入数字', (value: string) => {
                this.area = parseFloat(value) || 0;
              }, this.area.toString(), 32)

              this.buildFormItem('生长天数', '生长进度', (value: string) => {
                this.current = parseInt(value) || 0;
              }, this.current.toString(), 32)

              this.buildFormItem('总周期', '总生长天数', (value: string) => {
                this.total = parseInt(value) || 0;
              }, this.total.toString(), 32)
            }
            .width('100%')

            // 生长指标
            Text('生长指标')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .width('100%')
              .margin({ top: 20, bottom: 10 })

            Row({ space: 12 }) {
              this.buildFormItem('株高', '例如：85cm', (value: string) => {
                this.cropHeight = value;
              }, this.cropHeight, 40)

              this.buildFormItem('光合速率', '例如：10μmol·m⁻²·s⁻¹', (value: string) => {
                this.leafCount = value;
              }, this.leafCount, 56)
            }
            .width('100%')

            Row({ space: 12 }) {
              this.buildFormItem('预期产量', '例如：6.2吨/公顷', (value: string) => {
                this.yield = value;
              }, this.yield, 52)

              this.buildFormSelectItem('生长状况', this.getHealthOptions(), (value: string) => {
                this.health = value;
              }, 44)
            }
            .width('100%')

            // 环境分析
            Text('环境适应性分析')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .width('100%')
              .margin({ top: 20, bottom: 10 })

            Row({ space: 12 }) {
              this.buildFormItem('抗病性', '0-100', (value: string) => {
                this.environmentAnalysis1 = parseInt(value) || 0;
              }, this.environmentAnalysis1.toString(), 31)

              this.buildFormItem('温度适应性', '0-100', (value: string) => {
                this.environmentAnalysis2 = parseInt(value) || 0;
              }, this.environmentAnalysis2.toString(), 31)

              this.buildFormItem('湿度适应性', '0-100', (value: string) => {
                this.environmentAnalysis3 = parseInt(value) || 0;
              }, this.environmentAnalysis3.toString(), 31)
            }
            .width('100%')

            Row({ space: 12 }) {
              this.buildFormItem('光照适应性', '0-100', (value: string) => {
                this.environmentAnalysis4 = parseInt(value) || 0;
              }, this.environmentAnalysis4.toString(), 31)

              this.buildFormItem('土壤适应性', '0-100', (value: string) => {
                this.environmentAnalysis5 = parseInt(value) || 0;
              }, this.environmentAnalysis5.toString(), 31)
            }
            .width('100%')

            // 管理任务
            Text('管理任务')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .width('100%')
              .margin({ top: 20, bottom: 10 })

            this.buildFormItem('任务时间1', '例如：今日', (value: string) => {
              this.taskTime1 = value;
            }, this.taskTime1)

            this.buildFormItem('任务描述1', '请输入任务描述', (value: string) => {
              this.desc1 = value;
            }, this.desc1)

            this.buildFormItem('任务建议1', '请输入任务建议', (value: string) => {
              this.recommendation1 = value;
            }, this.recommendation1)

            this.buildFormItem('任务时间2', '例如：3天后', (value: string) => {
              this.taskTime2 = value;
            }, this.taskTime2)

            this.buildFormItem('任务描述2', '请输入任务描述', (value: string) => {
              this.desc2 = value;
            }, this.desc2)

            this.buildFormItem('任务建议2', '请输入任务建议', (value: string) => {
              this.recommendation2 = value;
            }, this.recommendation2)

            // 图片
            this.buildFormItem('作物图片', 'https://rin-img.liyunfei.eu.org/images/', (value: string) => {
              this.cropImg = value;
            }, this.cropImg)

            // 提交按钮
            Button('提交')
              .width('90%')
              .height(50)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .backgroundColor('#4CAF50')
              .enabled(!this.isLoading)
              .onClick(() => {
                this.submitForm();
              })
              .margin({ top: 30, bottom: 50 })
          }
          .width('90%')
          .padding({ bottom: 20 })
        }
        .width('100%')
        .backgroundColor('#FFFFFF')
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      // 提示Toast
      if (this.showToast) {
        Text(this.toastMessage)
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor(Color.Black)
          .opacity(0.8)
          .padding({
            left: 20,
            right: 20,
            top: 12,
            bottom: 12
          })
          .borderRadius(25)
          .position({ x: '50%', y: '50%' })
          .markAnchor({ x: '50%', y: '50%' })
          .zIndex(1000)
      }

      // 加载指示器
      if (this.isLoading) {
        LoadingProgress()
          .width(60)
          .height(60)
          .color('#4CAF50')
          .zIndex(1000)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 表单输入项构建器
  @Builder
  buildFormItem(label: string, hint: string, onChange: (value: string) => void, value: string,
    widthPercent: number = 100): void {
    Column() {
      Text(label)
        .fontSize(14)
        .fontColor('#333333')
        .margin({ bottom: 5 })
        .alignSelf(ItemAlign.Start)

      TextInput({ placeholder: hint, text: value })
        .width('100%')
        .height(45)
        .borderRadius(8)
        .padding({ left: 10 })
        .backgroundColor('#F5F5F5')
        .onChange((value: string) => {
          onChange(value);
        })
    }
    .margin({ bottom: 15 })
    .width(`${widthPercent}%`)
  }

  // 表单下拉选择项构建器
  @Builder
  buildFormSelectItem(label: string, options: SelectOption[], onChange: (value: string) => void,
    widthPercent: number = 100): void {
    Column() {
      Text(label)
        .fontSize(14)
        .fontColor('#333333')
        .margin({ bottom: 5 })
        .alignSelf(ItemAlign.Start)

      Select(options)
        .selected(options.findIndex(item => item.value === this.health))
        .value(this.health)
        .width('100%')
        .height(45)
        .borderRadius(8)
        .backgroundColor('#F5F5F5')
        .onSelect((index: number, value: string) => {
          onChange(value);
        })
    }
    .margin({ bottom: 15 })
    .width(`${widthPercent}%`)
  }
}