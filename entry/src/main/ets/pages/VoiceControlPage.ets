import router from '@ohos.router';

interface CommandH {
  id: string;
  command: string;
  time: string;
  status: string;
  response: string;
}

interface CommandQ {
  id: string;
  command: string;
  icon: string;
}

@Entry
@Component
export struct VoiceControlPage {//语音控制
  @State isListening: boolean = false;
  @State recognizedText: string = '';
  @State commandHistory: Array<CommandH> = [
    { 
      id: '1', 
      command: '打开温室A的灯', 
      time: '10:25', 
      status: '执行成功', 
      response: '温室A的补光灯已开启' 
    },
    { 
      id: '2', 
      command: '检查土壤湿度', 
      time: '10:18', 
      status: '执行成功', 
      response: '温室A土壤湿度为45%，温室B为52%，温室C为38%' 
    },
    { 
      id: '3', 
      command: '启动灌溉系统', 
      time: '09:45', 
      status: '执行失败', 
      response: '灌溉系统正在维护中，无法启动' 
    }
  ];

  @State quickCommands: Array<CommandQ> = [
    { id: '1', command: '打开补光灯', icon: 'light_on' },
    { id: '2', command: '启动灌溉', icon: 'cycle_icon' },
    { id: '3', command: '检查环境', icon: 'guangzhao' },
    { id: '4', command: '关闭设备', icon: 'deng_off' },
    { id: '5', command: '调节温度', icon: 'leaf' },
    { id: '6', command: '查看数据', icon: 'area_icon' }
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

        Text('语音控制')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('设置')
          .fontSize(16)
          .fontColor('#007AFF')
          .onClick(() => {
            // 语音设置功能
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 语音识别区域
      Column({ space: 16 }) {
        Text('语音控制面板')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)

        Column({ space: 12 }) {
          // 语音识别动画
          Column({ space: 8 }) {
            if (this.isListening) {
              // 语音识别动画
              Row({ space: 8 }) {
                Circle({ width: 12, height: 12 })
                  .fill('#007AFF')
                  .animation({
                    duration: 1000,
                    curve: Curve.EaseInOut,
                    iterations: -1,
                    playMode: PlayMode.Alternate
                  })

                Circle({ width: 16, height: 16 })
                  .fill('#007AFF')
                  .animation({
                    duration: 1000,
                    curve: Curve.EaseInOut,
                    iterations: -1,
                    playMode: PlayMode.Alternate,
                    delay: 200
                  })

                Circle({ width: 20, height: 20 })
                  .fill('#007AFF')
                  .animation({
                    duration: 1000,
                    curve: Curve.EaseInOut,
                    iterations: -1,
                    playMode: PlayMode.Alternate,
                    delay: 400
                  })

                Circle({ width: 16, height: 16 })
                  .fill('#007AFF')
                  .animation({
                    duration: 1000,
                    curve: Curve.EaseInOut,
                    iterations: -1,
                    playMode: PlayMode.Alternate,
                    delay: 600
                  })

                Circle({ width: 12, height: 12 })
                  .fill('#007AFF')
                  .animation({
                    duration: 1000,
                    curve: Curve.EaseInOut,
                    iterations: -1,
                    playMode: PlayMode.Alternate,
                    delay: 800
                  })
              }
            } else {
              Image($r('app.media.bell_icon'))
                .width(60)
                .height(60)
            }

            Text(this.isListening ? '正在聆听...' : '点击开始语音控制')
              .fontSize(16)
              .fontColor(this.isListening ? '#007AFF' : '#666666')
          }
          .width(120)
          .height(120)
          .backgroundColor(this.isListening ? '#E6F3FF' : '#F5F5F5')
          .borderRadius(60)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.isListening = !this.isListening;
            if (this.isListening) {
              // 开始语音识别
              this.recognizedText = '';
            } else {
              // 停止语音识别
              if (this.recognizedText) {
                // 执行识别的命令
                this.executeCommand(this.recognizedText);
              }
            }
          })

          // 识别文本显示
          if (this.recognizedText) {
            Text(`识别内容: ${this.recognizedText}`)
              .fontSize(14)
              .fontColor('#333333')
              .padding(12)
              .backgroundColor('#F5F5F5')
              .borderRadius(8)
              .width('100%')
          }
        }
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
      .margin({ left: 16, right: 16, top: 16 })

      // 快捷命令
      Column({ space: 12 }) {
        Text('快捷命令')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)

        Grid() {
          ForEach(this.quickCommands, (command: CommandQ) => {
            GridItem() {
              Column({ space: 8 }) {
                Image($r(`app.media.${command.icon}`))
                  .width(32)
                  .height(32)

                Text(command.command)
                  .fontSize(14)
                  .fontColor('#333333')
                  .textAlign(TextAlign.Center)
              }
              .width('100%')
              .height(80)
              .padding(12)
              .backgroundColor('#F5F5F5')
              .borderRadius(8)
              .onClick(() => {
                this.executeCommand(command.command);
              })
            }
          })
        }
        .columnsTemplate('1fr 1fr 1fr')
        .rowsGap(12)
        .columnsGap(12)
        .width('100%')
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
      .margin({ left: 16, right: 16, top: 16 })

      // 命令历史
      Column({ space: 12 }) {
        Text('命令历史')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)

        List({ space: 8 }) {
          ForEach(this.commandHistory, (item: CommandH) => {
            ListItem() {
              Column({ space: 8 }) {
                Row() {
                  Text(item.command)
                    .fontSize(16)
                    .fontColor('#333333')
                    .layoutWeight(1)

                  Text(item.status)
                    .fontSize(14)
                    .fontColor(item.status === '执行成功' ? '#34C759' : '#FF3B30')
                }
                .width('100%')

                Text(item.response)
                  .fontSize(14)
                  .fontColor('#666666')
                  .width('100%')

                Text(item.time)
                  .fontSize(12)
                  .fontColor('#999999')
                  .alignSelf(ItemAlign.End)
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#F5F5F5')
              .borderRadius(8)
            }
          })
        }
        .width('100%')
        .height(200)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
      .margin({ left: 16, right: 16, top: 16, bottom: 16 })
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }

  private executeCommand(command: string) {
    // 模拟执行命令
    const newCommand: CommandH = {
      id: `${Date.now()}`,
      command: command,
      time: new Date().toLocaleTimeString().slice(0, 5),
      status: Math.random() > 0.2 ? '执行成功' : '执行失败',
      response: this.generateResponse(command)
    };
    
    this.commandHistory.unshift(newCommand);
    this.recognizedText = '';
  }

  private generateResponse(command: string): string {
    // 模拟生成响应
    if (command.includes('灯')) {
      return '补光灯已' + (command.includes('打开') ? '开启' : '关闭');
    } else if (command.includes('灌溉')) {
      return '灌溉系统已' + (command.includes('启动') ? '启动' : '停止');
    } else if (command.includes('环境')) {
      return '当前温度26.5℃，湿度65%，光照强度850lux';
    } else {
      return '命令已执行';
    }
  }
}