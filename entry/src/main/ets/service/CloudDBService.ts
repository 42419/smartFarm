import { AGConnectCloudDB, CloudDBZoneConfig, CloudDBZone, CloudDBZoneQuery } from '@hw-agconnect/database-ohos';
// @ts-ignore
import schema from '../model/app-schema.json';
import { AGCRoutePolicy } from "@hw-agconnect/core-ohos";
import { sensor_data } from '../model/sensor_data';


export class CloudDBService {
  //必须与AGC控制台指定云数据库的存储区名一致
  private static readonly ZONE_NAME = 'smartFarm';
  private static cloudDB: AGConnectCloudDB;
  private static cloudDBZone: CloudDBZone;
  private static isInit: boolean;

  /**
   * 初始化
   *
   * @param context context
   * @returns 是否初始化成功
   */
  public static async init(context: any): Promise<boolean> {
    if (this.isInit) {
      return;
    }
    try {
      // 初始化并获取AGConnectCloudDB
      this.cloudDB = await AGConnectCloudDB.getInstance({
        context: context, // 在eTS页面中通过全局方法getContext(this)获取当前页面关联的Context
        agcRoutePolicy: AGCRoutePolicy.CHINA, // 数据处理位置，CHINA-中国区，GERMANY-德国，RUSSIA-俄罗斯，SINGAPORE-新加坡
        objectTypeInfo: schema
      });

      // 打开存储区
      await this.openZone(this.ZONE_NAME);

      this.isInit = true;
    } catch (err) {
      console.error(`初始化失败，因为：${JSON.stringify(err)}`)
    }
    return Promise.resolve(this.isInit);
  }

  /**
   * 打开存储区
   *
   * @param zoneName 存储区名称
   * @returns
   */
  private static async openZone(zoneName: string): Promise<void> {
    if (this.cloudDBZone) {
      console.log('zone has been closed.')
      return;
    }
    try {
      const cloudDBZoneConfig = new CloudDBZoneConfig(zoneName);
      this.cloudDBZone = await this.cloudDB.openCloudDBZone(cloudDBZoneConfig);
      console.log('[openZone] open zone success.')
    } catch (e) {
      console.error('[openZone] open zone failed. e:' + e);
      console.error(JSON.stringify(e));
    }
  }

  /**
   * 查询并排序数据
   * * @param queryStr 查询条件，可为空
   * @returns 查询数据结果数组
   */
  public static async queryRecord(queryStr?: string): Promise<Array<sensor_data>> {
    try {
      //按照金牌的个数进行排序
      const query = CloudDBZoneQuery.where(sensor_data).orderByDesc("goldMedal");
      if (queryStr) {
        query.contains('areaName', queryStr);
      }
      const result = await this.cloudDBZone.executeQuery(query);
      return result.getSnapshotObjects();
    } catch (e) {
      console.error('[queryRecord] queryRecord failed. e:' + JSON.stringify(e));
      return [];
    }
  }
}
