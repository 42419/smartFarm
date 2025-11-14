import { promptAction, router } from '@kit.ArkUI';
import { UserBean } from '../model/UserBean';
import { BusinessError } from '@kit.BasicServicesKit';
import { CloudDBService } from '../service/CloudDBService2'
import { user } from '../model/user'

@Entry
@Component
struct Index {
  @State username: string = "admin"; //用户名
  @State password: string = "admin"; //用户密码
  @State isSelect: boolean = true
  @State isLoading: boolean = false

  // 页面加载时初始化数据库
  async aboutToAppear() {
    const initSuccess = await CloudDBService.init(getContext(this));
    if (initSuccess) {
      console.log('数据库初始化成功');
    } else {
      console.error('数据库初始化失败');
    }
  }

  async loginMsg() {
    if (this.username != "" && this.password != "") {
      this.isLoading = true;
      try {
        // 根据用户名查询数据库中的用户信息
        const userData = await CloudDBService.queryUser(this.username);

        if (userData != null) {
          // 验证用户输入的密码是否与数据库中的密码匹配
          if (userData.getPassword() === this.password) {
            promptAction.showToast({ message: "登录成功" })
            // 将数据库中的用户信息封装到UserBean对象中
            let userBean: UserBean = new UserBean(
              userData.getUsername() || "",
              userData.getNickname() || "",
              userData.getPassword() || "",
              userData.getEmail() || "",
              userData.getPhone() || "",
              userData.getProfession() || "",
              userData.getFarm() || ""
            );

            if (userBean != null && userBean.username != "") {
              // 将用户信息存储到全局状态中，供其他页面使用
              AppStorage.setOrCreate("user", userBean);
              try {
                await router.replaceUrl({
                  url: "pages/MainPage"
                })
              } catch (error) {
                console.error('页面跳转失败:', error);
                promptAction.showToast({ message: "页面跳转失败" })
              }
            }
          } else {
            promptAction.showToast({ message: "密码错误" })
          }
        } else {
          // 如果数据库中没有该用户，使用默认admin账号验证
          if (this.username === "admin" && this.password === "admin") {
            promptAction.showToast({ message: "登录成功" })
            // 通过用户名密码查询用户信息是否正确，并将结果存入UserBean中
            let userBean: UserBean =
              new UserBean("admin", "星河不入眼", "admin", "18788888888@163.com", "12345678901", "农场主", "星露谷");
            if (userBean != null && userBean.username != "") {
              AppStorage.setOrCreate("user", userBean);
              //获取华为云token信息并存入appStorage
              try {
                await router.replaceUrl({
                  url: "pages/MainPage"
                })
              } catch (error) {
                console.error('页面跳转失败:', error);
                promptAction.showToast({ message: "页面跳转失败" })
              }
            }
          } else {
            promptAction.showToast({ message: "用户不存在" })
          }
        }
      } catch (err) {
        console.error('登录过程中发生错误:', JSON.stringify(err));
        promptAction.showToast({ message: "登录失败，请重试" })
      } finally {
        this.isLoading = false;
      }
    } else {
      promptAction.showToast({ message: "用户名密码不能为空" })
    }
  }

  build() {
    Stack() {
      // 背景图片层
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

        // 登录卡片 - 居中显示
        Column() {
          // 文本标题
          Text("丰年知物")
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ bottom: 5 })

          Text("科技赋能 精准种植")
            .fontSize(20)
            .fontColor('#E0E0E0')
            .margin({ bottom: 40 })

          // 用户名和密码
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

          }
          .margin({ bottom: 30 })

          // 登录按钮
          Button(this.isLoading ? '登录中...' : '登录')
            .type(ButtonType.Normal)
            .width('100%')
            .height(50)
            .borderRadius(25)
            .backgroundColor(this.isLoading ? '#81C784' : '#4CAF50')
            .fontColor(Color.White)
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .shadow({
              radius: 15,
              color: '#334CAF50',
              offsetX: 0,
              offsetY: 5
            })
            .clickEffect({ level: ClickEffectLevel.HEAVY })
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
              this.loginMsg()
            })

          // 注册和忘记密码
          Row() {
            Text('还没有账号？')
              .fontColor('#E0E0E0')
              .fontSize(14)
            Text('立即注册')
              .fontColor('#4CAF50')
              .fontSize(14)
              .fontStyle(FontStyle.Italic)
              .decoration({ type: TextDecorationType.Underline, color: '#4CAF50' })
              .onClick(() => {
                // 跳转到注册页面
                router.pushUrl({
                  url: "pages/RegisterPage"
                }).catch((error: BusinessError) => {
                  console.error('跳转到注册页面失败:', error);
                  promptAction.showToast({ message: "跳转失败" })
                })
              })
            Text('或')
              .fontColor('#E0E0E0')
              .fontSize(14)
              .margin({ left: 2, right: 2 })
            Text('忘记密码')
              .fontColor('#4CAF50')
              .fontSize(14)
              .fontStyle(FontStyle.Italic)
              .decoration({ type: TextDecorationType.Underline, color: '#4CAF50' })
              .onClick(() => {
                // 跳转到忘记密码页面
                router.pushUrl({
                  url: "pages/ForgetPasswordPage"
                }).catch((error: BusinessError) => {
                  console.error('跳转到忘记密码页面失败:', error);
                  promptAction.showToast({ message: "跳转失败" })
                })
              })
          }
          .width('100%')
          .margin({ top: 15 })
          .justifyContent(FlexAlign.Center)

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
                router.pushUrl({
                  url: 'pages/UserAgreementPage'
                }).catch((err: Error) => {
                  console.error('跳转用户协议页面失败:', err.message);
                })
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
                router.pushUrl({
                  url: 'pages/PrivacyPolicyPage'
                }).catch((err: Error) => {
                  console.error('跳转隐私策略页面失败:', err.message);
                })
              })
          }
          .width('100%')
          .margin({ top: 20 })
          .justifyContent(FlexAlign.Start)
        }
        .width('85%')
        .padding({
          top: 40,
          bottom: 40,
          left: 30,
          right: 30
        })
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
function modernRowStyles() {
  .width('100%')
  .height(50)
  .backgroundColor('#F5F8FA')
  .borderRadius(25)
  .padding({ left: 20, right: 20 })
}

// 输入框样式
@Extend(TextInput)
function modernInputStyle() {
  .margin({ left: 15 })
  .placeholderColor('#999999')
  .fontColor('#333333')
  .backgroundColor(Color.Transparent)
  .width('100%')
  .fontSize(16)
}

// Row容器样式
@Styles
function backgroundRowStyles() {
  .width('100%')
  .height(50)
  .backgroundColor('rgba(255, 255, 255, 0.2)')
  .borderRadius(25)
  .padding({ left: 20, right: 20 })
  .border({ width: 1, color: 'rgba(255, 255, 255, 0.3)' })
}

// 背景图输入框样式
@Extend(TextInput)
function backgroundInputStyle() {
  .margin({ left: 15 })
  .placeholderColor('rgba(255, 255, 255, 0.7)')
  .fontColor(Color.White)
  .backgroundColor(Color.Transparent)
  .width('100%')
  .fontSize(16)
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