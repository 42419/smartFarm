export class CommonConstants {
  static readonly IAM_DOMAIN = 'yunfeiii';      // 华为云账号名
  static readonly IAM_USER = 'znjj';              // IAM 用户名
  static readonly IAM_PASSWORD = 'hw-znjj';    // IAM 密码
  static readonly REGION = "cn-north-4";
  static readonly ENDPOINT = "029617702d.st1.iotda-app.cn-north-4.myhuaweicloud.com";
  static readonly project_id = "e7a2801468bc49a4ae72c59e20a2e6bc"; // 项目ID
  static readonly device_id = "68f0b0a84609c465bf2cd91a_znjj";
  static readonly service_id = "smartFarm";
  static readonly Instance_Id = "dcdd26dd-5107-4335-a8e4-25300b2a7ac7";

  static readonly AUTH_TOKEN = "https://iam.cn-north-4.myhuaweicloud.com/v3/auth/tokens";
  static readonly CONTROL_DEVICE = "https://" + CommonConstants.ENDPOINT +
    "/v5/iot/" + CommonConstants.project_id +
    "/devices/" + CommonConstants.device_id + "/commands";
}