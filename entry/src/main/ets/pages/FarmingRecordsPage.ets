import router from '@ohos.router';

interface FarmingRecord {
  id: string;
  date: string;
  type: string;
  crop: string;
  description: string;
  location: string;
  operator: string;
}

@Entry
@Component
export struct FarmingRecordsPage { //农事记录
  @State farmingRecords: Array<FarmingRecord> = [
    {
      id: '1',
      date: '2024-11-06',
      type: '播种',
      crop: '番茄',
      description: '温室A区域播种番茄种子，使用育苗盘进行培育',
      location: '温室A',
      operator: '张农'
    },
    {
      id: '2',
      date: '2024-11-05',
      type: '施肥',
      crop: '黄瓜',
      description: '温室B区域黄瓜施肥，使用复合肥料，稀释比例1:1000',
      location: '温室B',
      operator: '李农'
    },
    {
      id: '3',
      date: '2024-11-04',
      type: '灌溉',
      crop: '茄子',
      description: '温室C区域茄子灌溉，灌溉量500L，持续时间30分钟',
      location: '温室C',
      operator: '王农'
    },
    {
      id: '4',
      date: '2024-11-03',
      type: '病虫害防治',
      crop: '辣椒',
      description: '温室A区域辣椒病虫害防治，使用生物农药，喷洒均匀',
      location: '温室A',
      operator: '赵农'
    },
    {
      id: '5',
      date: '2024-11-02',
      type: '采收',
      crop: '菠菜',
      description: '温室B区域菠菜采收，采收量15kg，品质良好',
      location: '温室B',
      operator: '张农'
    }
  ];

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .onClick(() => {
            router.back();
          })

        Text('农事记录')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('添加')
          .fontSize(16)
          .fontColor('#007AFF')
          .onClick(() => {
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 统计卡片
      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text('本月记录')
            .fontSize(14)
            .fontColor('#666666')

          Text('28')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
        }
        .width('33%')
        .height(80)
        .padding(12)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
        .shadow({
          radius: 4,
          color: 0x0F000000,
          offsetX: 0,
          offsetY: 1
        })

        Column({ space: 4 }) {
          Text('涉及作物')
            .fontSize(14)
            .fontColor('#666666')

          Text('12')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
        }
        .width('33%')
        .height(80)
        .padding(12)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
        .shadow({
          radius: 4,
          color: 0x0F000000,
          offsetX: 0,
          offsetY: 1
        })

        Column({ space: 4 }) {
          Text('作业面积')
            .fontSize(14)
            .fontColor('#666666')

          Text('5.2')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
        }
        .width('33%')
        .height(80)
        .padding(12)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
        .shadow({
          radius: 4,
          color: 0x0F000000,
          offsetX: 0,
          offsetY: 1
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16 })

      // 农事记录列表
      List({ space: 12 }) {
        ForEach(this.farmingRecords, (record: FarmingRecord) => {
          ListItem() {
            Column({ space: 12 }) {
              Row() {
                Text(record.type)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
                  .padding({
                    left: 8,
                    right: 8,
                    top: 4,
                    bottom: 4
                  })
                  .backgroundColor('#E8F5E8')
                  .borderRadius(4)

                Blank()

                Text(record.date)
                  .fontSize(14)
                  .fontColor('#666666')
              }
              .width('100%')

              Text(record.description)
                .fontSize(14)
                .fontColor('#666666')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Row({ space: 16 }) {
                Row({ space: 4 }) {
                  Image($r('app.media.crop_icon'))
                    .width(16)
                    .height(16)

                  Text(record.crop)
                    .fontSize(14)
                    .fontColor('#666666')
                }

                Row({ space: 4 }) {
                  Image($r('app.media.area_icon'))
                    .width(16)
                    .height(16)

                  Text(record.location)
                    .fontSize(14)
                    .fontColor('#666666')
                }

                Row({ space: 4 }) {
                  Image($r('app.media.ic_org'))
                    .width(16)
                    .height(16)

                  Text(record.operator)
                    .fontSize(14)
                    .fontColor('#666666')
                }
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .shadow({
              radius: 4,
              color: 0x0F000000,
              offsetX: 0,
              offsetY: 1
            })
            .onClick(() => {
            })
          }
        })
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16, top: 16 })
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }
}