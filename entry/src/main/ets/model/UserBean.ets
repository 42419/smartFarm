export class UserBean {
  username?: string = "" // 用户名
  nickname?: string = "" // 姓名(昵称)
  password?: string = "" // 密码
  email?: string = "" // 邮箱
  phone?: string = "" // 电话

  constructor(username: string, nickname: string, password: string, email: string, phone: string) {
    this.username = username
    this.nickname = nickname
    this.password = password
    this.email = email
    this.phone = phone
  }
}