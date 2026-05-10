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
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#F5F6F8')
        .ignoreLayoutSafeArea([LayoutSafeAreaType.SYSTEM], [LayoutSafeAreaEdge.TOP, LayoutSafeAreaEdge.BOTTOM])

      Column() {
        Blank().layoutWeight(1)

        // Logo
        Stack() {
          Image($r("app.media.logo"))
            .width(80)
            .height(80)
            .objectFit(ImageFit.Contain)
            .alt($r('sys.symbol.leaf_fill'))
        }
        .margin({ bottom: 20 })

        // 文本标题
        Text("禾寻")
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2A725A')
          .margin({ bottom: 10 })

        Text("寻味自然，追寻良田")
          .fontSize(16)
          .fontColor('#666666')
          .margin({ bottom: 40 })

        // 用户名和密码输入框
        Column({ space: 15 }) {
          // 用户名或邮箱
          Row() {
            SymbolGlyph($r('sys.symbol.person'))
              .fontSize(20)
              .fontColor(['#333333'])

            TextInput({ text: this.username, placeholder: '用户名或邮箱' })
              .lightInputStyle()
              .onChange((value: string) => {
                this.username = value;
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
        }
        .width('85%')
        .margin({ bottom: 30 })

        // 登录按钮
        Button(this.isLoading ? '登录中...' : '登 录')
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
            this.loginMsg()
          })

        // 注册和忘记密码
        Row() {
          Text('注册账号')
            .fontColor('#666666')
            .fontSize(14)
            .onClick(() => {
              router.pushUrl({ url: "pages/RegisterPage" }).catch(() => {
                promptAction.showToast({ message: "跳转失败" })
              })
            })

          Text('   |   ')
            .fontColor('#cccccc')
            .fontSize(14)

          Text('忘记密码')
            .fontColor('#666666')
            .fontSize(14)
            .onClick(() => {
              router.pushUrl({ url: "pages/ForgetPasswordPage" }).catch(() => {
                promptAction.showToast({ message: "跳转失败" })
              })
            })
        }
        .width('85%')
        .margin({ top: 20 })
        .justifyContent(FlexAlign.Center)

        Blank().layoutWeight(1)

        // 其他登录方式
        Row() {
          Divider().layoutWeight(1).color('#E0E0E0')
          Text('其他登录方式')
            .fontColor('#999999')
            .fontSize(12)
            .margin({ left: 10, right: 10 })
          Divider().layoutWeight(1).color('#E0E0E0')
        }
        .width('75%')
        .margin({ bottom: 20 })

        // 微信图标 (WeChat)
        Row() {
          Image($r('app.media.wechat'))
            .width(40)
            .height(40)
            .padding(8)
            .backgroundColor(Color.White)
            .borderRadius(20)
            .fillColor('#07C160') // WeChat green
            .border({ width: 1, color: '#E0E0E0' })
        }
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 40 })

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