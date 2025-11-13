import router from '@ohos.router';
import { UserBean } from '../model/UserBean';
import { CloudDBService } from '../service/CloudDBService2'

interface ProfileItem {
  title: string;
  value: string;
  icon: Resource;
  field: string;
}

@Entry
@Component
struct UserPage {
  @StorageLink("user")
  user: UserBean = new UserBean("admin", "星河不入眼", "admin", "187xxxxxxxx@163.com", "123456789x1", "农场主", "星露谷");
  
  @State editNickname: string = "";
  @State editEmail: string = "";
  @State editPhone: string = "";
  @State editProfession: string = "";
  @State editFarm: string = "";
  @State isEditing: boolean = false;
  
  @State profileItems: ProfileItem[] = [
    { title: "昵称", value: this.user.nickname || "", icon: $r('app.media.ic_flag'), field: "nickname" },
    { title: "邮箱", value: this.user.email || "", icon: $r('app.media.ic_flag'), field: "email" },
    { title: "手机号", value: this.user.phone || "", icon: $r('app.media.ic_flag'), field: "phone" },
    { title: "职业", value: this.user.profession || "", icon: $r('app.media.ic_flag'), field: "profession" },
    { title: "所属农场", value: this.user.farm || "", icon: $r('app.media.ic_flag'), field: "farm" }
  ];

  aboutToAppear(): void {
    // 获取存储的用户信息
    const storedUser: UserBean = AppStorage.get("user") as UserBean;
    if (storedUser) {
      this.user = storedUser;
      this.editNickname = this.user.nickname || "";
      this.editEmail = this.user.email || "";
      this.editPhone = this.user.phone || "";
      this.editProfession = this.user.profession || "";
      this.editFarm = this.user.farm || "";
      
      this.profileItems = [
        { title: "昵称", value: this.user.nickname || "", icon: $r('app.media.ic_flag'), field: "nickname" },
        { title: "邮箱", value: this.user.email || "", icon: $r('app.media.ic_flag'), field: "email" },
        { title: "手机号", value: this.user.phone || "", icon: $r('app.media.ic_flag'), field: "phone" },
        { title: "职业", value: this.user.profession || "", icon: $r('app.media.ic_flag'), field: "profession" },
        { title: "所属农场", value: this.user.farm || "", icon: $r('app.media.ic_flag'), field: "farm" }
      ];
    }
  }
  
  // 保存用户信息
  saveUserInfo() {
    this.user.nickname = this.editNickname;
    this.user.email = this.editEmail;
    this.user.phone = this.editPhone;
    this.user.profession = this.editProfession;
    this.user.farm = this.editFarm;
    
    // 更新存储的用户信息
    AppStorage.setOrCreate("user", this.user);
    
    // 更新显示的数据
    this.profileItems = [
      { title: "昵称", value: this.user.nickname || "", icon: $r('app.media.ic_flag'), field: "nickname" },
      { title: "邮箱", value: this.user.email || "", icon: $r('app.media.ic_flag'), field: "email" },
      { title: "手机号", value: this.user.phone || "", icon: $r('app.media.ic_flag'), field: "phone" },
      { title: "职业", value: this.user.profession || "", icon: $r('app.media.ic_flag'), field: "profession" },
      { title: "所属农场", value: this.user.farm || "", icon: $r('app.media.ic_flag'), field: "farm" }
    ];
    
    this.isEditing = false;
    
    // 提示保存成功
    console.log('用户信息已保存');
  }
  
  // 获取字段值
  getFieldValue(field: string): string {
    switch (field) {
      case 'nickname':
        return this.editNickname;
      case 'email':
        return this.editEmail;
      case 'phone':
        return this.editPhone;
      case 'profession':
        return this.editProfession;
      case 'farm':
        return this.editFarm;
      default:
        return '';
    }
  }
  
  // 设置字段值
  setFieldValue(field: string, value: string): void {
    switch (field) {
      case 'nickname':
        this.editNickname = value;
        break;
      case 'email':
        this.editEmail = value;
        break;
      case 'phone':
        this.editPhone = value;
        break;
      case 'profession':
        this.editProfession = value;
        break;
      case 'farm':
        this.editFarm = value;
        break;
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Image($r('app.media.left'))
          .width(28)
          .height(20)
          .fillColor(Color.Black)
          .onClick(() => {
            if (this.isEditing) {
              // 如果正在编辑，询问是否放弃修改
              this.isEditing = false;
            } else {
              router.back();
            }
          });
        
        Text(this.isEditing ? '编辑资料' : '个人资料')
          .fontSize(24)
          .fontColor('#333333')//2E7D32
          .fontWeight(FontWeight.Bold)
          .margin({ left: 12 })
        
        Blank()
        
        if (this.isEditing) {
          Row({ space: 12 }) {
            Text('取消')
              .fontSize(16)
              .fontColor('#666666')
              .onClick(() => {
                this.isEditing = false;
                // 恢复原始值
                this.editNickname = this.user.nickname || "";
                this.editEmail = this.user.email || "";
                this.editPhone = this.user.phone || "";
                this.editProfession = this.user.profession || "";
                this.editFarm = this.user.farm || "";
              })
            
            Text('保存')
              .fontSize(16)
              .fontColor('#333333')//4CAF50
              .fontWeight(FontWeight.Medium)
              .onClick(() => {
                this.saveUserInfo();
              })
          }
        } else {
          Text('编辑')
            .fontSize(16)
            .fontColor('#333333')//4CAF50
            .onClick(() => {
              this.isEditing = true;
            })
        }
      }
      .width('90%')
      .height(56)
      .padding({ top: 20, bottom: 10 })

      // 用户头像区域
      Column({ space: 16 }) {
        Stack() {
          Image($r('app.media.my_0'))
            .width(120)
            .height(120)
            .borderRadius(60)
            .shadow({ radius: 10, color: 0x1F000000, offsetX: 0, offsetY: 2 })
          
          if (this.isEditing) {
            Button('更换')
              .fontSize(12)
              .fontColor('#333333')//FFFFFF
              .backgroundColor('#F5F5F5')//4CAF50
              .borderRadius(12)
              .padding({ left: 12, right: 12 })
              .position({ x: 75, y: 75 })
              .onClick(() => {
                console.log('更换头像');
              })
          }
        }
        
        if (this.isEditing) {
          TextInput({ placeholder: '请输入昵称', text: this.editNickname })
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .backgroundColor('#F5F5F5')
            .borderRadius(8)
            .padding({ left: 12, right: 12 })
            .width('80%')
            .onChange((value: string) => {
              this.editNickname = value;
            })
        } else {
          Text(this.user.nickname || "")
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
        }
        
        if (this.isEditing) {
          TextInput({ placeholder: '请输入职业', text: this.editProfession })
            .fontSize(16)
            .fontColor('#666666')
            .backgroundColor('#F5F5F5')
            .borderRadius(8)
            .padding({ left: 12, right: 12 })
            .width('80%')
            .onChange((value: string) => {
              this.editProfession = value;
            })
        } else {
          Text(this.user.profession || "")
            .fontSize(16)
            .fontColor('#666666')
        }
      }
      .width('90%')
      .padding({ top: 20, bottom: 30 })
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })

      // 个人信息列表
      Column({ space: 0 }) {
        ForEach(this.profileItems, (item: ProfileItem, index?: number) => {
          Column() {
            Row() {
              Row({ space: 12 }) {
                Image(item.icon)
                  .width(24)
                  .height(24)
                
                Text(item.title)
                  .fontSize(16)
                  .fontColor('#666666')
                  .width(80)
              }
              
              if (this.isEditing && item.field !== 'nickname' && item.field !== 'profession') {
                TextInput({ placeholder: `请输入${item.title}`, text: this.getFieldValue(item.field) })
                  .fontSize(16)
                  .fontColor('#333333')
                  .fontWeight(FontWeight.Medium)
                  .backgroundColor('#F5F5F5')
                  .borderRadius(8)
                  .padding({ left: 12, right: 12 })
                  .layoutWeight(1)
                  .textAlign(TextAlign.End)
                  .onChange((value: string) => {
                    this.setFieldValue(item.field, value);
                  })
              } else {
                Text(item.value)
                  .fontSize(16)
                  .fontColor('#333333')
                  .fontWeight(FontWeight.Medium)
                  .layoutWeight(1)
                  .textAlign(TextAlign.End)
              }
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: 16, bottom: 16 })
            
            if (index !== undefined && index < this.profileItems.length - 1) {
              Divider()
                .width('100%')
                .height(1)
                .color('#F5F5F5')
                .margin({ left: 56 })
            }
          }
        })
      }
      .width('90%')
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
      .margin({ top: 16 })

      // 其他功能区域
      Column({ space: 0 }) {
        Column() {
          Row() {
            Row({ space: 12 }) {
              Image($r('app.media.notify'))
                .width(24)
                .height(24)
              
              Text('账号与安全')
                .fontSize(16)
                .fontColor('#333333')
                .fontWeight(FontWeight.Medium)
            }
            .layoutWeight(1)
            
            SymbolGlyph($r('sys.symbol.chevron_right'))
              .fontSize(20)
              .fontColor(['#999999'])
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 16, bottom: 16 })
          .onClick(() => {
            console.log('账号与安全');
          })
        }
        
        Divider()
          .width('100%')
          .height(1)
          .color('#F5F5F5')
          .margin({ left: 56 })
        
        Column() {
          Row() {
            Row({ space: 12 }) {
              Image($r('app.media.lock'))
                .width(24)
                .height(24)
              
              Text('隐私设置')
                .fontSize(16)
                .fontColor('#333333')
                .fontWeight(FontWeight.Medium)
            }
            .layoutWeight(1)
            
            SymbolGlyph($r('sys.symbol.chevron_right'))
              .fontSize(20)
              .fontColor(['#999999'])
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 16, bottom: 16 })
          .onClick(() => {
            console.log('隐私设置');
          })
        }
      }
      .width('90%')
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .shadow({ radius: 4, color: 0x0F000000, offsetX: 0, offsetY: 1 })
      .margin({ top: 16 })

      Blank()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}