import router from '@ohos.router';

@Entry
@Component
struct UserAgreementPage {
  @State scrollOffset: number = 0;
  private scroller: Scroller = new Scroller();

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Button({ type: ButtonType.Circle }) {
          Image($r('app.media.left'))
            .width(20)
            .height(20)
            .fillColor('#000')
            .background(Color.White)
        }
        .width(40)
        .height(40)
        // .backgroundColor('#4CAF50')
        .onClick(() => {
          router.back();
        })

        // Text('用户协议')
        //   .fontSize(20)
        //   .fontWeight(FontWeight.Bold)
        //   .fontColor('#000')
        //   .layoutWeight(1)
        //   .textAlign(TextAlign.Center)
        //
        //
        // Row()
        //   .width(40)
        //   .height(40)
      }
      .width('100%')
      .height(60)
      .padding({ left: 16, right: 16 })
      // .backgroundColor('#4CAF50')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 协议内容
      Scroll(this.scroller) {
        Column({ space: 20 }) {
          // 更新日期
          Text(`最后更新日期：2025年11月12日`)
            .fontSize(14)
            .fontColor('#666666')
            .width('100%')
            .textAlign(TextAlign.End)
            .margin({ top: 20, right: 20 })

          // 协议标题
          Text('丰年知物用户协议')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ bottom: 20 })

          // 协议内容
          Column({ space: 16 }) {
            // 1. 引言
            this.buildSection('1. 引言', [
              '欢迎使用丰年知物智能农业管理系统！本用户协议（以下简称"本协议"）是您与丰年知物之间关于使用本软件的法律协议。',
              '丰年知物是一款专注于智慧农业管理的应用程序，旨在通过先进的物联网技术和数据分析，为农业生产者提供精准的种植管理解决方案。',
              '请您在使用本软件前，仔细阅读并充分理解本协议的全部内容。一旦您开始使用本软件，即表示您已充分理解并同意接受本协议的全部条款。'
            ])

            // 2. 服务内容
            this.buildSection('2. 服务内容', [
              '丰年知物提供以下主要服务：',
              '• 环境监测：实时监测农场的温度、湿度、光照强度等环境参数',
              '• 智能控制：远程控制灌溉系统、通风设备、照明设备等农业设施',
              '• 数据分析：提供作物生长数据分析、环境趋势预测等功能',
              '• 作物管理：记录作物生长周期、健康状态、产量预测等信息',
              '• 专家建议：基于数据分析提供科学的种植建议和管理方案'
            ])

            // 3. 用户权利与义务
            this.buildSection('3. 用户权利与义务', [
              '用户享有以下权利：',
              '• 使用本软件提供的各项功能和服务',
              '• 查看和管理自己的农场数据',
              '• 获得技术支持和客户服务',
              '• 对软件功能提出建议和意见',
              '',
              '用户应履行以下义务：',
              '• 提供真实、准确的注册信息',
              '• 妥善保管账号和密码，不得将账号借给他人使用',
              '• 遵守相关法律法规，不得利用本软件从事违法活动',
              '• 不得干扰或破坏本软件的正常运行'
            ])

            // 4. 隐私保护
            this.buildSection('4. 隐私保护', [
              '我们重视您的隐私保护，关于个人信息收集、使用和保护的详细规定，请参见《隐私政策》。',
              '我们承诺：',
              '• 仅收集提供服务所必需的个人信息',
              '• 采用安全措施保护您的个人信息',
              '• 未经您的同意，不向第三方披露您的个人信息',
              '• 您有权查看、修改或删除您的个人信息'
            ])

            // 5. 知识产权
            this.buildSection('5. 知识产权', [
              '本软件的所有内容，包括但不限于文字、图片、音频、视频、软件、程序、版面设计等均为丰年知物或其关联公司所有，受中国及国际知识产权法的保护。',
              '未经丰年知物书面许可，任何人不得以任何形式使用、复制、修改、传播本软件的任何内容。'
            ])

            // 6. 免责声明
            this.buildSection('6. 免责声明', [
              '本软件提供的信息和建议仅供参考，不构成专业的农业技术指导。用户在农业生产决策中应结合实际情况和专业建议进行判断。',
              '因不可抗力、网络故障、设备故障等原因导致的服务中断或数据丢失，丰年知物不承担责任。',
              '用户因使用本软件而产生的任何直接或间接损失，丰年知物不承担赔偿责任。'
            ])

            // 7. 协议修改
            this.buildSection('7. 协议修改', [
              '丰年知物有权根据需要修改本协议。修改后的协议将在软件内公布，自公布之日起生效。',
              '如果您不同意修改后的协议，应立即停止使用本软件。继续使用本软件即表示您同意修改后的协议。'
            ])

            // 8. 争议解决
            this.buildSection('8. 争议解决', [
              '因本协议引起的或与本协议有关的任何争议，双方应友好协商解决。',
              '协商不成的，任何一方均可向丰年知物所在地有管辖权的人民法院提起诉讼。'
            ])

            // 9. 联系方式
            this.buildSection('9. 联系方式', [
              '如您对本协议有任何疑问或建议，请通过以下方式联系我们：',
              '• 邮箱：support@fengnianzhiwu.com',
              '• 电话：400-123-4567',
              '• 地址：中国河南省郑州市高新技术产业开发区'
            ])
          }
          .width('100%')
          .padding({ left: 20, right: 20 })

          Column()
            .height(50)
        }
        .width('100%')
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .onScroll((xOffset: number, yOffset: number) => {
        this.scrollOffset = yOffset;
      })
    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }


  @Builder
  buildSection(title: string, contents: string[]) {
    Column({ space: 12 }) {
      Text(title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 10 })

      ForEach(contents, (content: string) => {
        Text(content)
          .fontSize(14)
          .fontColor('#666666')
          .width('100%')
          .lineHeight(22)
          .textAlign(TextAlign.Start)
      })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

}