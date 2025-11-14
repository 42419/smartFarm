export class CommonConstants {
  static readonly IAM_DOMAIN = 'yunfeiii'; // 华为云账号名
  static readonly IAM_USER = 'znjj'; // IAM 用户名
  static readonly IAM_PASSWORD = 'hw-znjj'; // IAM 密码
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

  // 心知天气 API 配置
  // 注意：真实密钥不建议提交到仓库，建议通过本地注入/环境变量处理
  static SENIVERSE_API_KEY: string = 'Svs60tVVTV8-I_z3H';
  // 支持城市名/拼音/ID，例：kaifeng / beijing / WM3B1R518R80
  static SENIVERSE_LOCATION: string = 'kaifeng';
  // 实时灾害预警（alarms）端点
  static readonly SENIVERSE_WARNING_ENDPOINT: string = 'https://api.seniverse.com/v3/weather/alarms.json';
  // 历史灾害预警端点（如需历史查询可使用并追加时间参数）
  static readonly SENIVERSE_WARNING_HISTORY_ENDPOINT: string = 'https://api.seniverse.com/v3/hyper_data/warning/history.json';
}