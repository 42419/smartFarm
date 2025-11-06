# 🌾 丰年知物 - 智慧农业 HarmonyOS 应用

<div align="center">

![HarmonyOS](https://img.shields.io/badge/HarmonyOS-6.0.0-green)
![ArkTS](https://img.shields.io/badge/ArkTS-5.0-blue)
![License](https://img.shields.io/badge/License-MIT-yellow)
![Platform](https://img.shields.io/badge/Platform-Phone/Tablet/2in1-orange)

**基于 HarmonyOS 的智能农业监控与管理系统**

[📖 项目简介](#项目简介) • [🚀 核心特性](#核心特性) • [🏗️ 技术架构](#技术架构) • [📱 功能模块](#功能模块) • [🔧 快速开始](#快速开始) • [📊 系统架构图](#系统架构图)

</div>

---

## 📖 项目简介

**丰年知物**是一款专为现代农业设计的智能监控应用，采用 HarmonyOS 作为开发平台，结合华为云 IoT 技术，为农业生产提供全方位的数字化解决方案。通过实时数据采集、智能环境控制和可视化数据分析，帮助农民实现精准农业，提高生产效率和作物品质。

应用支持多种设备类型（手机、平板、2合1设备），提供直观的界面设计和流畅的用户体验。

---

## 🚀 核心特性

### 🌟 智能监控
- **实时环境监测**: 温度、湿度、光照强度、土壤湿度等多参数实时监控
- **智能预警**: 基于环境阈值的异常检测和预警提醒
- **自动控制**: 基于环境数据的智能设备自动控制系统

### 📊 数据可视化
- **实时图表**: 环境数据的历史趋势图表展示
- **天气集成**: 高德天气API集成，实时天气信息和降雨预测
- **数据分析**: 多维度农业数据统计和分析

### 🔧 设备控制
- **手动控制**: 直观的设备控制界面，支持一键操作
- **自动控制**: 智能环境调节，基于作物生长阈值自动控制
- **远程控制**: 通过华为云IoT实现远程设备管理

### ☁️ 云端服务
- **华为云集成**: 完整的华为云IoTDA服务集成
- **数据同步**: 实时数据上传和设备状态同步
- **安全认证**: 企业级安全认证和数据加密

---

## 🏗️ 技术架构

### 技术栈

| 组件 | 技术 | 版本 | 说明 |
|------|------|------|------|
| **操作系统** | HarmonyOS | 6.0.0+ | 应用运行平台 |
| **开发语言** | ArkTS | 5.0+ | 类型安全的声明式编程语言 |
| **UI框架** | ArkUI | 3.0+ | 声明式UI开发框架 |
| **构建工具** | Hvigor | 4.0+ | HarmonyOS项目构建工具 |
| **状态管理** | @Provide/@Consume | - | 组件间状态共享 |
| **网络通信** | WebSocket/HTTP | - | 实时数据传输 |
| **图表组件** | Chart.js | 4.0+ | 数据可视化 |
| **云服务** | 华为云IoTDA | - | IoT设备管理平台 |

### 项目结构

```
smartFarm/
├── 📁 AppScope/                    # 应用全局配置
│   ├── 📄 app.json5               # 应用基本信息配置
│   └── 📁 resources/              # 应用级资源文件
│       ├── 📁 base/               # 基础资源
│       │   ├── 📁 element/        # 主题配置
│       │   └── 📁 media/          # 图片资源
│       └── 📁 dark/               # 深色主题资源
│
├── 📁 entry/                      # 主模块 (应用入口)
│   ├── 📄 hvigorfile.ts           # 模块构建配置
│   ├── 📄 oh-package.json5        # 模块依赖配置
│   └── 📁 src/main/               # 主要源代码
│       ├── 📄 module.json5        # 模块配置
│       ├── 📁 ets/                # ArkTS 源代码
│       │   ├── 📁 common/         # 公共组件和常量
│       │   │   ├── 📄 AutoControlManager.ets    # 自动控制管理器
│       │   │   └── 📄 CommonConstants.ets       # 应用常量
│       │   ├── 📁 components/     # 可复用UI组件
│       │   │   └── 📄 ControlPanel.ets          # 控制面板
│       │   ├── 📁 model/          # 数据模型
│       │   │   ├── 📄 SmartFarm.ets             # 农场数据模型
│       │   │   └── 📄 UserBean.ets              # 用户数据模型
│       │   ├── 📁 modelView/      # 视图模型 (页面)
│       │   │   ├── 📄 HomePage.ets              # 首页
│       │   │   ├── 📄 ListPage.ets              # 作物列表页
│       │   │   ├── 📄 MyPage.ets                # 个人中心页
│       │   │   └── 📄 TotalPage.ets             # 数据统计页
│       │   ├── 📁 pages/          # 页面路由
│       │   │   ├── 📄 Index.ets                # 登录页
│       │   │   ├── 📄 MainPage.ets              # 主页框架
│       │   │   ├── 📄 PreviewPage.ets           # 预览页
│       │   │   ├── 📄 ProfilePage.ets           # 个人资料页
│       │   │   └── 📄 WarnPage.ets              # 预警页
│       │   └── 📁 entryability/   # 应用能力
│       │       ├── 📄 EntryAbility.ets          # 应用入口
│       │       ├── 📄 PreviewAbility.ets        # 预览能力
│       │       └── 📄 EntryBackupAbility.ets    # 备份能力
│       └── 📁 resources/          # 模块级资源
│           ├── 📁 base/           # 基础资源
│           │   ├── 📁 element/    # UI元素配置
│           │   ├── 📁 media/      # 媒体资源
│           │   └── 📁 profile/    # 配置文件
│           └── 📁 rawfile/        # 原始文件资源
│
├── 📁 hvigor/                     # 构建配置
│   └── 📄 hvigor-config.json5     # Hvigor配置
│
├── 📁 oh-package.json5            # 项目依赖配置
├── 📄 build-profile.json5         # 构建配置文件
├── 📄 hvigorfile.ts               # 项目构建脚本
├── 📄 code-linter.json5           # 代码检查配置
└── 📄 README.md                   # 项目文档
```

---

## 📊 系统架构图

```mermaid
graph TB
    subgraph "客户端层 (HarmonyOS)"
        UI[ArkUI界面层]
        VM[视图模型层]
        SM[状态管理层]
    end

    subgraph "业务逻辑层"
        ACM[自动控制管理器<br/>AutoControlManager]
        DM[数据模型<br/>SmartFarm/UserBean]
        CM[公共组件<br/>ControlPanel等]
    end

    subgraph "网络通信层"
        WS[WebSocket客户端<br/>实时数据接收]
        HTTP[HTTP客户端<br/>设备控制/认证]
    end

    subgraph "云服务层 (华为云)"
        IOT[华为云IoTDA<br/>设备管理平台]
        IAM[华为云IAM<br/>身份认证服务]
    end

    subgraph "设备层"
        SENSORS[传感器设备<br/>温湿度/光照等]
        ACTUATORS[执行器设备<br/>风扇/照明/灌溉]
    end

    UI --> VM
    VM --> SM
    SM --> ACM
    ACM --> WS
    ACM --> HTTP
    WS --> IOT
    HTTP --> IOT
    HTTP --> IAM
    IOT --> SENSORS
    IOT --> ACTUATORS

    style UI fill:#e1f5fe
    style ACM fill:#fff3e0
    style IOT fill:#f3e5f5
```

### 架构说明

1. **客户端层**: 基于ArkUI构建的现代化UI界面
2. **业务逻辑层**: 核心业务逻辑和数据处理
3. **网络通信层**: WebSocket实时通信 + HTTP请求处理
4. **云服务层**: 华为云IoTDA设备管理和IAM认证
5. **设备层**: 农业传感设备和执行器设备

---

## 📱 功能模块

### 1. 🔐 用户认证模块
- **登录界面**: 支持用户名密码登录
- **隐私协议**: 用户协议和隐私政策确认
- **华为云认证**: 集成华为云IAM身份认证服务

### 2. 🏠 实时监控模块 (HomePage)
- **环境数据监控**
  - 温度、湿度、光照强度实时显示
  - 土壤湿度环形进度条可视化
  - 数据精度控制（保留两位小数）
- **天气信息集成**
  - 高德天气API实时天气数据
  - 天气图标动态展示
  - 湿度、风速等详细信息
- **农场概览**
  - 种植面积统计
  - 农作物信息展示
  - 生长周期和产量预测
- **实时预览**
  - 横屏预览功能
  - 农场实时画面展示

### 3. 📈 数据统计模块 (TotalPage)
- **数据可视化**
  - 温度、湿度、光照历史数据图表
  - Chart.js集成交互式图表
  - 实时/历史数据模式切换
- **河南秋季数据**
  - 区域特色农业数据
  - 季节性数据分析

### 4. 🌱 作物管理模块 (ListPage)
- **作物列表**: 支持多种作物管理
- **生长监控**: 作物生长状态跟踪
- **数据关联**: 与环境数据联动分析

### 5. 🎛️ 设备控制模块 (ControlPanel)
- **手动控制**
  - 智能照明控制
  - 通风系统控制
  - 灌溉系统控制
- **自动控制**
  - 基于环境阈值的智能控制
  - 5分钟手动控制保护期
  - 温度/湿度/光照自动调节

### 6. 👤 个人中心模块 (MyPage)
- **用户信息管理**
- **系统设置**
- **应用配置**

### 7. ⚠️ 预警提醒模块 (WarnPage)
- **环境异常预警**
- **设备故障提醒**
- **农业风险提示**

---

## 🔧 快速开始

### 环境要求

- **操作系统**: Windows 10/11, macOS 10.15+
- **开发工具**: DevEco Studio 4.0+
- **HarmonyOS SDK**: 6.0.0+
- **Node.js**: 16.0+
- **Git**: 2.0+

### 安装步骤

#### 1. 克隆项目
```bash
git clone https://github.com/42419/smartFarm.git
cd smartFarm
```

#### 2. 安装依赖
```bash
# 安装项目依赖
hvigor install

# 验证安装
hvigor --version
```

#### 3. 配置开发环境
```bash
# 配置华为云IoTDA信息 (在 CommonConstants.ets 中)
# 配置高德天气API Key (在 HomePage.ets 中)
# 配置WebSocket服务器地址 (在 MainPage.ets 中)
```

#### 4. 构建项目
```bash
# 构建调试版本
hvigor assembleHap --mode module -p module=entry@default -p product=default

# 构建发布版本
hvigor assembleHap --mode module -p module=entry@default -p product=default --release
```

#### 5. 运行应用
```bash
# 使用DevEco Studio运行
# 或使用命令行
hvigor run --device <device_id>
```

---

## 📋 数据模型

### SmartFarm 核心数据模型

```typescript
@Observed
export class SmartFarm {
  illumination?: string     // 光照强度 (Lux)
  temperature?: string      // 温度 (℃)
  humidity?: string         // 湿度 (%)
  smoke?: string           // 烟雾浓度
  motorStatus?: string     // 通风系统状态 (ON/OFF)
  lightStatus?: string     // 照明系统状态 (ON/OFF)
  alarmLightState?: string // 报警灯状态 (ON/OFF)
  bodyState?: string       // 人体感应状态 (ON/OFF)
  irrigationStatus?: string // 灌溉系统状态 (ON/OFF)
}
```

### 自动控制阈值配置

```typescript
interface CropThresholds {
  temperatureMin: number  // 最低适宜温度: 12.5°C
  temperatureMax: number  // 最高适宜温度: 28°C
  humidityMin: number     // 最低适宜湿度: 65%
  humidityMax: number     // 最高适宜湿度: 82.5%
  illuminationMin: number // 最低适宜光照: 1500 Lux
}
```

---

## 🌐 网络配置

### WebSocket 连接
```typescript
// 默认配置
const WS_CONFIG = {
  url: "ws://192.168.0.178:8083/",
  reconnectInterval: 5000,
  heartbeatInterval: 30000
};
```

### 华为云 IoTDA 配置
```typescript
const IOT_CONFIG = {
  endpoint: "029617702d.st1.iotda-app.cn-north-4.myhuaweicloud.com",
  projectId: "e7a2801468bc49a4ae72c59e20a2e6bc",
  deviceId: "68f0b0a84609c465bf2cd91a_znjj",
  serviceId: "smartFarm"
};
```

### 高德天气 API
```typescript
const WEATHER_CONFIG = {
  apiKey: "f3e88543b19d734be2c0bcfac502a88a",
  cityCode: "410202",  // 河南郑州
  updateInterval: 30 * 60 * 1000  // 30分钟
};
```

---

## 🎨 UI设计规范

### 色彩系统
```css
/* 主色调 */
--primary-color: #4CAF50;      /* 绿色 - 农业主题 */
--secondary-color: #FF9800;    /* 橙色 - 强调色 */
--accent-color: #2196F3;       /* 蓝色 - 链接色 */

/* 背景色 */
--background-primary: #FFFFFF;   /* 主背景 */
--background-secondary: #F5F5F5; /* 次背景 */
--background-tertiary: #E8F5E9;  /* 卡片背景 */

/* 文字色 */
--text-primary: #212121;       /* 主要文字 */
--text-secondary: #666666;     /* 次要文字 */
--text-tertiary: #999999;      /* 辅助文字 */
```

### 组件样式
- **卡片圆角**: 16px (主卡片), 12px (小组件)
- **阴影**: `radius: 8, offsetX: 0, offsetY: 4`
- **间距**: 8px (小), 16px (中), 24px (大)
- **动画**: 300ms 缓动过渡

---

## 🔒 安全与权限

### 应用权限
```json
{
  "requestPermissions": [
    {
      "name": "ohos.permission.INTERNET",
      "reason": "网络访问权限，用于数据同步和设备控制",
      "usedScene": {
        "ability": ["EntryAbility"],
        "when": "inuse"
      }
    }
  ]
}
```

### 数据安全
- **认证**: 华为云IAM身份认证
- **传输**: HTTPS加密通信
- **存储**: 本地敏感数据加密存储
- **访问**: 最小权限原则

---

## 🧪 测试与调试

### 单元测试
```bash
# 运行所有单元测试
hvigor test

# 运行特定模块测试
hvigor test --module entry
```

### UI测试
```bash
# 运行UI自动化测试
hvigor ohosTest
```

### 调试配置
```bash
# 启用调试模式
hvigor assembleHap --mode debug

# 查看日志
adb logcat | grep "smartFarm"
```

---

## 📦 构建与发布

### 构建配置
```json5
// build-profile.json5
{
  "app": {
    "products": [
      {
        "name": "default",
        "signingConfig": "default",
        "compileSdkVersion": "6.0.0",
        "compatibleSdkVersion": "6.0.0"
      }
    ]
  }
}
```

### 发布流程
1. **代码审查**: 确保代码质量和安全性
2. **构建测试**: 在多设备上测试应用
3. **签名配置**: 配置发布签名证书
4. **打包发布**: 生成正式版HAP包
5. **上架发布**: 提交到华为应用市场

---

## 🤝 贡献指南

### 开发规范
1. **代码风格**: 遵循ArkTS编码规范
2. **提交信息**: 使用清晰的提交信息
3. **分支管理**: feature分支开发，PR合并
4. **测试覆盖**: 重要功能需要单元测试

### 提交规范
```bash
# 格式: <type>(<scope>): <subject>
# 示例:
feat(auth): 添加华为云IAM认证
fix(ui): 修复HomePage布局问题
docs(readme): 更新API文档
```

---

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情。

---

## 👥 开发者

- **项目负责人**: YunFei
- **技术栈**: HarmonyOS + ArkTS + 华为云
- **联系方式**: [GitHub Issues](https://github.com/42419/smartFarm/issues)

---

## 🙏 致谢

感谢以下开源项目和服务的支持：

- **HarmonyOS**: 华为鸿蒙操作系统
- **华为云IoTDA**: IoT设备管理平台
- **高德地图**: 天气数据API服务
- **Chart.js**: 数据可视化库

---

<div align="center">

**🌾 让科技赋能农业，让智慧照亮丰收 🌾**

⭐ 如果这个项目对你有帮助，请给我们一个star！

[📱 下载体验](#) • [🐛 问题反馈](https://github.com/42419/smartFarm/issues) • [💡 功能建议](https://github.com/42419/smartFarm/discussions)

</div>
