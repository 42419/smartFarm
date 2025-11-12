import router from '@ohos.router';

interface Expert {
  id: string;
  name: string;
  title: string;
  specialty: string;
  experience: string;
  rating: number;
  consultationCount: number;
  avatar: string;
  status: string;
}

interface Consultation {
  id: string;
  expertName: string;
  question: string;
  answer: string;
  time: string;
  status: string;
}

@Entry
@Component
export struct ExpertConsultationPage { //专家咨询
  @State expertList: Array<Expert> = [
    {
      id: '1',
      name: '张教授',
      title: '高级农艺师',
      specialty: '蔬菜种植',
      experience: '15年经验',
      rating: 4.9,
      consultationCount: 256,
      avatar: '1',
      status: '在线'
    },
    {
      id: '2',
      name: '李博士',
      title: '植物病理专家',
      specialty: '病虫害防治',
      experience: '12年经验',
      rating: 4.8,
      consultationCount: 189,
      avatar: '2',
      status: '在线'
    },
    {
      id: '3',
      name: '王研究员',
      title: '土壤肥料专家',
      specialty: '土壤改良',
      experience: '18年经验',
      rating: 4.9,
      consultationCount: 342,
      avatar: '3',
      status: '忙碌'
    },
    {
      id: '4',
      name: '陈工程师',
      title: '农业设施专家',
      specialty: '温室技术',
      experience: '10年经验',
      rating: 4.7,
      consultationCount: 128,
      avatar: '4',
      status: '离线'
    },
    {
      id: '5',
      name: '赵专家',
      title: '灌溉技术专家',
      specialty: '节水灌溉',
      experience: '20年经验',
      rating: 4.8,
      consultationCount: 298,
      avatar: '5',
      status: '在线'
    }
  ];
  @State consultationHistory: Array<Consultation> = [
    {
      id: '1',
      expertName: '张教授',
      question: '番茄叶片发黄是什么原因？',
      answer: '可能是缺铁性黄化，建议补充铁肥...',
      time: '2024-11-05 14:30',
      status: '已解决'
    },
    {
      id: '2',
      expertName: '李博士',
      question: '黄瓜出现白粉病怎么处理？',
      answer: '建议使用生物农药，同时加强通风...',
      time: '2024-11-04 10:15',
      status: '已解决'
    }
  ];
  @State selectedTab: number = 0;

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

        Text('专家咨询')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('历史')
          .fontSize(16)
          .fontColor('#333333')
          .onClick(() => {
            this.selectedTab = 1;
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 选项卡
      Row({ space: 0 }) {
        Text('专家列表')
          .fontSize(16)
          .fontColor(this.selectedTab === 0 ? '#007AFF' : '#666666')
          .padding({
            left: 20,
            right: 20,
            top: 12,
            bottom: 12
          })
          .onClick(() => {
            this.selectedTab = 0;
          })

        Text('咨询记录')
          .fontSize(16)
          .fontColor(this.selectedTab === 1 ? '#007AFF' : '#666666')
          .padding({
            left: 20,
            right: 20,
            top: 12,
            bottom: 12
          })
          .onClick(() => {
            this.selectedTab = 1;
          })
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .margin({ left: 16, right: 16, top: 16 })

      // 内容区域
      if (this.selectedTab === 0) {
        // 专家列表
        List({ space: 12 }) {
          ForEach(this.expertList, (expert: Expert) => {
            ListItem() {
              Row() {
                Image($r(`app.media.${expert.avatar}`))
                  .width(60)
                  .height(60)
                  .borderRadius(30)
                  .margin({ right: 12 })

                Column({ space: 8 }) {
                  Row() {
                    Text(expert.name)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#333333')

                    Text(expert.title)
                      .fontSize(14)
                      .fontColor('#666666')
                      .margin({ left: 8 })
                  }
                  .width('100%')
                  .justifyContent(FlexAlign.Start)

                  Text(expert.specialty)
                    .fontSize(14)
                    .fontColor('#666666')

                  Row({ space: 16 }) {
                    Row({ space: 4 }) {
                      Text('⭐')
                        .fontSize(14)

                      Text(`${expert.rating}`)
                        .fontSize(14)
                        .fontColor('#666666')
                    }

                    Text(expert.experience)
                      .fontSize(14)
                      .fontColor('#666666')

                    Text(`${expert.consultationCount}次咨询`)
                      .fontSize(14)
                      .fontColor('#666666')
                  }
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Column({ space: 8 }) {
                  Text(expert.status)
                    .fontSize(14)
                    .fontColor(expert.status === '在线' ? '#34C759' :
                      expert.status === '忙碌' ? '#FF9500' : '#999999')
                    .padding({
                      left: 8,
                      right: 8,
                      top: 4,
                      bottom: 4
                    })
                    .backgroundColor(expert.status === '在线' ? '#E8F5E8' :
                      expert.status === '忙碌' ? '#FFF4E6' : '#F5F5F5')
                    .borderRadius(4)

                  Text('咨询')
                    .fontSize(14)
                    .fontColor('#007AFF')
                    .onClick(() => {
                    })
                }
                .alignItems(HorizontalAlign.End)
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
      } else {
        // 咨询记录
        List({ space: 12 }) {
          ForEach(this.consultationHistory, (record: Consultation) => {
            ListItem() {
              Column({ space: 12 }) {
                Row() {
                  Text(record.expertName)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .layoutWeight(1)

                  Text(record.status)
                    .fontSize(14)
                    .fontColor('#34C759')
                    .padding({
                      left: 8,
                      right: 8,
                      top: 4,
                      bottom: 4
                    })
                    .backgroundColor('#E8F5E8')
                    .borderRadius(4)
                }

                Text(`问题: ${record.question}`)
                  .fontSize(14)
                  .fontColor('#333333')

                Text(`回答: ${record.answer}`)
                  .fontSize(14)
                  .fontColor('#666666')
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })

                Text(record.time)
                  .fontSize(12)
                  .fontColor('#999999')
                  .alignSelf(ItemAlign.End)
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
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }
}