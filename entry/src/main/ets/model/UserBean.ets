export class UserBean {
  username?: string = "" // 用户名
  nickname?: string = "" // 姓名(昵称)
  password?: string = "" // 密码
  email?: string = "" // 邮箱
  phone?: string = "" // 电话
  profession?: string = "" // 职业
  farm?: string = "" // 农场
  avatar?: string = "" // 头像URI

  constructor(username: string, nickname: string, password: string, email: string, phone: string, profession: string, farm: string) {
    this.username = username
    this.nickname = nickname
    this.password = password
    this.email = email
    this.phone = phone
    this.profession = profession
    this.farm = farm
    this.avatar = ""
  }
}
