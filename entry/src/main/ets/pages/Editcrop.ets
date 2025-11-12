import router from '@ohos.router';
import { CloudDBService } from '../service/CloudDBService1';
import { crop } from '../model/crop';

interface SelectOption {
  label: string;
  value: string;
}

interface CropParams {
  cropName: string;
  plantDate: string;
  harvestDate: string;
  area: string;
  current: string;
  total: string;
  health: string;
  cropImg: string;
}

@Entry
@Component
struct EditcropPage {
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
  @State isDataLoaded: boolean = false;

  // 页面加载：初始化数据库 + 接收作物名称 + 从数据库查询数据
  async aboutToAppear() {
    console.log('[Editcrop] 页面加载开始');

    const initSuccess = await CloudDBService.init(getContext(this));
    if (!initSuccess) {
      console.error('[Editcrop] 数据库初始化失败');
      this.showToastMessage('数据库初始化失败');
      return;
    }

    console.log('[Editcrop] 数据库初始化成功');

    try {
      // 获取路由参数 - 只需要作物名称
      const params = router.getParams() as CropParams;
      console.log('[Editcrop] 获取到的params:', JSON.stringify(params));

      if (!params || !params.cropName) {
        console.error('[Editcrop] 未获取到作物名称');
        this.showToastMessage('未获取到作物名称');
        return;
      }

      const cropName = params.cropName;
      console.log('[Editcrop] 作物名称:', cropName);

      // 从数据库查询作物数据
      const cropList = await CloudDBService.queryCrop(cropName);
      console.log(`[Editcrop] 查询到${cropList.length}条数据`);

      if (cropList.length === 0) {
        console.error('[Editcrop] 未找到该作物数据');
        this.showToastMessage('未找到该作物数据');
        return;
      }

      // 获取第一条数据
      const cropData = cropList[0];

      // 赋值给状态变量
      this.cropName = cropData.getCropName() || '';
      this.plantDate = cropData.getPlantDate() || '';
      this.harvestDate = cropData.getHarvestDate() || '';
      this.area = cropData.getArea() || 0;
      this.current = cropData.getCurrent() || 0;
      this.total = cropData.getTotal() || 0;
      this.cropHeight = cropData.getHeight() || '';
      this.leafCount = cropData.getLeafCount() || '';
      this.health = cropData.getHealth() || '良好';
      this.yield = cropData.getYield() || '';
      this.environmentAnalysis1 = cropData.getEnvironmentAnalysis1() || 0;
      this.environmentAnalysis2 = cropData.getEnvironmentAnalysis2() || 0;
      this.environmentAnalysis3 = cropData.getEnvironmentAnalysis3() || 0;
      this.environmentAnalysis4 = cropData.getEnvironmentAnalysis4() || 0;
      this.environmentAnalysis5 = cropData.getEnvironmentAnalysis5() || 0;
      this.desc1 = cropData.getDesc1() || '';
      this.recommendation1 = cropData.getRecommendation1() || '';
      this.desc2 = cropData.getDesc2() || '';
      this.recommendation2 = cropData.getRecommendation2() || '';
      this.cropImg = cropData.getCropImg() || '';
      this.taskTime1 = cropData.getTaskTime1() || '';
      this.taskTime2 = cropData.getTaskTime2() || '';
      this.isDataLoaded = true;

      console.log('[Editcrop] 数据加载完成');
      console.log('[Editcrop] 作物名称:', this.cropName);
      console.log('[Editcrop] 种植日期:', this.plantDate);
      console.log('[Editcrop] 面积:', this.area);
      console.log('[Editcrop] 健康状态:', this.health);

    } catch (error) {
      console.error('[Editcrop] 加载数据失败:', JSON.stringify(error));
      this.showToastMessage('加载数据失败');
    }
  }

  // 页面消失：关闭数据库连接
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

  // 提交表单：更新数据库
  async submitForm() {
    if (!this.validateForm()) {
      return;
    }
    this.isLoading = true;
    try {
      const cropData = this.createCropData();
      // 调用数据库更新方法（需确保 CloudDBService 有 updateCrop）
      const updateSuccess = await CloudDBService.updateCrop(cropData);

      this.isLoading = false;
      if (updateSuccess) {
        this.showToastMessage('修改成功');
        setTimeout(() => router.back(), 1500);
      } else {
        this.showToastMessage('修改失败（数据库更新失败）');
      }
    } catch (err) {
      this.isLoading = false;
      this.showToastMessage('修改失败：' + JSON.stringify(err));
    }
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
            Text('修改作物信息')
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
            Text('基本信息')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .width('100%')
              .margin({ bottom: 10 })

            // 作物名称
            Column() {
              Text('作物名称')
                .fontSize(14)
                .fontColor('#333333')
                .margin({ bottom: 5 })
                .alignSelf(ItemAlign.Start);
              Text(this.cropName || '未设置')
                .width('100%')
                .height(45)
                .borderRadius(8)
                .padding({ left: 10 })
                .backgroundColor('#E0E0E0')
                .fontSize(15)
                .fontColor('#999999')
                .textAlign(TextAlign.Start)
            }
            .margin({ bottom: 15 })
            .width('100%')

            // 日期
            Row({ space: 12 }) {
              Column() {
                Text('种植日期')
                  .fontSize(14)
                  .fontColor('#333333')
                  .margin({ bottom: 5 })
                  .alignSelf(ItemAlign.Start);
                TextInput({ placeholder: 'YYYY-MM-DD', text: this.plantDate })
                  .width('100%')
                  .height(45)
                  .borderRadius(8)
                  .padding({ left: 10 })
                  .backgroundColor('#F5F5F5')
                  .fontSize(15)
                  .onChange((value: string) => {
                    this.plantDate = value;
                    console.log('[Editcrop] 种植日期改变:', value);
                  });
              }
              .layoutWeight(1)
              .margin({ bottom: 15 })

              Column() {
                Text('收获日期')
                  .fontSize(14)
                  .fontColor('#333333')
                  .margin({ bottom: 5 })
                  .alignSelf(ItemAlign.Start);
                TextInput({ placeholder: 'YYYY-MM-DD', text: this.harvestDate })
                  .width('100%')
                  .height(45)
                  .borderRadius(8)
                  .padding({ left: 10 })
                  .backgroundColor('#F5F5F5')
                  .fontSize(15)
                  .onChange((value: string) => {
                    this.harvestDate = value;
                    console.log('[Editcrop] 收获日期改变:', value);
                  });
              }
              .layoutWeight(1)
              .margin({ bottom: 15 })
            }
            .width('100%')

            // 面积和生长进度
            Row({ space: 12 }) {
              Column() {
                Text('种植面积（亩）')
                  .fontSize(14)
                  .fontColor('#333333')
                  .margin({ bottom: 5 })
                  .alignSelf(ItemAlign.Start);
                TextInput({ placeholder: '请输入数字', text: this.area.toString() })
                  .width('100%')
                  .height(45)
                  .borderRadius(8)
                  .padding({ left: 10 })
                  .backgroundColor('#F5F5F5')
                  .fontSize(15)
                  .type(InputType.Number)
                  .onChange((value: string) => {
                    this.area = parseFloat(value) || 0;
                  });
              }
              .layoutWeight(1)
              .margin({ bottom: 15 })

              Column() {
                Text('生长天数')
                  .fontSize(14)
                  .fontColor('#333333')
                  .margin({ bottom: 5 })
                  .alignSelf(ItemAlign.Start);
                TextInput({ placeholder: '当前天数', text: this.current.toString() })
                  .width('100%')
                  .height(45)
                  .borderRadius(8)
                  .padding({ left: 10 })
                  .backgroundColor('#F5F5F5')
                  .fontSize(15)
                  .type(InputType.Number)
                  .onChange((value: string) => {
                    this.current = parseInt(value) || 0;
                  });
              }
              .layoutWeight(1)
              .margin({ bottom: 15 })

              Column() {
                Text('总周期')
                  .fontSize(14)
                  .fontColor('#333333')
                  .margin({ bottom: 5 })
                  .alignSelf(ItemAlign.Start);
                TextInput({ placeholder: '总天数', text: this.total.toString() })
                  .width('100%')
                  .height(45)
                  .borderRadius(8)
                  .padding({ left: 10 })
                  .backgroundColor('#F5F5F5')
                  .fontSize(15)
                  .type(InputType.Number)
                  .onChange((value: string) => {
                    this.total = parseInt(value) || 0;
                  });
              }
              .layoutWeight(1)
              .margin({ bottom: 15 })
            }
            .width('100%')

            // 健康状态选择
            this.buildFormSelectItem('健康状态', this.getHealthOptions(),
              (value: string) => {
                this.health = value;
              }, 100)

            // 图片
            Column() {
              Text('作物图片')
                .fontSize(14)
                .fontColor('#333333')
                .margin({ bottom: 5 })
                .alignSelf(ItemAlign.Start);
              TextInput({ placeholder: '请输入图片网址', text: this.cropImg })
                .width('100%')
                .height(45)
                .borderRadius(8)
                .padding({ left: 10 })
                .backgroundColor('#F5F5F5')
                .fontSize(15)
                .onChange((value: string) => {
                  this.cropImg = value;
                });
            }
            .margin({ bottom: 15 })
            .width('100%')

            // 提交按钮
            Button('保存修改')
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
        .height('100%')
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
    .backgroundColor('#FFFFFF')
  }

  @Builder
  buildFormItem(
    label: string,
    hint: string,
    onChange: (value: string) => void,
    value: string,
    widthPercent: number = 100,
    enabled: boolean = true
  ): void {
    Column() {
      Text(label)
        .fontSize(14)
        .fontColor('#333333')
        .margin({ bottom: 5 })
        .alignSelf(ItemAlign.Start);
      TextInput({ placeholder: hint, text: value })
        .width('100%')
        .height(45)
        .borderRadius(8)
        .padding({ left: 10 })
        .backgroundColor(enabled ? '#F5F5F5' : '#E0E0E0')
        .enabled(enabled)
        .fontSize(15)
        .fontColor(enabled ? '#333333' : '#999999')
        .defaultFocus(false)
        .onChange((newValue: string) => {
          console.log(`[buildFormItem] ${label} 值改变: ${newValue}`);
          onChange(newValue);
        });
    }
    .margin({ bottom: 15 })
    .width(`${widthPercent}%`);
  }

  // 表单下拉选择项构建器
  @Builder
  buildFormSelectItem(label: string, options: SelectOption[],
    onChange: (value: string) => void, widthPercent: number = 100): void {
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
