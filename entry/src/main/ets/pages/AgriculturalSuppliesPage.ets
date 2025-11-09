import router from '@ohos.router';

interface ProductItem {
  id: string;
  name: string;
  category: string;
  price: number;
  unit: string;
  description: string;
  image: string;
  rating: number;
  salesCount: number;
  stock: number;
}

@Entry
@Component
export struct AgriculturalSuppliesPage {//农技商城
  @State selectedCategory: string = '全部';
  @State cartCount: number = 0;
  @State productList: Array<ProductItem> = [
    { 
      id: '1', 
      name: '有机复合肥料', 
      category: '肥料', 
      price: 89.9, 
      unit: '袋', 
      description: '高效有机复合肥，含有多种微量元素，适合蔬菜种植使用', 
      image: 'sun', //fertilizer_1
      rating: 4.8, 
      salesCount: 256, 
      stock: 150 
    },
    { 
      id: '2', 
      name: '生物农药', 
      category: '农药', 
      price: 45.8, 
      unit: '瓶', 
      description: '环保型生物农药，对病虫害防治效果好，对作物安全', 
      image: 'sun', //pesticide_1
      rating: 4.7, 
      salesCount: 189, 
      stock: 80 
    },
    { 
      id: '3', 
      name: '优质番茄种子', 
      category: '种子', 
      price: 28.5, 
      unit: '包', 
      description: '抗病性强，产量高的优质番茄种子，适合温室种植', 
      image: 'sun', //seeds_1
      rating: 4.9, 
      salesCount: 342, 
      stock: 200 
    },
    { 
      id: '4', 
      name: '智能灌溉控制器', 
      category: '设备', 
      price: 299.0, 
      unit: '台', 
      description: '智能灌溉控制系统，支持手机APP远程控制，定时灌溉', 
      image: 'sun', //device_1
      rating: 4.6, 
      salesCount: 128, 
      stock: 45 
    },
    { 
      id: '5', 
      name: '农用工具套装', 
      category: '工具', 
      price: 128.0, 
      unit: '套', 
      description: '包含锄头、镰刀、剪刀等常用农用工具，质量可靠', 
      image: 'sun', //tools_1
      rating: 4.5, 
      salesCount: 167, 
      stock: 90 
    },
    { 
      id: '6', 
      name: '温室大棚膜', 
      category: '材料', 
      price: 15.8, 
      unit: '平方米', 
      description: '高透光率大棚膜，抗紫外线，使用寿命长', 
      image: 'sun', //film_1
      rating: 4.7, 
      salesCount: 298, 
      stock: 500 
    }
  ];

  categories: string[] = ['全部', '肥料', '农药', '种子', '设备', '工具', '材料'];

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

        Text('农资商城')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Stack() {
          Image($r('app.media.ic_share'))
            .width(24)
            .height(24)

          if (this.cartCount > 0) {
            Text(`${this.cartCount}`)
              .fontSize(12)
              .fontColor('#FFFFFF')
              .backgroundColor('#FF3B30')
              .borderRadius(8)
              .padding({ left: 4, right: 4, top: 2, bottom: 2 })
              .position({ x: 16, y: -8 })
          }
        }
        .onClick(() => {
          // 跳转到购物车页面
        })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 搜索框
      Row() {
        Image($r('app.media.ic_share'))
          .width(20)
          .height(20)
          .margin({ left: 12, right: 8 })

        Text('搜索农资产品')
          .fontSize(14)
          .fontColor('#999999')
          .layoutWeight(1)
      }
      .width('100%')
      .height(40)
      .backgroundColor('#F5F5F5')
      .borderRadius(20)
      .margin({ left: 16, right: 16, top: 12 })
      .padding({ left: 8, right: 12 })
      .onClick(() => {
        // 搜索功能
      })

      // 分类选择
      Scroll() {
        Row({ space: 12 }) {
          ForEach(this.categories, (category: string) => {
            Text(category)
              .fontSize(14)
              .fontColor(this.selectedCategory === category ? '#FFFFFF' : '#666666')
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .backgroundColor(this.selectedCategory === category ? '#007AFF' : '#F5F5F5')
              .borderRadius(16)
              .onClick(() => {
                this.selectedCategory = category;
              })
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16 })
      }
      .scrollBar(BarState.Off)
      .width('100%')

      // 产品列表
      Grid() {
        ForEach(this.productList.filter((item: ProductItem) =>
          this.selectedCategory === '全部' || item.category === this.selectedCategory
        ), (product: ProductItem) => {
          GridItem() {
            Column({ space: 8 }) {
              Image($r(`app.media.${product.image}`))
                .width('100%')
                .height(120)
                .borderRadius(8)
                .backgroundColor('#F5F5F5')

              Text(product.name)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width('100%')

              Text(`¥${product.price}/${product.unit}`)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FF3B30')
                .width('100%')

              Row({ space: 4 }) {
                Text('⭐')
                  .fontSize(12)

                Text(`${product.rating}`)
                  .fontSize(12)
                  .fontColor('#666666')

                Text(`已售${product.salesCount}`)
                  .fontSize(12)
                  .fontColor('#666666')
                  .layoutWeight(1)
              }
              .width('100%')

              Button('加入购物车')
                .width('100%')
                .height(32)
                .fontSize(14)
                .fontColor('#007AFF')
                .backgroundColor('#E6F3FF')
                .borderRadius(16)
                .onClick(() => {
                  this.cartCount++;
                  // 添加到购物车功能
                })
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
            .onClick(() => {
              // 跳转到产品详情页
            })
          }
        })
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(12)
      .columnsGap(12)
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