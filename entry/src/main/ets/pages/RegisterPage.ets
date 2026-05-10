import { promptAction, router } from '@kit.ArkUI';
import { UserBean } from '../model/UserBean';
import { BusinessError } from '@kit.BasicServicesKit';
import { CloudDBService } from '../service/CloudDBService2';
import { user } from '../model/user';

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
  @State isLoading: boolean = false;

  // 页面加载时初始化数据库
  async aboutToAppear() {
    const initSuccess = await CloudDBService.init(getContext(this));
    if (initSuccess) {
      console.log('[RegisterPage] 数据库初始化成功');
    } else {
      console.error('[RegisterPage] 数据库初始化失败');
    }
  }

  // 已注册用户数据
  private registeredUsers: UserBean[] = [
    new UserBean("123", "星河不入眼", "123456", "187xxxxxxxx@163.com", "123456789x1", "农民", "星露谷")
  ];

  async register() {
    // 基本输入验证：确保必填字段不为空
    if (this.username === "" || this.password === "" || this.confirmPassword === "") {
      promptAction.showToast({ message: "用户名和密码不能为空" });
      return;
    }

    // 验证两次输入的密码是否一致
    if (this.password !== this.confirmPassword) {
      promptAction.showToast({ message: "两次输入的密码不一致" });
      return;
    }

    // 验证邮箱格式是否正确
    if (this.email === "" || !this.isValidEmail(this.email)) {
      promptAction.showToast({ message: "请输入有效的邮箱地址" });
      return;
    }

    if (!this.isSelect) {
      promptAction.showToast({ message: "请勾选隐私协议" });
      return;
    }

    this.isLoading = true;

    try {
      // 检查用户名是否已存在
      const existingUser = await CloudDBService.queryUser(this.username);
      if (existingUser) {
        promptAction.showToast({ message: "用户名已存在" });
        return;
      }

      // 创建数据库用户对象
      const userData = new user();
      userData.setUsername(this.username);
      userData.setPassword(this.password);
      userData.setNickname(this.nickname);
      userData.setEmail(this.email);
      userData.setPhone(this.phone);
      userData.setProfession(this.profession);
      userData.setFarm(this.farm);

      // 保存到数据库
      const success = await CloudDBService.insertCrop(userData);

      if (success) {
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
      } else {
        promptAction.showToast({ message: "注册失败，请重试" });
      }
    } catch (err) {
      console.error('注册过程中发生错误:', JSON.stringify(err));
      promptAction.showToast({ message: "注册失败，请重试" });
    } finally {
      this.isLoading = false;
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
        Text("用户注册")
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2A725A')
          .margin({ bottom: 10 })

        Text("创建您的智能农场账号")
          .fontSize(16)
          .fontColor('#666666')
          .margin({ bottom: 30 })

        // 注册表单输入框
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

          // 昵称
          Row() {
            SymbolGlyph($r('sys.symbol.person'))
              .fontSize(20)
              .fontColor(['#333333'])

            TextInput({ text: this.nickname, placeholder: '请输入昵称' })
              .lightInputStyle()
              .onChange((value: string) => {
                this.nickname = value;
              })
          }
          .lightRowStyles()
          .alignItems(VerticalAlign.Center)

          // 密码
          Row() {
            SymbolGlyph($r('sys.symbol.lock'))
              .fontSize(20)
              .fontColor(['#333333'])

            TextInput({ text: this.password, placeholder: '请输入密码' })
              .type(InputType.Password)
              .showPasswordIcon(true)
              .lightInputStyle()
              .onChange((value: string) => {
                this.password = value;
              })
          }
          .lightRowStyles()
          .alignItems(VerticalAlign.Center)

          // 确认密码
          Row() {
            SymbolGlyph($r('sys.symbol.lock'))
              .fontSize(20)
              .fontColor(['#333333'])

            TextInput({ text: this.confirmPassword, placeholder: '请再次输入密码' })
              .type(InputType.Password)
              .showPasswordIcon(true)
              .lightInputStyle()
              .onChange((value: string) => {
                this.confirmPassword = value;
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

          // 农场名称
          Row() {
            SymbolGlyph($r('sys.symbol.house'))
              .fontSize(20)
              .fontColor(['#333333'])

            TextInput({ text: this.farm, placeholder: '请输入农场名称' })
              .lightInputStyle()
              .onChange((value: string) => {
                this.farm = value;
              })
          }
          .lightRowStyles()
          .alignItems(VerticalAlign.Center)
        }
        .width('85%')
        .margin({ bottom: 30 })

        // 注册按钮
        Button(this.isLoading ? '注册中...' : '注册')
          .type(ButtonType.Normal)
          .width('85%')
          .height(50)
          .borderRadius(10)
          .backgroundColor(Color.Transparent)
          .border({ width: 1, color: '#2A725A' })
          .fontColor('#2A725A')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .enabled(!this.isLoading)
          .onClick(() => {
            if (!this.isSelect) {
              AlertDialog.show({
                title: '提示',
                message: '请选勾选隐私协议',
                autoCancel: true
              })
              return
            }
            this.register()
          })

        // 返回登录
        Row() {
          Text('已有账号？')
            .fontColor('#666666')
            .fontSize(14)
          Text('立即登录')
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

        // 勾选隐私协议
        Row() {
          Checkbox()
            .width(14)
            .height(14)
            .select(this.isSelect)
            .selectedColor('#2A725A')
            .onChange((value: boolean) => {
              this.isSelect = value
            })
          Text('已阅读并同意 ')
            .fontColor('#999999')
            .fontSize(12)
          Text('用户协议')
            .fontColor('#2A725A')
            .fontSize(12)
            .onClick(() => { router.pushUrl({ url: 'pages/UserAgreementPage' }) })
          Text(' 与 ')
            .fontColor('#999999')
            .fontSize(12)
          Text('隐私策略')
            .fontColor('#2A725A')
            .fontSize(12)
            .onClick(() => { router.pushUrl({ url: 'pages/PrivacyPolicyPage' }) })
        }
        .width('100%')
        .margin({ bottom: 20 })
        .justifyContent(FlexAlign.Center)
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
