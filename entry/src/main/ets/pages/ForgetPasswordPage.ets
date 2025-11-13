import { promptAction, router } from '@kit.ArkUI';
import { UserBean } from '../model/UserBean';
import { BusinessError } from '@kit.BasicServicesKit';

@Entry
@Component
struct ForgetPasswordPage {
  @State email: string = "";
  @State username: string = "";
  @State newPassword: string = "";
  @State confirmPassword: string = "";
  @State verificationCode: string = "";
  @State isCodeSent: boolean = false;
  @State countdown: number = 0;
  private timer: number = -1;

  // 模拟已注册用户数据
  private registeredUsers: UserBean[] = [
    new UserBean("123", "星河不入眼", "123456", "187xxxxxxxx@163.com", "123456789x1", "农民", "星露谷")
  ];

  aboutToDisappear() {
    if (this.timer !== -1) {
      clearInterval(this.timer);
    }
  }

  // 发送验证码
  sendVerificationCode() {
    if (this.email === "" || !this.isValidEmail(this.email)) {
      promptAction.showToast({ message: "请输入有效的邮箱地址" });
      return;
    }

    // 验证邮箱是否已注册
    const user = this.registeredUsers.find(u => u.email === this.email);
    if (!user) {
      promptAction.showToast({ message: "该邮箱未注册" });
      return;
    }

    // 模拟发送验证码
    this.isCodeSent = true;
    this.countdown = 60;
    this.timer = setInterval(() => {
      this.countdown--;
      if (this.countdown <= 0) {
        this.isCodeSent = false;
        clearInterval(this.timer);
        this.timer = -1;
      }
    }, 1000);

    promptAction.showToast({ message: "验证码已发送到您的邮箱" });
  }

  // 重置密码
  resetPassword() {
    if (this.username === "") {
      promptAction.showToast({ message: "请输入用户名" });
      return;
    }

    if (this.email === "" || !this.isValidEmail(this.email)) {
      promptAction.showToast({ message: "请输入有效的邮箱地址" });
      return;
    }

    if (this.verificationCode === "") {
      promptAction.showToast({ message: "请输入验证码" });
      return;
    }

    if (this.newPassword === "" || this.confirmPassword === "") {
      promptAction.showToast({ message: "请输入新密码" });
      return;
    }

    if (this.newPassword !== this.confirmPassword) {
      promptAction.showToast({ message: "两次输入的密码不一致" });
      return;
    }

    // 验证用户名和邮箱是否匹配
    const user = this.registeredUsers.find(u => u.username === this.username && u.email === this.email);
    if (!user) {
      promptAction.showToast({ message: "用户名和邮箱不匹配" });
      return;
    }

    // 模拟验证码验证（实际应用中应该验证真实的验证码）
    if (this.verificationCode !== "123456") {
      promptAction.showToast({ message: "验证码错误" });
      return;
    }

    // 更新密码
    user.password = this.newPassword;
    promptAction.showToast({ message: "密码重置成功" });

    // 跳转回登录页面
    try {
      router.replaceUrl({
        url: "pages/Index"
      });
    } catch (error) {
      console.error('页面跳转失败:', error);
      promptAction.showToast({ message: "页面跳转失败" });
    }
  }

  isValidEmail(email: string): boolean {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
  }

  build() {
    // 最外层布局设置背景图片
    Stack() {
      // 背景图片层 - 铺满整个画面
      Column()
        .width('100%')
        .height('100%')
        .backgroundImage($r("app.media.background"))
        .backgroundImageSize(ImageSize.Cover)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      
      // 半透明遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.3)')
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      
      // 内容层
      Column() {
        Blank()
        
        // 重置密码卡片 - 居中显示
        Column() {
          // 文本标题
          Text("重置密码")
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ bottom: 5 })
          
          Text("通过邮箱验证重置您的密码")
            .fontSize(18)
            .fontColor('#E0E0E0')
            .margin({ bottom: 30 })
          
          Column({ space: 20 }) {
            // 用户名
            Row() {
              SymbolGlyph($r('sys.symbol.person'))
                .fontSize(24)
                .fontColor([Color.White])

              TextInput({ text: this.username, placeholder: '请输入用户名' })
                .frostedInputStyle()
                .onChange((value: string) => {
                  this.username = value;
                })
            }
            .frostedRowStyles()
            .alignItems(VerticalAlign.Center)

            // 邮箱
            Row() {
              SymbolGlyph($r('sys.symbol.envelope'))
                .fontSize(24)
                .fontColor([Color.White])

              TextInput({ text: this.email, placeholder: '请输入注册邮箱' })
                .frostedInputStyle()
                .onChange((value: string) => {
                  this.email = value;
                })
            }
            .frostedRowStyles()
            .alignItems(VerticalAlign.Center)

            // 验证码
            Row() {
              SymbolGlyph($r('sys.symbol.envelope'))//sys.symbol.lock.shield
                .fontSize(24)
                .fontColor([Color.White])

              TextInput({ text: this.verificationCode, placeholder: '请输入验证码' })
                .frostedInputStyle()
                .onChange((value: string) => {
                  this.verificationCode = value;
                })

              Button(this.isCodeSent ? `${this.countdown}s` : '获取')
                .type(ButtonType.Normal)
                .height(40)
                .fontSize(14)
                .fontColor(Color.White)
                .backgroundColor(this.isCodeSent ? '#CCCCCC' : '#4CAF50')
                .borderRadius(20)
                .enabled(!this.isCodeSent)
                // .margin({ left: 10 })
                .position({ top: 4.5, right: -14 })
                .onClick(() => {
                  this.sendVerificationCode();
                })
            }
            .frostedRowStyles()
            .alignItems(VerticalAlign.Center)

            // 新密码
            Row() {
              SymbolGlyph($r('sys.symbol.lock'))
                .fontSize(24)
                .fontColor([Color.White])

              TextInput({ text: this.newPassword, placeholder: '请输入新密码' })
                .type(InputType.Password)
                .showPasswordIcon(false)
                .frostedInputStyle()
                .onChange((value: string) => {
                  this.newPassword = value;
                })
            }
            .frostedRowStyles()
            .alignItems(VerticalAlign.Center)

            // 确认密码
            Row() {
              SymbolGlyph($r('sys.symbol.lock'))//sys.symbol.lock.shield
                .fontSize(24)
                .fontColor([Color.White])

              TextInput({ text: this.confirmPassword, placeholder: '请再次输入新密码' })
                .type(InputType.Password)
                .showPasswordIcon(false)
                .frostedInputStyle()
                .onChange((value: string) => {
                  this.confirmPassword = value;
                })
            }
            .frostedRowStyles()
            .alignItems(VerticalAlign.Center)
          }
          .margin({ bottom: 30 })

          // 重置密码按钮
          Button('重置密码')
            .type(ButtonType.Normal)
            .width('100%')
            .height(50)
            .borderRadius(25)
            .backgroundColor('#4CAF50')
            .fontColor(Color.White)
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .shadow({ 
              radius: 15, 
              color: '#334CAF50', 
              offsetX: 0, 
              offsetY: 5 
            })
            .onClick(() => {
              this.resetPassword();
            })
          
          // 返回登录
          Row() {
            Text('想起密码了？')
              .fontColor('#E0E0E0')
              .fontSize(14)
            Text('返回登录')
              .fontColor('#4CAF50')
              .fontSize(14)
              .fontStyle(FontStyle.Italic)
              .decoration({ type: TextDecorationType.Underline, color: '#4CAF50' })
              .onClick(() => {
                // 返回登录页面
                router.replaceUrl({
                  url: "pages/Index"
                }).catch((error: BusinessError) => {
                  console.error('返回登录页面失败:', error);
                  promptAction.showToast({ message: "跳转失败" })
                })
              })
          }
          .width('100%')
          .margin({ top: 20 })
          .justifyContent(FlexAlign.Center)
        }
        .width('85%')
        .padding({ top: 40, bottom: 40, left: 30, right: 30 })
        .backdropBlur(20)
        .backgroundColor('rgba(255, 255, 255, 0.15)')
        .borderRadius(20)
        .border({ width: 1, color: 'rgba(255, 255, 255, 0.3)' })
        .shadow({ 
          radius: 30, 
          color: '#1A000000', 
          offsetX: 0, 
          offsetY: 15 
        })
        
        Blank()
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}

// 毛玻璃Row容器样式
@Styles
function frostedRowStyles() {
  .width('100%')
  .height(50)
  .backdropBlur(10)
  .backgroundColor('rgba(255, 255, 255, 0.1)')
  .borderRadius(25)
  .padding({ left: 20, right: 20 })
  .border({ width: 1, color: 'rgba(255, 255, 255, 0.2)' })
}

// 毛玻璃输入框样式
@Extend(TextInput)
function frostedInputStyle() {
  .margin({ left: 15 })
  .placeholderColor('rgba(255, 255, 255, 0.7)')
  .fontColor(Color.White)
  .backgroundColor(Color.Transparent)
  .width('100%')
  .fontSize(16)
}