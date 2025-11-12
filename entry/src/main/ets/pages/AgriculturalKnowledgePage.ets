import router from '@ohos.router';

interface KnowledgeItem {
  id: string;
  title: string;
  category: string;
  summary: string;
  publishTime: string;
  viewCount: number;
  likeCount: number;
  coverImage: string;
}

@Entry
@Component
export struct AgriculturalKnowledgePage { //农技知识库
  @State selectedCategory: string = '全部';
  @State knowledgeList: Array<KnowledgeItem> = [
    {
      id: '1',
      title: '番茄种植技术要点',
      category: '蔬菜种植',
      summary: '详细介绍番茄的种植环境要求、播种时间、管理要点等技术内容...',
      publishTime: '2024-11-05',
      viewCount: 1256,
      likeCount: 89,
      coverImage: 'book1' //tomato_knowledge
    },
    {
      id: '2',
      title: '温室蔬菜病虫害防治指南',
      category: '病虫害防治',
      summary: '常见温室蔬菜病虫害的识别方法、预防措施和治疗方案...',
      publishTime: '2024-11-04',
      viewCount: 982,
      likeCount: 76,
      coverImage: 'book2'//pest_control
    },
    {
      id: '3',
      title: '智能灌溉系统的使用与维护',
      category: '设施农业',
      summary: '智能灌溉系统的安装调试、日常使用方法和维护保养知识...',
      publishTime: '2024-11-03',
      viewCount: 756,
      likeCount: 54,
      coverImage: 'book3'//irrigation_system
    },
    {
      id: '4',
      title: '有机肥料的选择与使用',
      category: '土壤肥料',
      summary: '不同类型有机肥料的特点、适用作物及使用注意事项...',
      publishTime: '2024-11-02',
      viewCount: 623,
      likeCount: 42,
      coverImage: 'book4'//organic_fertilizer
    },
    {
      id: '5',
      title: '黄瓜高产栽培技术',
      category: '蔬菜种植',
      summary: '黄瓜的高产栽培技术要点，包括品种选择、整地施肥、田间管理等...',
      publishTime: '2024-11-01',
      viewCount: 892,
      likeCount: 67,
      coverImage: 'book5'
    }
  ];
  categories: string[] = ['全部', '蔬菜种植', '病虫害防治', '设施农业', '土壤肥料', '水果种植'];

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

        Text('农技知识库')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('搜索')
          .fontSize(16)
          .fontColor('#333333')
          .onClick(() => {
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 分类选择
      Scroll() {
        Row({ space: 12 }) {
          ForEach(this.categories, (category: string) => {
            Text(category)
              .fontSize(14)
              .fontColor(this.selectedCategory === category ? '#FFFFFF' : '#666666')
              .padding({
                left: 12,
                right: 12,
                top: 6,
                bottom: 6
              })
              .backgroundColor(this.selectedCategory === category ? '#007AFF' : '#F5F5F5')
              .borderRadius(16)
              .onClick(() => {
                this.selectedCategory = category;
              })
          })
        }
        .padding({ left: 16, right: 16, top: 16 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')

      // 知识列表
      List({ space: 12 }) {
        ForEach(
          this.knowledgeList.filter((item: KnowledgeItem) =>
          this.selectedCategory === '全部' || item.category === this.selectedCategory
          ),
          (knowledge: KnowledgeItem) => {
            ListItem() {
              Row() {
                Image($r(`app.media.${knowledge.coverImage}`))
                  .width(80)
                  .height(80)
                  .borderRadius(8)
                  .margin({ right: 12 })

                Column({ space: 8 }) {
                  Text(knowledge.title)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(knowledge.summary)
                    .fontSize(14)
                    .fontColor('#666666')
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Row({ space: 10 }) {
                    Text(knowledge.category)
                      .fontSize(12)
                      .fontColor('#007AFF')
                      .padding({
                        left: 6,
                        right: 6,
                        top: 2,
                        bottom: 2
                      })
                      .backgroundColor('#E6F3FF')
                      .borderRadius(4)
                    Row({ space: 4 }) {
                      Image($r('app.media.read'))
                        .width(15)
                        .height(15)
                      Text(`${knowledge.viewCount}`)
                        .fontSize(12)
                        .fontColor('#666666')
                    }

                    Row({ space: 4 }) {
                      Image($r('app.media.feed'))
                        .width(18)
                        .height(18)
                      Text(`${knowledge.likeCount}`)
                        .fontSize(12)
                        .fontColor('#666666')
                    }

                    Text(knowledge.publishTime)
                      .fontSize(12)
                      .fontColor('#999999')
                  }
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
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