import { rcp } from '@kit.RemoteCommunicationKit';
import { promptAction } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { util } from '@kit.ArkTS';
import { Markdown } from '@luvi/lv-markdown-in';

export interface Message {
  role: 'user' | 'assistant';
  content: string;
}

export interface AdditionalMessage {
  role: 'user' | 'assistant';
  content: string;
  content_type: 'text';
}

export interface ChatRequest {
  model: string;
  messages: Message[];
  stream: boolean;
  max_tokens: number;
  temperature: number;
}

export interface ChatChoice {
  delta?: ChatDelta;
  message?: ChatMessage;
}

export interface ChatDelta {
  role?: string;
  content?: string;
}

export interface ChatMessage {
  role?: string;
  content?: string;
}

export interface ChatResponse {
  choices?: ChatChoice[];
}

export interface StreamMessage {
  id: string;
  object: string;
  created: number;
  model: string;
  choices: ChatChoice[];
}

@Observed
export class MessageItem {
  role: 'user' | 'assistant';
  content: string;

  constructor(role: 'user' | 'assistant', content: string) {
    this.role = role;
    this.content = content;
  }
}

interface ChatHistory {
  content: string;
  type: 'user' | 'bot';
}

@Component
export struct AISpeakPage {
  @State question: string = '';
  @State messages: MessageItem[] = [];
  @State loading: boolean = false;
  @State rspData: string = '';
  @State buffer: string = '';
  @State chatHistory: ChatHistory[] = [];
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    // 初始化时滚动到顶部
    setTimeout((): void => {
      this.scroller.scrollEdge(Edge.Top);
    }, 100);
  }

  private async startStreamChat(text: string): Promise<void> {
    const chatRequest: ChatRequest = {
      model: 'glm-4-flash',
      messages: [{ role: 'user', content: text }],
      stream: true,
      max_tokens: 512,
      temperature: 0.7
    };

    const url = 'https://open.bigmodel.cn/api/paas/v4/chat/completions';
    const request = new rcp.Request(url, 'POST', {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer c7320a19e4b14932854d4da693f99b46.gVZZtbtAElmMOgPF'
    }, chatRequest);

    const customHttpEventsHandler: rcp.HttpEventsHandler = {
      onDataReceive: (incomingData: ArrayBuffer) => {
        const textDecoder = util.TextDecoder.create('utf-8');
        const chunk = textDecoder.decodeToString(new Uint8Array(incomingData));

        // 将新数据追加到buffer
        this.buffer += chunk;

        // 按行处理数据
        const lines = this.buffer.split('\n');
        // 保留最后一个可能不完整的行
        this.buffer = lines[lines.length - 1];

        // 处理完整的行
        for (let i = 0; i < lines.length - 1; i++) {
          const line = lines[i].trim();
          if (!line) {
            continue;
          }

          console.info('收到原始数据:', line);

          if (line.startsWith('data: ')) {
            try {
              const jsonStr = line.slice(6).trim();
              if (jsonStr === '[DONE]') {
                console.info('流式响应完成');
                continue;
              }

              const data: ChatResponse = JSON.parse(jsonStr);
              // 处理delta消息
              if (data.choices && data.choices.length > 0) {
                const choice = data.choices[0];
                if (choice.delta && choice.delta.content) {
                  this.rspData += choice.delta.content;
                  // 更新最后一条消息
                  const lastIndex = this.chatHistory.length - 1;
                  if (lastIndex >= 0) {
                    this.chatHistory[lastIndex] = {
                      content: this.rspData,
                      type: 'bot'
                    } as ChatHistory;
                  }
                  console.info('当前累积内容:', this.rspData);
                }
              }
            } catch (e) {
              console.error('解析错误:', e);
            }
          }
        }
        return incomingData.byteLength;
      },
      onDataEnd: () => {
        this.rspData = '';
        console.info('请求结束');
      },
    };

    const tracingConfig: rcp.TracingConfiguration = {
      httpEventsHandler: customHttpEventsHandler
    };

    const session = rcp.createSession({
      requestConfiguration: { tracing: tracingConfig }
    });

    session.fetch(request).then((rep: rcp.Response) => {
      console.info(`请求成功: ${rep}`);
    }).catch((err: BusinessError) => {
      console.error(`请求失败: Code is ${err.code}, message is ${JSON.stringify(err)}`);
      // 更新错误信息
      const lastIndex = this.chatHistory.length - 1;
      if (lastIndex >= 0) {
        this.chatHistory[lastIndex] = {
          content: `请求失败: ${err.code}`,
          type: 'bot'
        } as ChatHistory;
      }
    });
  }

  private async sendQuestion(): Promise<void> {
    const q = this.question.trim();
    if (!q || this.loading) {
      return;
    }

    this.loading = true;

    // 添加用户消息到历史记录
    this.chatHistory.push({ content: q, type: 'user' });

    // 添加AI消息占位符
    this.chatHistory.push({ content: '思考中...', type: 'bot' });

    this.question = '';
    this.scrollToBottom();

    try {
      // 重置响应数据
      this.rspData = '';
      this.buffer = '';

      // 开始流式聊天
      await this.startStreamChat(q);
    } catch (err) {
      console.error('发送消息失败:', err);
      // 更新错误信息
      const lastIndex = this.chatHistory.length - 1;
      if (lastIndex >= 0) {
        this.chatHistory[lastIndex] = {
          content: '网络异常，请稍后再试',
          type: 'bot'
        } as ChatHistory;
      }
    } finally {
      this.loading = false;
      this.scrollToBottom();
    }
  }

  private scrollToBottom(): void {
    setTimeout((): void => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 100);
  }

  /* ====== 气泡 Builder ====== */
  @Builder
  private messageBubble(item: ChatHistory, index: number): void {
    Row() {
      if (item.type === 'user') {
        Blank().layoutWeight(1);
        Column() {
          Text(item.content)
            .fontSize(15)
            .padding(12)
            .backgroundColor('#42A5F5')
            .borderRadius({
              topLeft: 16,
              topRight: 4,
              bottomLeft: 16,
              bottomRight: 16
            })
            .fontColor(Color.White);
        }
        .alignItems(HorizontalAlign.End);
      } else {
        Column() {
          if (item.content && item.content.length > 0) {
            Markdown({ text: item.content })
              .width('100%')
          }
        }
        .padding(12)
        .backgroundColor('#FFFFFF')
        .border({ width: 1, color: '#E0E0E0' })
        .borderRadius(8)
        .alignItems(HorizontalAlign.Start);

        Blank().layoutWeight(1);
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 8 });
  }

  /* ====== 顶部栏 ====== */
  @Builder
  private header(): void {
    Row() {
      Text('AI 农田顾问')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ left: 12 });
      Blank();
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White);
  }

  /* ====== UI ====== */
  build() {
    Column() {
      this.header();

      Scroll(this.scroller) {
        Column({ space: 8 }) {
          if (this.chatHistory.length === 0) {
            Column({ space: 16 }) {
              Image($r('app.media.AI_fill'))
                .width(80)
                .height(80)
                .fillColor('#42A5F5')
                .opacity(0.8);

              Text('AI 农田顾问')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333');

              Text('我是您的智能农业助手，可以为您提供:')
                .fontSize(16)
                .fontColor('#666666')
                .textAlign(TextAlign.Center);

              Column({ space: 12 }) {
                Row() {
                  Text('🌱 作物种植建议')
                    .fontSize(14)
                    .fontColor('#555555')
                }
                .padding({
                  left: 12,
                  right: 12,
                  top: 8,
                  bottom: 8
                })
                .backgroundColor(Color.White)
                .border({ width: 1, color: '#E0E0E0' })
                .borderRadius(8)
                .justifyContent(FlexAlign.Start)
                .onClick(() => {
                  this.question = '作物种植建议';
                  this.sendQuestion();
                });

                Row() {
                  Text('🌦️ 天气影响分析')
                    .fontSize(14)
                    .fontColor('#555555')
                }
                .padding({
                  left: 12,
                  right: 12,
                  top: 8,
                  bottom: 8
                })
                .backgroundColor(Color.White)
                .border({ width: 1, color: '#E0E0E0' })
                .borderRadius(8)
                .justifyContent(FlexAlign.Start)
                .onClick(() => {
                  this.question = '天气影响分析';
                  this.sendQuestion();
                });

                Row() {
                  Text('🚨 病虫害防治')
                    .fontSize(14)
                    .fontColor('#555555')
                }
                .padding({
                  left: 12,
                  right: 12,
                  top: 8,
                  bottom: 8
                })
                .backgroundColor(Color.White)
                .border({ width: 1, color: '#E0E0E0' })
                .borderRadius(8)
                .justifyContent(FlexAlign.Start)
                .onClick(() => {
                  this.question = '病虫害防治';
                  this.sendQuestion();
                });

                Row() {
                  Text('💡 智能农场管理')
                    .fontSize(14)
                    .fontColor('#555555')
                }
                .padding({
                  left: 12,
                  right: 12,
                  top: 8,
                  bottom: 8
                })
                .backgroundColor(Color.White)
                .border({ width: 1, color: '#E0E0E0' })
                .borderRadius(8)
                .justifyContent(FlexAlign.Start)
                .onClick(() => {
                  this.question = '智能农场管理';
                  this.sendQuestion();
                });
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start);

              Text('请在下方输入您的农业问题')
                .fontSize(14)
                .fontColor('#999999')
                .margin({ top: 20 });
            }
            .width('100%')
            .padding(24)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .layoutWeight(1);
          } else {
            ForEach(this.chatHistory, (item: ChatHistory, index: number) => {
              this.messageBubble(item, index);
            });
          }

          if (this.loading) {
            Row() {
              LoadingProgress().color('#42A5F5').width(24).height(24);
              Text('思考中…').fontSize(14).fontColor('#666').margin({ left: 8 });
            }.padding({ left: 16, bottom: 12 });
          }
        }
        .padding({ top: 12, bottom: 12 });
      }
      .layoutWeight(1)
      .backgroundColor(Color.White);

      Row({ space: 8 }) {
        TextInput({ placeholder: '输入农业问题…', text: $$this.question })
          .layoutWeight(1)
          .height(44)
          .borderRadius(22)
          .padding({ left: 16, right: 16 })
          .backgroundColor('#ECEFF1')
          .onSubmit(() => this.sendQuestion());

        Button('发送')
          .width(72)
          .height(44)
          .borderRadius(22)
          .backgroundColor('#42A5F5')
          .clickEffect({ level: ClickEffectLevel.HEAVY })
          .onClick(() => this.sendQuestion());
      }
      .padding(16)
      .backgroundColor(Color.White);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White);
  }
}