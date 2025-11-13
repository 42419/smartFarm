import { AGConnectCloudDB, CloudDBZoneConfig, CloudDBZone, CloudDBZoneQuery } from '@hw-agconnect/database-ohos';
// @ts-ignore
import schema from '../model/app-schema.json';
import { AGCRoutePolicy } from "@hw-agconnect/core-ohos";
import { crop } from '../model/crop';

export class CloudDBService {
  // 与AGC控制台云数据库存储区名一致
  private static readonly ZONE_NAME = 'smartFarm';
  private static cloudDB: AGConnectCloudDB;
  private static cloudDBZone: CloudDBZone;
  private static isInit: boolean = false;

  /**
   * 初始化云数据库连接
   * 该方法负责建立与华为云数据库的连接，并打开指定的存储区
   * @param context 应用上下文，用于初始化云数据库
   * @returns 返回初始化是否成功
   */
  public static async init(context: any): Promise<boolean> {
    // 避免重复初始化
    if (this.isInit) {
      return Promise.resolve(true);
    }
    try {
      // 初始化并获取AGConnectCloudDB实例
      this.cloudDB = await AGConnectCloudDB.getInstance({
        context: context, // eTS页面通过getContext(this)获取当前页面Context
        agcRoutePolicy: AGCRoutePolicy.CHINA, // 数据处理位置：中国区
        objectTypeInfo: schema // 数据库模式定义
      });
      // 打开存储区以进行数据操作
      await this.openZone(this.ZONE_NAME);
      this.isInit = true;
      return Promise.resolve(true);
    } catch (err) {
      console.error(`初始化失败，原因：${JSON.stringify(err)}`);
      return Promise.resolve(false);
    }
  }

  /**
   * 打开存储区
   * @param zoneName 存储区名称
   */
  private static async openZone(zoneName: string): Promise<void> {
    if (this.cloudDBZone) {
      console.log('存储区已打开，无需重复操作');
      return;
    }
    try {
      const cloudDBZoneConfig = new CloudDBZoneConfig(zoneName);
      this.cloudDBZone = await this.cloudDB.openCloudDBZone(cloudDBZoneConfig);
      console.log('[openZone] 存储区打开成功');
    } catch (e) {
      console.error('[openZone] 存储区打开失败：' + JSON.stringify(e));
    }
  }

  /**
   * 查询作物数据（支持按作物名称模糊查询）
   * @param cropName 作物名称（可选，为空时查询全部）
   * @returns 作物数据数组
   */
  public static async queryCrop(cropName?: string): Promise<Array<crop>> {
    if (!this.isInit || !this.cloudDBZone) {
      console.error('[queryCrop] 请先初始化云数据库');
      return [];
    }
    try {
      // 按作物名称升序排序（匹配schema索引配置）
      let query = CloudDBZoneQuery.where(crop).orderByAsc("cropName");
      // 模糊查询作物名称
      if (cropName) {
        query = query.contains('cropName', cropName);
      }
      const result = await this.cloudDBZone.executeQuery(query);
      return result.getSnapshotObjects() as Array<crop>;
    } catch (e) {
      console.error('[queryCrop] 查询失败：' + JSON.stringify(e));
      return [];
    }
  }

  /**
   * 插入单条作物数据
   * @param cropData 作物数据实体
   * @returns 插入是否成功
   */
  public static async insertCrop(cropData: crop): Promise<boolean> {
    if (!this.isInit || !this.cloudDBZone || !cropData?.cropName) {
      console.error('[insertCrop] 初始化未完成或数据缺失');
      return false;
    }
    try {
      await this.cloudDBZone.executeUpsert(cropData);
      console.log(`[insertCrop] 插入作物${cropData.cropName}成功`);
      return true;
    } catch (e) {
      console.error(`[insertCrop] 插入失败：${JSON.stringify(e)}`);
      return false;
    }
  }

  /**
   * 批量插入作物数据
   * @param cropList 作物数据数组
   * @returns 插入是否成功
   */
  public static async batchInsertCrop(cropList: Array<crop>): Promise<boolean> {
    if (!this.isInit || !this.cloudDBZone || cropList.length === 0) {
      console.error('[batchInsertCrop] 初始化未完成或数据为空');
      return false;
    }
    try {
      await this.cloudDBZone.executeUpsert(cropList);
      console.log(`[batchInsertCrop] 批量插入${cropList.length}条数据成功`);
      return true;
    } catch (e) {
      console.error(`[batchInsertCrop] 批量插入失败：${JSON.stringify(e)}`);
      return false;
    }
  }

  /**
   * 根据作物名称删除数据
   * @param cropName 作物名称（主键）
   * @returns 删除是否成功
   */
  public static async deleteCrop(cropName: string): Promise<boolean> {
    if (!this.isInit || !this.cloudDBZone || !cropName) {
      console.error('[deleteCrop] 初始化未完成或作物名称为空');
      return false;
    }
    try {
      const query = CloudDBZoneQuery.where(crop).equalTo('cropName', cropName);
      const result = await this.cloudDBZone.executeQuery(query);
      const cropList = result.getSnapshotObjects() as Array<crop>;
      if (cropList.length === 0) {
        console.log(`[deleteCrop] 未找到作物${cropName}`);
        return false;
      }
      await this.cloudDBZone.executeDelete(cropList);
      console.log(`[deleteCrop] 删除作物${cropName}成功`);
      return true;
    } catch (e) {
      console.error(`[deleteCrop] 删除失败：${JSON.stringify(e)}`);
      return false;
    }
  }

  /**
   * 更新作物数据（若不存在则插入）
   * @param cropData 作物数据实体
   * @returns 更新是否成功
   */
  public static async updateCrop(cropData: crop): Promise<boolean> {
    if (!this.isInit || !this.cloudDBZone || !cropData?.cropName) {
      console.error('[updateCrop] 初始化未完成或数据缺失');
      return false;
    }
    try {
      await this.cloudDBZone.executeUpsert(cropData);
      console.log(`[updateCrop] 更新作物${cropData.cropName}成功`);
      return true;
    } catch (e) {
      console.error(`[updateCrop] 更新失败：${JSON.stringify(e)}`);
      return false;
    }
  }

  /**
   * 关闭存储区
   */
  public static async closeZone(): Promise<void> {
    if (this.cloudDBZone) {
      try {
        await this.cloudDB.closeCloudDBZone(this.cloudDBZone);
        this.cloudDBZone = undefined;
        console.log('[closeZone] 存储区关闭成功');
      } catch (e) {
        console.error('[closeZone] 存储区关闭失败：' + JSON.stringify(e));
      }
    }
  }
}