export class CommonConstants {
  // EMQX MQTT 服务器配置
  static readonly EMQX_HOST = '47.99.60.222';
  static readonly EMQX_PORT = 1883;
  static readonly MQTT_CLIENT_ID = 'smart_farm_arkts_app';

  // MQTT Topic 定义
  static readonly TOPIC_REPORT = 'smart_farm/report';
  static readonly TOPIC_COMMAND = 'smart_farm/command';
  static readonly TOPIC_RESPONSE = 'smart_farm/response';
  static readonly TOPIC_STATUS = 'smart_farm/status';

  // 心知天气 API 配置
  static SENIVERSE_API_KEY: string = 'Svs60tVVTV8-I_z3H';
  static SENIVERSE_LOCATION: string = 'kaifeng';
  static readonly SENIVERSE_WARNING_ENDPOINT: string = 'https://api.seniverse.com/v3/weather/alarms.json';
  static readonly SENIVERSE_WARNING_HISTORY_ENDPOINT: string = 'https://api.seniverse.com/v3/hyper_data/warning/history.json';
}