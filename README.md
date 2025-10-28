# 智慧农业 HarmonyOS 应用

## 项目概述

这是一个基于 HarmonyOS 开发的智慧农业应用，名为"星露谷"，用于智能农业监控和管理。应用通过 WebSocket 连接获取实时传感器数据，支持华为云 IoT 平台集成，提供农业环境监控、数据可视化和设备控制功能。

## 技术栈

- **开发平台**: HarmonyOS (API 14)
- **开发语言**: ArkTS (TypeScript)
- **UI 框架**: ArkUI 声明式开发框架
- **构建工具**: Hvigor
- **网络通信**: WebSocket、HTTP
- **图表组件**: @mcui/mccharts
- **云服务**: 华为云 IoTDA

## 项目结构

```
smartHome/
├── AppScope/                 # 应用全局配置
│   ├── app.json5            # 应用基本信息
│   └── resources/           # 应用资源
├── entry/                   # 主模块
│   ├── src/main/            # 主要源代码
│   │   ├── ets/             # ArkTS 代码
│   │   │   ├── common/      # 公共常量
│   │   │   ├── model/       # 数据模型
│   │   │   ├── modelView/   # 视图模型
│   │   │   ├── pages/       # 页面
│   │   │   └── entryability/ # 应用能力
│   │   ├── resources/       # 资源文件
│   │   └── module.json5     # 模块配置
│   └── oh-package.json5     # 模块依赖
├── hvigor/                  # 构建配置
└── oh-package.json5         # 项目依赖
```

## 核心功能

### 1. 用户认证
- 登录界面，支持用户名密码验证
- 隐私协议和用户条款确认
- 华为云 IAM 认证集成

### 2. 实时监控 (HomePage)
- **环境数据监控**: 温度、湿度、光照强度、土壤湿度
- **天气信息**: 集成高德天气 API，显示实时天气
- **农场概览**: 种植面积、农作物、生长周期、预计产量
- **预警信息**: 干旱预警等农业相关预警
- **降雨预测**: 未来24小时降雨概率曲线图
- **实时预览**: 支持横屏预览功能

### 3. 数据统计 (ControlPage)
- **数据可视化**: 温度、湿度、光照强度历史数据图表
- **数据模式**: 支持实时模式和每小时历史数据模式切换
- **Web 集成**: 使用 WebView 展示交互式图表
- **河南秋季数据**: 包含河南地区秋季典型环境数据

### 4. 个人中心 (MyPage)
- 用户信息管理
- 系统设置

## 数据模型

### SmartHome 核心数据模型
```typescript
export class SmartHome {
  illumination?: string    // 光照强度 (Lux)
  temperature?: string     // 温度 (℃)
  humidity?: string        // 湿度 (%)
  smoke?: string          // 烟雾浓度
  motorStatus?: string    // 投影仪状态 (ON/OFF)
  lightStatus?: string    // 灯状态 (ON/OFF)
  alarmLightState?: string // 报警灯状态 (ON/OFF)
  bodyState?: string      // 人体感应 (ON/OFF)
}
```

## 网络连接

### WebSocket 连接
- 默认地址: `ws://192.168.0.178:8083/`
- 实时接收设备传感器数据
- 自动重连机制

### 华为云 IoT 集成
- 认证端点: `https://iam.cn-north-4.myhuaweicloud.com/v3/auth/tokens`
- 设备控制: `https://029617702d.st1.iotda-app.cn-north-4.myhuaweicloud.com/v5/iot/`
- 项目 ID: `e7a2801468bc49a4ae72c59e20a2e6bc`

## 构建和运行

### 环境要求
- HarmonyOS SDK 6.0.0
- DevEco Studio 4.0+
- Node.js 16+

### 构建命令
```bash
# 安装依赖
hvigor install

# 构建项目
hvigor assembleApp

# 运行调试版本
hvigor assembleHap --mode module -p module=entry@default -p product=default
```

### 测试
```bash
# 运行单元测试
hvigor test

# 运行 UI 测试
hvigor ohosTest
```

## 开发规范

### 代码风格
- 使用 ArkTS/TypeScript 严格模式
- 组件命名采用 PascalCase
- 文件命名采用 PascalCase (页面) 或 camelCase (工具类)
- 常量使用 UPPER_SNAKE_CASE

### UI 规范
- 主色调: #4CAF50 (绿色)
- 背景色: #F1F3F5 (浅灰)
- 圆角: 16px (卡片), 12px (小组件)
- 字体大小: 24px (大标题), 18px (标题), 14px (正文), 12px (辅助)

### 状态管理
- 使用 @State 组件状态
- 使用 @Provide/@Consume 全局状态共享
- 使用 @StorageLink/@StorageProp 本地存储

## 扩展功能

### 设备控制
应用支持控制以下设备:
- 智能照明系统
- 投影设备
- 报警系统
- 环境传感器

### 数据分析
- 实时数据监控
- 历史数据分析
- 环境趋势预测
- 异常检测预警

## 注意事项

1. **网络权限**: 应用需要 `ohos.permission.INTERNET` 权限
2. **屏幕适配**: 支持手机、平板、2合1设备
3. **安全认证**: 华为云凭证存储在 CommonConstants.ets 中，生产环境应使用加密存储
4. **WebSocket 连接**: 默认 IP 地址需要根据实际设备配置修改

## 开发建议

1. 新增页面时，在 `entry/src/main/ets/pages/` 目录下创建 .ets 文件
2. 新增数据模型时，在 `entry/src/main/ets/model/` 目录下定义
3. 公共常量和方法统一放在 `entry/src/main/ets/common/` 目录
4. UI 组件复用时，可考虑抽离到 `entry/src/main/ets/components/` 目录

## 故障排除

### 常见问题
1. **WebSocket 连接失败**: 检查设备 IP 地址和网络连通性
2. **天气数据获取失败**: 检查高德 API Key 配置和网络权限
3. **华为云认证失败**: 验证 IAM 用户名、密码和项目配置
4. **图表不显示**: 检查 @mcui/mccharts 依赖版本和 Web 资源路径

### 调试方法
- 使用 DevEco Studio 的 Logcat 查看日志输出
- 使用网络调试工具监控 WebSocket 和 HTTP 请求
- 使用浏览器开发者工具调试 WebView 内容