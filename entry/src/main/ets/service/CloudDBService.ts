import { AGConnectCloudDB, CloudDBZoneConfig, CloudDBZone, CloudDBZoneQuery } from '@hw-agconnect/database-ohos';
// @ts-ignore
import schema from '../model/app-schema.json';
import { AGCRoutePolicy } from "@hw-agconnect/core-ohos";
import { sensor_data } from '../model/sensor_data';
import { user } from '../model/user';

export class CloudDBService {
  // 与AGC控制台云数据库存储区名一致
  private static readonly ZONE_NAME = 'smartFarm';
  private static cloudDB: AGConnectCloudDB;
  private static cloudDBZone: CloudDBZone;
  private static isInit: boolean = false;

  /**
   * 初始化
   * @param context context
   * @returns 是否初始化成功
   */
  public static async init(context: any): Promise<boolean> {
    if (this.isInit) {
      return Promise.resolve(true);
    }
    try {
      // 初始化并获取AGConnectCloudDB
      this.cloudDB = await AGConnectCloudDB.getInstance({
        context: context, // eTS页面通过getContext(this)获取当前页面Context
        agcRoutePolicy: AGCRoutePolicy.CHINA, // 数据处理位置：中国区
        objectTypeInfo: schema
      });
      // 打开存储区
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
   * 查询传感器数据（支持按记录时间模糊查询）
   * @param rec_time 记录时间（可选，为空时查询全部）
   * @returns 传感器数据数组
   */
  public static async queryCrop(rec_time?: string): Promise<Array<sensor_data>> {
    if (!this.isInit || !this.cloudDBZone) {
      console.error('[queryCrop] 请先初始化云数据库');
      return [];
    }
    try {
      // 按记录时间升序排序
      let query = CloudDBZoneQuery.where(sensor_data).orderByAsc("rec_time");
      // 模糊查询记录时间（确保rec_time是字符串类型）
      if (rec_time && typeof rec_time === 'string' && rec_time.trim()) {
        // 修复字段类型不匹配问题，确保参数类型正确
        const searchStr = rec_time.trim();
        query = query.contains('rec_time', searchStr);
      }
      const result = await this.cloudDBZone.executeQuery(query);
      return result.getSnapshotObjects() as Array<sensor_data>;
    } catch (e) {
      console.error('[queryCrop] 查询失败：' + JSON.stringify(e));
      return [];
    }
  }

  /**
   * 插入单条作物数据
   * @param cropData 数据实体
   * @returns 插入是否成功
   */
  public static async insertCrop(cropData: sensor_data): Promise<boolean> {
    if (!this.isInit || !this.cloudDBZone || !cropData?.rec_time) {
      console.error('[insertCrop] 初始化未完成或数据缺失');
      return false;
    }
    try {
      await this.cloudDBZone.executeUpsert(cropData);
      console.log(`[insertCrop] 插入${cropData.rec_time}成功`);
      return true;
    } catch (e) {
      console.error(`[insertCrop] 插入失败：${JSON.stringify(e)}`);
      return false;
    }
  }

  /**
   * 批量插入数据
   * @param cropList 作物数据数组
   * @returns 插入是否成功
   */
  public static async batchInsertCrop(cropList: Array<sensor_data>): Promise<boolean> {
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
   * 根据名称删除数据
   * @param rec_time 名称（主键）
   * @returns 删除是否成功
   */
  public static async deleteCrop(rec_time: string): Promise<boolean> {
    if (!this.isInit || !this.cloudDBZone || !rec_time) {
      console.error('[deleteCrop] 初始化未完成或作物名称为空');
      return false;
    }
    try {
      const query = CloudDBZoneQuery.where(sensor_data).equalTo('rec_time', rec_time);
      const result = await this.cloudDBZone.executeQuery(query);
      const cropList = result.getSnapshotObjects() as Array<sensor_data>;
      if (cropList.length === 0) {
        console.log(`[deleteCrop] 未找到${rec_time}`);
        return false;
      }
      await this.cloudDBZone.executeDelete(cropList);
      console.log(`[deleteCrop] 删除${rec_time}成功`);
      return true;
    } catch (e) {
      console.error(`[deleteCrop] 删除失败：${JSON.stringify(e)}`);
      return false;
    }
  }

  /**
   * 根据用户名查询用户
   * 用于登录验证和用户信息查询
   * @param username 用户名
   * @returns 用户对象或null
   */
  public static async queryUserByUsername(username: string): Promise<user | null> {
    if (!this.isInit || !this.cloudDBZone || !username) {
      console.error('[queryUserByUsername] 初始化未完成或用户名为空');
      return null;
    }
    try {
      // 创建查询条件：按用户名精确匹配
      const query = CloudDBZoneQuery.where(user).equalTo('username', username);
      const result = await this.cloudDBZone.executeQuery(query);
      const userList = result.getSnapshotObjects() as Array<user>;
      // 返回第一个匹配的用户（用户名是唯一的）
      return userList.length > 0 ? userList[0] : null;
    } catch (e) {
      console.error(`[queryUserByUsername] 查询失败：${JSON.stringify(e)}`);
      return null;
    }
  }

  /**
   * 根据邮箱查询用户
   * 用于忘记密码功能验证邮箱是否已注册
   * @param email 邮箱
   * @returns 用户对象或null
   */
  public static async queryUserByEmail(email: string): Promise<user | null> {
    if (!this.isInit || !this.cloudDBZone || !email) {
      console.error('[queryUserByEmail] 初始化未完成或邮箱为空');
      return null;
    }
    try {
      // 创建查询条件：按邮箱精确匹配
      const query = CloudDBZoneQuery.where(user).equalTo('email', email);
      const result = await this.cloudDBZone.executeQuery(query);
      const userList = result.getSnapshotObjects() as Array<user>;
      return userList.length > 0 ? userList[0] : null;
    } catch (e) {
      console.error(`[queryUserByEmail] 查询失败：${JSON.stringify(e)}`);
      return null;
    }
  }

  /**
   * 根据用户名和邮箱查询用户
   * 用于忘记密码功能验证用户名和邮箱是否匹配
   * @param username 用户名
   * @param email 邮箱
   * @returns 用户对象或null
   */
  public static async queryUserByUsernameAndEmail(username: string, email: string): Promise<user | null> {
    if (!this.isInit || !this.cloudDBZone || !username || !email) {
      console.error('[queryUserByUsernameAndEmail] 初始化未完成或参数为空');
      return null;
    }
    try {
      // 创建复合查询条件：同时匹配用户名和邮箱
      const query = CloudDBZoneQuery.where(user)
        .equalTo('username', username)
        .equalTo('email', email);
      const result = await this.cloudDBZone.executeQuery(query);
      const userList = result.getSnapshotObjects() as Array<user>;
      return userList.length > 0 ? userList[0] : null;
    } catch (e) {
      console.error(`[queryUserByUsernameAndEmail] 查询失败：${JSON.stringify(e)}`);
      return null;
    }
  }

  /**
   * 更新用户密码
   * 用于忘记密码功能重置用户密码
   * @param username 用户名
   * @param newPassword 新密码
   * @returns 更新是否成功
   */
  public static async updateUserPassword(username: string, newPassword: string): Promise<boolean> {
    if (!this.isInit || !this.cloudDBZone || !username || !newPassword) {
      console.error('[updateUserPassword] 初始化未完成或参数为空');
      return false;
    }
    try {
      // 先查询用户是否存在
      const userObj = await this.queryUserByUsername(username);
      if (!userObj) {
        console.error('[updateUserPassword] 用户不存在');
        return false;
      }
      
      // 更新密码并保存到数据库
      userObj.setPassword(newPassword);
      await this.cloudDBZone.executeUpsert(userObj);
      console.log(`[updateUserPassword] 更新用户${username}密码成功`);
      return true;
    } catch (e) {
      console.error(`[updateUserPassword] 更新失败：${JSON.stringify(e)}`);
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