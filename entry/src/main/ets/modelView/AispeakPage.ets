// entry/src/main/ets/pages/AISpeakPage.ets
import http from '@ohos.net.http';
import router from '@ohos.router';

export interface Message {
  role: 'user' | 'assistant';
  content: string;
}

export interface ChatChoice {
  message?: ChatMessage;
}

export interface ChatMessage {
  content?: string;
}

export interface ChatResponse {
  choices?: ChatChoice[];
}

@Entry
@Component
export struct AISpeakPage {
  @State question: string = '';
  @State messages: Message[] = [];
  @State loading: boolean = false;
  private scroller: Scroller = new Scroller();

  private async sendQuestion(): Promise<void> {
    const q = this.question.trim();
    if (!q) return;

    this.loading = true;
    this.messages.push({ role: 'user', content: q });
    this.question = '';
    this.scrollToBottom();

    const h = http.createHttp();
    try {
      const resp = await h.request(
        'https://api.deepseek.com/v1/chat/completions',
        {
          method: http.RequestMethod.POST,
          header: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer sk-19ea176290e74b8b9412f41298614fdd'
          },
          extraData: {
            model: 'deepseek-chat',
            messages: [{ role: 'user', content: q }],
            stream: false,
            max_tokens: 512,
            temperature: 0.7
          }
        }
      );

      if (resp.responseCode === 200) {
        const result = JSON.parse(resp.result as string) as ChatResponse;
        const ans = result.choices?.[0]?.message?.content ?? '无返回内容';
        this.messages.push({ role: 'assistant', content: ans });
      } else {
        this.messages.push({ role: 'assistant', content: `错误码 ${resp.responseCode}` });
      }
    } catch (err) {
      this.messages.push({ role: 'assistant', content: '网络异常，请稍后再试' });
    } finally {
      this.loading = false;
      h.destroy();
      this.scrollToBottom();
    }
  }

  private scrollToBottom(): void {
    setTimeout((): void => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 200);
  }

  /* ====== 气泡 Builder ====== */
  @Builder
  private messageBubble(msg: Message): void {
    Row() {
      if (msg.role === 'user') Blank().layoutWeight(1);
      Column() {
        Text(msg.content)
          .fontSize(15)
          .padding(12)
          .backgroundColor(msg.role === 'user' ? '#42A5F5' : '#FFFFFF')
          .borderRadius(msg.role === 'user'
            ? { topLeft: 16, topRight: 4, bottomLeft: 16, bottomRight: 16 }
            : { topLeft: 4, topRight: 16, bottomLeft: 16, bottomRight: 16 })
          .fontColor(msg.role === 'user' ? Color.White : '#000000');
      }.alignItems(msg.role === 'user' ? HorizontalAlign.End : HorizontalAlign.Start);
      if (msg.role === 'assistant') Blank().layoutWeight(1);
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 8 });
  }

  /* ====== 顶部栏（无复制按钮） ====== */
  @Builder
  private header(): void {
    Row() {
      // Button() {
      //   Image($r('app.media.ic_back1'))
      //     .width(20)
      //     .height(20)
      //     .fillColor('#666')
      // }
      // .type(ButtonType.Circle)
      // .width(36).height(36)
      // .backgroundColor('#ECEFF1')
      // .onClick(() => {
      //   router.replaceUrl({ url: 'pages/HomePage' });
      // })

      Text('AI 农田顾问')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ left: 12 })

      Blank()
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
          ForEach(this.messages, (msg: Message) => {
            this.messageBubble(msg);
          });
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
      .backgroundColor('#F5F7FA');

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
          .onClick(() => this.sendQuestion());
      }
      .padding(16)
      .backgroundColor(Color.White);
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FA');
  }
}