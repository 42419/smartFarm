import { SmartFarm } from './SmartFarm';

export interface CropItem {
  id: string;
  name: string;
  health: string;
  icon: Resource;
  bgColor: ResourceColor;
  category: string;
  growthStage: string;
  plantedDate: string;
  expectedHarvest: string;
  description: string;
}

export interface CropFilter {
  health?: string;
  category?: string;
  growthStage?: string;
}

// 作物数据管理类
export class CropDataService {
  private static instance: CropDataService;
  private cropItems: Array<CropItem> = [];

  private constructor() {
    this.initializeCropData();
  }

  static getInstance(): CropDataService {
    if (!CropDataService.instance) {
      CropDataService.instance = new CropDataService();
    }
    return CropDataService.instance;
  }

  // 初始化作物数据
  private initializeCropData(): void {
    this.cropItems = [
      {
        id: 'cucumber_001',
        name: '黄瓜',
        health: '良好',
        icon: $r('app.media.l_cucumber'),
        bgColor: '#FFF3E0',
        category: '瓜类',
        growthStage: '开花期',
        plantedDate: '2024-10-15',
        expectedHarvest: '2024-11-20',
        description: '优质黄瓜品种，生长旺盛'
      },
      {
        id: 'tomato_001',
        name: '西红柿',
        health: '优秀',
        icon: $r('app.media.l_tomato'),
        bgColor: '#E8F5E9',
        category: '茄果类',
        growthStage: '结果期',
        plantedDate: '2024-09-20',
        expectedHarvest: '2024-12-15',
        description: '大红袍西红柿，口感甜美'
      },
      {
        id: 'eggplant_001',
        name: '茄子',
        health: '良好',
        icon: $r('app.media.l_eggplant'),
        bgColor: '#FFF3E0',
        category: '茄果类',
        growthStage: '生长期',
        plantedDate: '2024-10-01',
        expectedHarvest: '2024-11-25',
        description: '长茄子品种，产量稳定'
      },
      {
        id: 'beans_001',
        name: '豆角',
        health: '优秀',
        icon: $r('app.media.l_beans'),
        bgColor: '#E8F5E9',
        category: '豆类',
        growthStage: '结荚期',
        plantedDate: '2024-09-25',
        expectedHarvest: '2024-11-10',
        description: '优质豆角，鲜嫩可口'
      },
      {
        id: 'pepper_001',
        name: '辣椒',
        health: '良好',
        icon: $r('app.media.l_pepper'),
        bgColor: '#FFF3E0',
        category: '茄果类',
        growthStage: '开花期',
        plantedDate: '2024-10-05',
        expectedHarvest: '2024-11-30',
        description: '朝天椒品种，辣度适中'
      },
      {
        id: 'zucchini_001',
        name: '西葫芦',
        health: '良好',
        icon: $r('app.media.l_zucchini'),
        bgColor: '#FFF3E0',
        category: '瓜类',
        growthStage: '生长期',
        plantedDate: '2024-10-10',
        expectedHarvest: '2024-11-15',
        description: '金丝瓜西葫芦，营养丰富'
      },
      {
        id: 'towelgourd_001',
        name: '丝瓜',
        health: '优秀',
        icon: $r('app.media.l_towelgourd'),
        bgColor: '#E8F5E9',
        category: '瓜类',
        growthStage: '结果期',
        plantedDate: '2024-09-15',
        expectedHarvest: '2024-12-01',
        description: '白皮丝瓜，纤维细腻'
      },
      {
        id: 'spinach_001',
        name: '菠菜',
        health: '良好',
        icon: $r('app.media.l_spinach'),
        bgColor: '#FFF3E0',
        category: '叶菜类',
        growthStage: '生长期',
        plantedDate: '2024-10-20',
        expectedHarvest: '2024-11-05',
        description: '大叶菠菜，富含铁元素'
      },
      {
        id: 'celery_001',
        name: '芹菜',
        health: '优秀',
        icon: $r('app.media.l_celery'),
        bgColor: '#E8F5E9',
        category: '叶菜类',
        growthStage: '成熟期',
        plantedDate: '2024-09-10',
        expectedHarvest: '2024-11-08',
        description: '西芹品种，香味浓郁'
      }
    ];
  }

  // 获取所有作物数据
  getAllCrops(): Array<CropItem> {
    const result = new Array<CropItem>();
    this.cropItems.forEach(crop => {
      result.push(crop);
    });
    return result;
  }

  // 根据ID获取单个作物
  getCropById(id: string): CropItem | null {
    return this.cropItems.find(crop => crop.id === id) || null;
  }

  // 根据筛选条件获取作物列表
  getCropsByFilter(filter: CropFilter): Array<CropItem> {
    let filteredCrops = new Array<CropItem>();
    this.cropItems.forEach(crop => {
      filteredCrops.push(crop);
    });

    if (filter.health) {
      const temp = new Array<CropItem>();
      filteredCrops.forEach(crop => {
        if (crop.health === filter.health) {
          temp.push(crop);
        }
      });
      filteredCrops = temp;
    }

    if (filter.category) {
      const temp = new Array<CropItem>();
      filteredCrops.forEach(crop => {
        if (crop.category === filter.category) {
          temp.push(crop);
        }
      });
      filteredCrops = temp;
    }

    if (filter.growthStage) {
      const temp = new Array<CropItem>();
      filteredCrops.forEach(crop => {
        if (crop.growthStage === filter.growthStage) {
          temp.push(crop);
        }
      });
      filteredCrops = temp;
    }

    return filteredCrops;
  }

  // 获取健康状态统计
  getHealthStats(): Map<string, number> {
    const stats = new Map<string, number>();
    stats.set('优秀', 0);
    stats.set('良好', 0);
    stats.set('差', 0);

    this.cropItems.forEach(crop => {
      const currentCount = stats.get(crop.health) || 0;
      stats.set(crop.health, currentCount + 1);
    });
    return stats;
  }

  // 获取分类统计
  getCategoryStats(): Map<string, number> {
    const stats = new Map<string, number>();
    this.cropItems.forEach(crop => {
      const currentCount = stats.get(crop.category) || 0;
      stats.set(crop.category, currentCount + 1);
    });
    return stats;
  }

  // 添加新作物
  addCrop(crop: CropItem): CropItem {
    const newCrop: CropItem = {
      id: crop.id,
      name: crop.name,
      health: crop.health,
      icon: crop.icon,
      bgColor: crop.bgColor,
      category: crop.category,
      growthStage: crop.growthStage,
      plantedDate: crop.plantedDate,
      expectedHarvest: crop.expectedHarvest,
      description: crop.description
    };
    newCrop.id = `${crop.name.toLowerCase()}_${Date.now()}`;
    this.cropItems.push(newCrop);
    return newCrop;
  }

  // 更新作物信息
  updateCrop(id: string, updates: CropItem): boolean {
    const index = this.cropItems.findIndex(crop => crop.id === id);
    if (index !== -1) {
      const existingCrop = this.cropItems[index];
      this.cropItems[index] = {
        id: updates.id || existingCrop.id,
        name: updates.name || existingCrop.name,
        health: updates.health || existingCrop.health,
        icon: updates.icon || existingCrop.icon,
        bgColor: updates.bgColor || existingCrop.bgColor,
        category: updates.category || existingCrop.category,
        growthStage: updates.growthStage || existingCrop.growthStage,
        plantedDate: updates.plantedDate || existingCrop.plantedDate,
        expectedHarvest: updates.expectedHarvest || existingCrop.expectedHarvest,
        description: updates.description || existingCrop.description
      };
      return true;
    }
    return false;
  }

  // 删除作物
  deleteCrop(id: string): boolean {
    const index = this.cropItems.findIndex(crop => crop.id === id);
    if (index !== -1) {
      this.cropItems.splice(index, 1);
      return true;
    }
    return false;
  }

  // 获取即将收获的作物
  getCropsNearHarvest(days: number = 7): Array<CropItem> {
    const now = new Date();
    const futureDate = new Date(now.getTime() + days * 24 * 60 * 60 * 1000);

    return this.cropItems.filter(crop => {
      const harvestDate = new Date(crop.expectedHarvest);
      return harvestDate >= now && harvestDate <= futureDate;
    });
  }

  // 获取需要关注的作物（健康状态为差的）
  getCropsNeedingAttention(): Array<CropItem> {
    return this.cropItems.filter(crop => crop.health === '差');
  }

  // 模拟实时更新作物健康状态（基于环境数据）
  updateCropHealthFromEnvironment(smartFarm: SmartFarm): void {
    // 基于温度和湿度更新作物健康状态
    const temperature = parseFloat(smartFarm.temperature || '25');
    const humidity = parseFloat(smartFarm.airHumidity || '60');

    this.cropItems.forEach(crop => {
      let newHealth = crop.health;

      // 简单的健康状态更新逻辑
      if (temperature > 30 || temperature < 10 || humidity < 40 || humidity > 90) {
        // 极端环境条件，健康状态可能下降
        if (crop.health === '优秀') {
          newHealth = '良好';
        } else if (crop.health === '良好') {
          newHealth = '差';
        }
      } else if (temperature >= 15 && temperature <= 28 && humidity >= 50 && humidity <= 80) {
        // 适宜环境条件，健康状态可能提升
        if (crop.health === '差') {
          newHealth = '良好';
        } else if (crop.health === '良好') {
          newHealth = '优秀';
        }
      }

      if (newHealth !== crop.health) {
        crop.health = newHealth;
        console.log(`作物 ${crop.name} 健康状态更新为: ${newHealth}`);
      }
    });
  }
}
