import { promptAction, router } from '@kit.ArkUI';
import { UserBean } from '../model/UserBean';
import { BusinessError } from '@kit.BasicServicesKit';

@Entry
@Component
struct RegisterPage {
  @State username: string = "";
  @State nickname: string = "";
  @State password: string = "";
  @State confirmPassword: string = "";
  @State email: string = "";
  @State phone: string = "";
  @State profession: string = "";
  @State farm: string = "";
  @State isSelect: boolean = false;

  // 模拟已注册用户数据
  private registeredUsers: UserBean[] = [
    new UserBean("123", "星河不入眼", "123456", "187xxxxxxxx@163.com", "123456789x1", "农民", "星露谷")
  ];

  async register() {
    // 验证输入
    if (this.username === "" || this.password === "" || this.confirmPassword === "") {
      promptAction.showToast({ message: "用户名和密码不能为空" });
      return;
    }

    if (this.password !== this.confirmPassword) {
      promptAction.showToast({ message: "两次输入的密码不一致" });
      return;
    }

    if (this.email === "" || !this.isValidEmail(this.email)) {
      promptAction.showToast({ message: "请输入有效的邮箱地址" });
      return;
    }

    if (!this.isSelect) {
      promptAction.showToast({ message: "请勾选隐私协议" });
      return;
    }

    // 检查用户名是否已存在
    const existingUser = this.registeredUsers.find(user => user.username === this.username);
    if (existingUser) {
      promptAction.showToast({ message: "用户名已存在" });
      return;
    }

    // 注册新用户
    const newUser: UserBean = new UserBean(
      this.username,
      this.nickname,
      this.password,
      this.email,
      this.phone,
      this.profession,
      this.farm
    );

    // 模拟保存用户数据
    this.registeredUsers.push(newUser);
    
    promptAction.showToast({ message: "注册成功" });
    
    // 注册成功后跳转到登录页面
    try {
      await router.replaceUrl({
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
        
        // 注册卡片 - 居中显示
        Column() {
          // 文本标题
          Text("用户注册")
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ bottom: 5 })
          
          Text("创建您的智能农场账号")
            .fontSize(18)
            .fontColor('#E0E0E0')
            .margin({ bottom: 30 })
          
          Column({ space: 15 }) {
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

            // 昵称
            Row() {
              SymbolGlyph($r('sys.symbol.lock'))//sys.symbol.person.crop.circle
                .fontSize(24)
                .fontColor([Color.White])

              TextInput({ text: this.nickname, placeholder: '请输入昵称' })
                .frostedInputStyle()
                .onChange((value: string) => {
                  this.nickname = value;
                })
            }
            .frostedRowStyles()
            .alignItems(VerticalAlign.Center)

            // 密码
            Row() {
              SymbolGlyph($r('sys.symbol.lock'))
                .fontSize(24)
                .fontColor([Color.White])

              TextInput({ text: this.password, placeholder: '请输入密码' })
                .type(InputType.Password)
                .showPasswordIcon(false)
                .frostedInputStyle()
                .onChange((value: string) => {
                  this.password = value;
                })
            }
            .frostedRowStyles()
            .alignItems(VerticalAlign.Center)

            // 确认密码
            Row() {
              SymbolGlyph($r('sys.symbol.envelope'))//sys.symbol.lock.shield
                .fontSize(24)
                .fontColor([Color.White])

              TextInput({ text: this.confirmPassword, placeholder: '请再次输入密码' })
                .type(InputType.Password)
                .showPasswordIcon(false)
                .frostedInputStyle()
                .onChange((value: string) => {
                  this.confirmPassword = value;
                })
            }
            .frostedRowStyles()
            .alignItems(VerticalAlign.Center)

            // 农场
            Row() {
              SymbolGlyph($r('sys.symbol.house'))
                .fontSize(24)
                .fontColor([Color.White])

              TextInput({ text: this.farm, placeholder: '请输入农场名称' })
                .frostedInputStyle()
                .onChange((value: string) => {
                  this.farm = value;
                })
            }
            .frostedRowStyles()
            .alignItems(VerticalAlign.Center)
          }
          .margin({ bottom: 30 })

          // 注册按钮
          Button('注册')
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
              this.register();
            })
          
          // 勾选隐私协议
          Row() {
            Checkbox()
              .width(18)
              .height(18)
              .select(this.isSelect)
              .selectedColor('#4CAF50')
              .onChange((value: boolean) => {
                this.isSelect = value
              })
            Text('已阅读并同意')
              .fontColor('#E0E0E0')
              .fontSize(14)
            Text('用户协议')
              .fontColor('#4CAF50')
              .fontSize(14)
              .fontStyle(FontStyle.Italic)
              .decoration({ type: TextDecorationType.Underline, color: '#4CAF50' })
              .onClick(() => {
                // 处理用户协议点击事件
                console.log('用户协议被点击')
              })
            Text('与')
              .fontColor('#E0E0E0')
              .fontSize(14)
            Text('隐私策略')
              .fontColor('#4CAF50')
              .fontSize(14)
              .fontStyle(FontStyle.Italic)
              .decoration({ type: TextDecorationType.Underline, color: '#4CAF50' })
              .onClick(() => {
                // 处理隐私策略点击事件
                console.log('隐私策略被点击')
              })
          }
          .width('100%')
          .margin({ top: 15 })
          .justifyContent(FlexAlign.Start)
          
          // 返回登录
          Row() {
            Text('已有账号？')
              .fontColor('#E0E0E0')
              .fontSize(14)
            Text('立即登录')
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
          .margin({ top: 10 })
          .justifyContent(FlexAlign.Center)
        }
        .width('85%')
        .padding({ top: 30, bottom: 30, left: 25, right: 25 })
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
  .height(45)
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