import { promptAction, router } from '@kit.ArkUI';
import { UserBean } from '../model/UserBean';
import { BusinessError } from '@kit.BasicServicesKit';
import { CloudDBService } from '../service/CloudDBService';
import { user } from '../model/user';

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
  @State isInitialized: boolean = false;
  private timer: number = -1;

  async aboutToAppear() {
    // 页面加载时初始化云数据库，确保后续数据库操作可用
    const success = await CloudDBService.init(getContext(this));
    this.isInitialized = success;
    if (!success) {
      promptAction.showToast({ message: "数据库初始化失败" });
    }
  }

  aboutToDisappear() {
    if (this.timer !== -1) {
      clearInterval(this.timer);
    }
  }

  // 发送验证码功能
  async sendVerificationCode() {
    // 检查数据库是否已初始化
    if (!this.isInitialized) {
      promptAction.showToast({ message: "数据库未初始化" });
      return;
    }

    // 验证邮箱格式
    if (this.email === "" || !this.isValidEmail(this.email)) {
      promptAction.showToast({ message: "请输入有效的邮箱地址" });
      return;
    }

    try {
      // 查询数据库验证邮箱是否已注册
      const user = await CloudDBService.queryUserByEmail(this.email);
      if (!user) {
        promptAction.showToast({ message: "该邮箱未注册" });
        return;
      }

      // 启动60秒倒计时，防止频繁发送验证码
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
    } catch (error) {
      console.error('发送验证码失败:', error);
      promptAction.showToast({ message: "发送验证码失败" });
    }
  }

  // 重置密码功能
  async resetPassword() {
    // 检查数据库是否已初始化
    if (!this.isInitialized) {
      promptAction.showToast({ message: "数据库未初始化" });
      return;
    }

    // 表单验证：检查所有必填字段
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

    // 验证两次输入的密码是否一致
    if (this.newPassword !== this.confirmPassword) {
      promptAction.showToast({ message: "两次输入的密码不一致" });
      return;
    }

    try {
      // 验证用户名和邮箱是否匹配，确保是本人操作
      const user = await CloudDBService.queryUserByUsernameAndEmail(this.username, this.email);
      if (!user) {
        promptAction.showToast({ message: "用户名和邮箱不匹配" });
        return;
      }

      // 模拟验证码验证（实际应用中应该验证真实的验证码）
      if (this.verificationCode !== "123456") {
        promptAction.showToast({ message: "验证码错误" });
        return;
      }

      // 调用数据库服务更新用户密码
      const success = await CloudDBService.updateUserPassword(this.username, this.newPassword);
      if (success) {
        promptAction.showToast({ message: "密码重置成功" });

        // 密码重置成功后跳转回登录页面
        try {
          router.replaceUrl({
            url: "pages/Index"
          });
        } catch (error) {
          console.error('页面跳转失败:', error);
          promptAction.showToast({ message: "页面跳转失败" });
        }
      } else {
        promptAction.showToast({ message: "密码重置失败" });
      }
    } catch (error) {
      console.error('重置密码失败:', error);
      promptAction.showToast({ message: "重置密码失败" });
    }
  }

  isValidEmail(email: string): boolean {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#F5F6F8')
        .ignoreLayoutSafeArea([LayoutSafeAreaType.SYSTEM], [LayoutSafeAreaEdge.TOP, LayoutSafeAreaEdge.BOTTOM])

      Column() {
        Blank().layoutWeight(1)

        // 标题
        Text("重置密码")
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2A725A')
          .margin({ bottom: 10 })

        Text("通过邮箱验证重置您的密码")
          .fontSize(16)
          .fontColor('#666666')
          .margin({ bottom: 30 })

        // 表单输入框
        Column({ space: 15 }) {
          // 用户名
          Row() {
            SymbolGlyph($r('sys.symbol.person'))
              .fontSize(20)
              .fontColor(['#333333'])

            TextInput({ text: this.username, placeholder: '请输入用户名' })
              .lightInputStyle()
              .onChange((value: string) => {
                this.username = value;
              })
          }
          .lightRowStyles()
          .alignItems(VerticalAlign.Center)

          // 邮箱
          Row() {
            SymbolGlyph($r('sys.symbol.envelope'))
              .fontSize(20)
              .fontColor(['#333333'])

            TextInput({ text: this.email, placeholder: '请输入注册邮箱' })
              .lightInputStyle()
              .onChange((value: string) => {
                this.email = value;
              })
          }
          .lightRowStyles()
          .alignItems(VerticalAlign.Center)

          // 验证码
          Row() {
            SymbolGlyph($r('sys.symbol.envelope'))
              .fontSize(20)
              .fontColor(['#333333'])

            TextInput({ text: this.verificationCode, placeholder: '请输入验证码' })
              .lightInputStyle()
              .onChange((value: string) => {
                this.verificationCode = value;
              })

            Button(this.isCodeSent ? `${this.countdown}s` : '获取')
              .type(ButtonType.Normal)
              .height(36)
              .fontSize(13)
              .fontColor(Color.White)
              .backgroundColor(this.isCodeSent ? '#999999' : '#2A725A')
              .borderRadius(18)
              .enabled(!this.isCodeSent)
              .position({ top: 9.5, right: 5 })
              .onClick(() => {
                this.sendVerificationCode();
              })
          }
          .lightRowStyles()
          .alignItems(VerticalAlign.Center)

          // 新密码
          Row() {
            SymbolGlyph($r('sys.symbol.lock'))
              .fontSize(20)
              .fontColor(['#333333'])

            TextInput({ text: this.newPassword, placeholder: '请输入新密码' })
              .type(InputType.Password)
              .showPasswordIcon(true)
              .lightInputStyle()
              .onChange((value: string) => {
                this.newPassword = value;
              })
          }
          .lightRowStyles()
          .alignItems(VerticalAlign.Center)

          // 确认密码
          Row() {
            SymbolGlyph($r('sys.symbol.lock'))
              .fontSize(20)
              .fontColor(['#333333'])

            TextInput({ text: this.confirmPassword, placeholder: '请再次输入新密码' })
              .type(InputType.Password)
              .showPasswordIcon(true)
              .lightInputStyle()
              .onChange((value: string) => {
                this.confirmPassword = value;
              })
          }
          .lightRowStyles()
          .alignItems(VerticalAlign.Center)
        }
        .width('85%')
        .margin({ bottom: 30 })

        // 重置密码按钮
        Button('重置密码')
          .type(ButtonType.Normal)
          .width('85%')
          .height(50)
          .borderRadius(10)
          .backgroundColor(Color.Transparent)
          .border({ width: 1, color: '#2A725A' })
          .fontColor('#2A725A')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .onClick(() => {
            this.resetPassword();
          })

        // 返回登录
        Row() {
          Text('想起密码了？')
            .fontColor('#666666')
            .fontSize(14)
          Text('返回登录')
            .fontColor('#2A725A')
            .fontSize(14)
            .onClick(() => {
              router.replaceUrl({
                url: "pages/Index"
              }).catch((error: BusinessError) => {
                console.error('返回登录页面失败:', error);
                promptAction.showToast({ message: "跳转失败" })
              })
            })
        }
        .width('85%')
        .margin({ top: 20 })
        .justifyContent(FlexAlign.Center)

        Blank().layoutWeight(1)
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}

// 白色输入框容器样式
@Styles
function lightRowStyles() {
  .width('100%')
  .height(55)
  .backgroundColor(Color.White)
  .borderRadius(10)
  .padding({ left: 15, right: 15 })
  .border({ width: 1, color: '#E5E5E5' })
}

// 浅色主题输入框样式
@Extend(TextInput)
function lightInputStyle() {
  .margin({ left: 10 })
  .placeholderColor('#999999')
  .fontColor('#333333')
  .backgroundColor(Color.Transparent)
  .layoutWeight(1)
  .fontSize(16)
  .padding({ left: 0 })
}
