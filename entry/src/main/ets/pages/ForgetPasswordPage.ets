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
              SymbolGlyph($r('sys.symbol.envelope'))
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
                .backgroundColor(this.isCodeSent ? '#000' : '#4CAF50')
                .borderRadius(20)
                .enabled(!this.isCodeSent)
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
              SymbolGlyph($r('sys.symbol.lock'))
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

// Row容器样式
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

// 输入框样式
@Extend(TextInput)
function frostedInputStyle() {
  .margin({ left: 15 })
  .placeholderColor('rgba(255, 255, 255, 0.7)')
  .fontColor(Color.White)
  .backgroundColor(Color.Transparent)
  .width('100%')
  .fontSize(16)
}