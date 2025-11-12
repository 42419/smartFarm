import router from '@ohos.router';

@Entry
@Component
struct PrivacyPolicyPage {
  @State scrollOffset: number = 0;
  private scroller: Scroller = new Scroller();

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Button({ type: ButtonType.Circle }) {
          Image($r('sys.symbol.chevron_left'))
            .width(20)
            .height(20)
            .fillColor('#FFFFFF')
        }
        .width(40)
        .height(40)
        .backgroundColor('#4CAF50')
        .onClick(() => {
          router.back();
        })

        Text('隐私政策')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        // 占位元素，保持标题居中
        Row()
          .width(40)
          .height(40)
      }
      .width('100%')
      .height(60)
      .padding({ left: 16, right: 16 })
      // .backgroundColor('#4CAF50')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 政策内容
      Scroll(this.scroller) {
        Column({ space: 20 }) {
          // 更新日期
          Text(`最后更新日期：2025年11月12日`)
            .fontSize(14)
            .fontColor('#666666')
            .width('100%')
            .textAlign(TextAlign.End)
            .margin({ top: 20, right: 20 })

          // 政策标题
          Text('丰年知物隐私政策')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ bottom: 20 })

          // 政策内容
          Column({ space: 16 }) {
            // 1. 引言
            this.buildSection('1. 引言', [
              '欢迎使用丰年知物智能农业管理系统！我们深知个人信息对您的重要性，并会尽全力保护您的个人信息安全可靠。',
              '本隐私政策（以下简称"本政策"）旨在详细说明丰年知物如何收集、使用、存储和保护您的个人信息。请在使用我们的服务前，仔细阅读并理解本政策的全部内容。',
              '使用我们的服务即表示您已充分理解并同意本政策的全部条款。如果您不同意本政策的任何内容，应立即停止使用我们的服务。'
            ])

            // 2. 信息收集
            this.buildSection('2. 信息收集', [
              '为了提供更好的服务，我们可能会收集以下类型的个人信息：',
              '',
              '2.1 账户信息',
              '• 用户名、密码、手机号码、电子邮箱',
              '• 农场名称、地理位置信息',
              '',
              '2.2 设备信息',
              '• 设备型号、操作系统版本',
              '• 设备唯一标识符、IP地址',
              '• 网络运营商信息',
              '',
              '2.3 使用信息',
              '• 传感器数据：温度、湿度、光照强度、土壤湿度等',
              '• 设备控制记录：灌溉、通风、照明等操作记录',
              '• 作物管理数据：种植时间、生长状态、产量信息等',
              '',
              '2.4 日志信息',
              '• 应用使用记录、错误日志',
              '• 服务访问时间、时长、频率'
            ])

            // 3. 信息使用
            this.buildSection('3. 信息使用', [
              '我们收集您的个人信息主要用于以下目的：',
              '• 提供和改进我们的服务',
              '• 个性化用户体验，提供定制化建议',
              '• 数据分析和科学研究，提升农业管理水平',
              '• 安全监控和欺诈预防',
              '• 法律合规和争议解决',
              '• 发送重要通知和服务更新'
            ])

            // 4. 信息共享
            this.buildSection('4. 信息共享', [
              '除以下情况外，我们不会与第三方共享您的个人信息：',
              '',
              '4.1 授权共享',
              '• 在获得您的明确同意后，与第三方共享特定信息',
              '',
              '4.2 服务提供商',
              '• 与为我们提供技术支持、数据分析等服务的合作伙伴共享必要信息',
              '• 这些合作伙伴必须遵守严格的保密义务',
              '',
              '4.3 法律要求',
              '• 根据法律法规、政府要求或司法命令',
              '• 为保护我们的权利、财产或安全',
              '• 为防止欺诈或违法行为'
            ])

            // 5. 信息存储
            this.buildSection('5. 信息存储', [
              '您的个人信息将存储在安全的服务器上，我们采取以下措施保护信息安全：',
              '',
              '5.1 技术措施',
              '• 采用SSL/TLS加密技术保护数据传输',
              '• 使用防火墙、入侵检测系统保护服务器安全',
              '• 定期进行安全评估和漏洞修复',
              '',
              '5.2 管理措施',
              '• 严格限制员工访问个人信息的权限',
              '• 定期进行隐私保护培训',
              '• 建立数据泄露应急响应机制',
              '',
              '5.3 存储期限',
              '• 账户信息：在账户存续期间及注销后6个月内',
              '• 使用数据：保存2年用于服务改进和分析',
              '• 日志信息：保存6个月用于安全和故障排查'
            ])

            // 6. 您的权利
            this.buildSection('6. 您的权利', [
              '根据相关法律法规，您享有以下权利：',
              '',
              '6.1 访问权',
              '• 您有权查看我们收集的关于您的个人信息',
              '',
              '6.2 更正权',
              '• 您有权要求更正不准确或不完整的个人信息',
              '',
              '6.3 删除权',
              '• 在特定情况下，您有权要求删除您的个人信息',
              '',
              '6.4 限制处理权',
              '• 在特定情况下，您有权限制我们处理您的个人信息',
              '',
              '6.5 数据可携权',
              '• 您有权获取您的个人信息副本，并转移给其他服务提供商'
            ])

            // 7. Cookie和追踪技术
            this.buildSection('7. Cookie和追踪技术', [
              '我们可能使用Cookie和类似技术来改善用户体验：',
              '• 记住您的登录状态和偏好设置',
              '• 分析应用使用情况，优化服务功能',
              '• 提供个性化的内容和建议',
              '',
              '您可以通过设备设置管理Cookie偏好，但这可能影响某些功能的正常使用。'
            ])

            // 8. 第三方服务
            this.buildSection('8. 第三方服务', [
              '我们的应用可能包含第三方服务或链接到第三方网站：',
              '• 华为云服务：用于数据存储和分析',
              '• 地图服务：用于农场定位和导航',
              '• 天气服务：用于获取天气预报信息',
              '',
              '这些第三方服务有自己的隐私政策，我们不对其隐私实践负责。建议您阅读这些第三方的隐私政策。'
            ])

            // 9. 儿童隐私
            this.buildSection('9. 儿童隐私', [
              '我们的服务主要面向成年农业生产者，不故意收集14岁以下儿童的个人信息。',
              '如果您是儿童的父母或监护人，发现我们收集了您孩子的个人信息，请立即联系我们，我们将及时删除相关信息。'
            ])

            // 10. 政策更新
            this.buildSection('10. 政策更新', [
              '我们可能会不时更新本隐私政策。重大变更时，我们会通过应用内通知或其他适当方式告知您。',
              '更新后的政策将在发布后生效，继续使用我们的服务即表示您同意更新后的政策。'
            ])

            // 11. 联系我们
            this.buildSection('11. 联系我们', [
              '如您对本隐私政策有任何疑问、意见或请求，请通过以下方式联系我们：',
              '',
              '隐私保护负责人邮箱：privacy@fengnianzhiwu.com',
              '客户服务邮箱：support@fengnianzhiwu.com',
              '联系电话：400-123-4567',
              '地址：中国河南省郑州市高新技术产业开发区丰年知物大厦',
              '',
              '我们将在收到您的请求后15个工作日内给予回复。'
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
  }
}