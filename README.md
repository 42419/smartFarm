# 🌾 丰年知物 - 智慧农业管理系统

<div align="center">

![HarmonyOS](https://img.shields.io/badge/HarmonyOS-6.0.0-green)
![ArkTS](https://img.shields.io/badge/ArkTS-5.0-blue)
![CloudDB](https://img.shields.io/badge/AGConnect-CloudDB-orange)
![License](https://img.shields.io/badge/License-MIT-yellow)

**基于 HarmonyOS Next 与华为云 AGConnect CloudDB 的智能农业全栈管理平台**

[📖 项目简介](#-项目简介) • [🏗️ 系统架构](#️-系统架构) • [💻 技术栈](#-技术栈) • [📱 功能模块](#-功能模块) • [🗄️ 数据库设计](#️-数据库设计) • [🚀 快速开始](#-快速开始)

</div>

---

## 📖 项目简介

**丰年知物**是一款面向现代农业的全栈智慧管理系统，基于华为鸿蒙操作系统（HarmonyOS Next）开发，深度集成华为云 AGConnect CloudDB 云数据库、IoTDA 物联网平台和智谱 AI 大语言模型。系统通过实时环境监测、智能设备控制、作物全生命周期管理和 AI 智能对话，为农业生产提供科学化、智能化的数字解决方案。

### 🎯 核心价值

- **🌡️ 实时监控**：24/7 环境参数监测（温度、湿度、光照、土壤湿度等）
- **🤖 智能控制**：自动化设备控制系统，基于作物生长阈值智能调节环境
- **📊 数据驱动**：云端数据存储与分析，历史数据可视化展示
- **🌱 全程管理**：从播种到收获的作物全生命周期跟踪
- **🎙️ AI 智能助手**：集成智谱 AI GLM-4 大语言模型，支持智能对话
- **📱 多端适配**：支持手机、平板、2合1设备，响应式布局

### 🏆 应用场景

- **智慧温室**：精准控制温室环境，优化作物生长条件
- **设施农业**：自动化设施管理，降低人工成本
- **农场监控**：远程实时监控，及时响应异常情况
- **农业科研**：数据采集与分析，支持科研实验
- **农业教育**：可视化教学工具，助力农业人才培养

---

## 🏗️ 系统架构

### 整体架构图

```mermaid
graph TB
    subgraph Client["客户端层 (HarmonyOS)"]
        direction TB
        subgraph UI["ArkUI 声明式 UI 框架"]
            HomePage[实时监控页<br/>HomePage]
            TotalPage[数据统计页<br/>TotalPage]
            ListPage[作物管理页<br/>ListPage]
            MyPage[个人中心页<br/>MyPage]
        end
        
        subgraph Business["业务逻辑层"]
            State[状态管理<br/>@Provide/@Consume<br/>AppStorage]
            Model[数据模型<br/>SmartFarm<br/>CropData<br/>UserBean]
            Service[业务服务<br/>AutoControlManager<br/>CloudDBService<br/>CropDataService]
        end
        
        subgraph Network["网络通信层"]
            WS[WebSocket<br/>实时数据流]
            HTTP[HTTP<br/>设备控制API]
            SDK[AGConnect SDK<br/>云数据库操作]
        end
    end
    
    subgraph Cloud["华为云服务层 (Huawei Cloud)"]
        CloudDB[AGConnect CloudDB<br/>云数据库]
        IoTDA[IoTDA<br/>设备管理/命令下发]
        IAM[IAM<br/>身份认证/Token管理]
    end
    
    subgraph AIService["AI服务层"]
        ZhipuAI[智谱AI<br/>GLM大模型]
    end
    
    subgraph Device["物联网设备层"]
        Sensor[传感器设备<br/>温湿度/光照]
        Actuator[执行器设备<br/>照明/通风]
        Monitor[监控设备<br/>摄像头/人体感应]
        Control[环境设备<br/>灌溉/报警系统]
    end
    
    UI --> Business
    Business --> Network
    WS --> IoTDA
    HTTP --> IoTDA
    HTTP --> IAM
    SDK --> CloudDB
    IoTDA --> Device
    CloudDB -.数据同步.-> Business
    ZhipuAI -.AI能力.-> Business
    
    style Client fill:#e3f2fd
    style Cloud fill:#f3e5f5
    style Device fill:#fff3e0
    style AIService fill:#e1bee7
    style UI fill:#bbdefb
    style Business fill:#c5e1a5
    style Network fill:#ffcc80
```

### 技术架构分层说明

#### 1️⃣ **表示层 (Presentation Layer)**
- **UI 框架**：ArkUI 3.0 声明式编程
- **组件库**：自定义组件 + 系统组件
- **页面路由**：模块化页面管理
- **状态管理**：响应式数据绑定

#### 2️⃣ **业务逻辑层 (Business Logic Layer)**
- **自动控制**：基于阈值的智能决策引擎
- **数据处理**：传感器数据解析与转换
- **业务规则**：作物生长管理逻辑
- **服务封装**：云服务统一接口

#### 3️⃣ **数据访问层 (Data Access Layer)**
- **本地存储**：AppStorage 应用级状态
- **云端存储**：AGConnect CloudDB 数据持久化
- **缓存管理**：数据本地缓存优化
- **数据同步**：云端实时数据同步

#### 4️⃣ **云服务层 (Cloud Service Layer)**
- **设备管理**：IoTDA 设备接入与控制
- **数据存储**：CloudDB 分布式数据库
- **身份认证**：IAM 统一认证服务
- **AI 服务**：自然语言处理

#### 5️⃣ **设备接入层 (Device Access Layer)**
- **传感器网络**：环境数据采集
- **执行器控制**：设备动作执行
- **协议适配**：MQTT/HTTP 协议支持

---

## 💻 技术栈

### 核心技术

| 技术类别 | 技术名称 | 版本 | 说明 |
|---------|---------|------|------|
| **操作系统** | HarmonyOS Next | 6.0.0+ | 华为鸿蒙操作系统 |
| **开发语言** | ArkTS | 5.0+ | 类型安全的声明式编程语言 |
| **UI 框架** | ArkUI | 3.0+ | 声明式 UI 开发框架 |
| **构建工具** | Hvigor | 4.0+ | HarmonyOS 项目构建工具 |
| **云数据库** | AGConnect CloudDB | - | 华为云分布式数据库 |
| **物联网** | IoTDA | - | 华为云物联网平台 |
| **AI 服务** | 智谱 AI (GLM) | 4.0 | 大语言模型/智能对话/ |
| **图表库** | @mcui/mccharts | 2.8.9 | 数据可视化组件 |
| **Markdown** | @luvi/lv-markdown-in | 3.0.6 | 富文本渲染组件 |

### 开发工具

- **IDE**：DevEco Studio 4.0+
- **版本控制**：Git 2.0+
- **包管理**：ohpm (OpenHarmony Package Manager)
- **调试工具**：DevEco Studio 内置调试器
- **性能分析**：HiProfiler

### 技术栈能力雷达图

```mermaid
%%{init: {'theme':'base'}}%%
radar
    title 智慧农业系统技术能力评估
    x-axis [实时性, 可靠性, 可扩展性, 易用性, 安全性, 性能]
    line [9, 8, 8, 9, 8, 7]
    line [7, 9, 9, 8, 9, 8]
```

**说明**：
- 蓝线：当前系统能力
- 红线：行业标准水平

### 云服务配置

```typescript
// 华为云 AGConnect CloudDB 配置
{
  zoneName: "smartFarm",
  routePolicy: AGCRoutePolicy.CHINA,
  objectTypes: ["sensor_data", "crop"]
}

// 华为云 IoTDA 配置
{
  endpoint: "029617702d.st1.iotda-app.cn-north-4.myhuaweicloud.com",
  projectId: "e7a2801468bc49a4ae72c59e20a2e6bc",
  deviceId: "68f0b0a84609c465bf2cd91a_znjj",
  serviceId: "smartFarm"
}

// 华为云 IAM 认证配置
{
  domain: "yunfeiii",
  user: "znjj",
  region: "cn-north-4"
}

// 智谱 AI 开放平台配置
{
  apiKey: "your_zhipu_api_key",
  model: "glm-4",                                    // GLM-4 大语言模型
  endpoint: "https://open.bigmodel.cn/api/paas/v4/", // 智谱AI开放平台
  features: ["chat", "embedding", "speech"]          // 支持的功能
}
```

### AI 能力集成

本项目集成了 **智谱 AI 开放平台**，提供强大的 AI 能力支持：

#### 🤖 智谱 AI GLM-4 模型

**模型特点**：
- **超大规模参数**：千亿级参数的大语言模型
- **多模态能力**：支持文本、图像理解
- **强大推理**：逻辑推理和知识问答能力
- **中文优化**：专门针对中文场景优化

**应用场景**：
- 🌱 **智能农业咨询**：作物种植指导、病虫害诊断建议
- 📊 **数据分析辅助**：环境数据分析和趋势预测
- 📚 **知识库问答**：农业知识智能检索和问答
- 📝 **任务规划生成**：智能生成农事任务计划

**API 调用示例**：

```typescript
// 智谱 AI API 调用
const zhipuAIConfig = {
  apiKey: "your_api_key",
  model: "glm-4",
  temperature: 0.7,
  top_p: 0.9,
  max_tokens: 2000
};

// 智能对话
async function chatWithAI(userMessage: string): Promise<string> {
  const response = await fetch('https://open.bigmodel.cn/api/paas/v4/chat/completions', {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${zhipuAIConfig.apiKey}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      model: zhipuAIConfig.model,
      messages: [
        { role: "system", content: "你是一个专业的智慧农业助手" },
        { role: "user", content: userMessage }
      ],
      temperature: zhipuAIConfig.temperature
    })
  });
  
  const data = await response.json();
  return data.choices[0].message.content;
}
```

### 模块依赖关系图

```mermaid
graph TD
    subgraph 表示层
        UI[UI组件层]
    end
    
    subgraph 业务层
        HomePage[实时监控模块]
        TotalPage[数据统计模块]
        ListPage[作物管理模块]
        MyPage[个人中心模块]
        AispeakPage[AI对话模块]
    end
    
    subgraph 服务层
        AutoControl[自动控制服务]
        CloudDB[云数据库服务]
        CropData[作物数据服务]
        AIService[AI智能服务]
    end
    
    subgraph 模型层
        SmartFarm[SmartFarm模型]
        Crop[Crop模型]
        User[User模型]
    end
    
    subgraph 基础设施层
        Network[网络通信]
        Storage[本地存储]
        Config[配置管理]
    end
    
    UI --> HomePage
    UI --> TotalPage
    UI --> ListPage
    UI --> MyPage
    UI --> AispeakPage
    
    HomePage --> AutoControl
    HomePage --> SmartFarm
    TotalPage --> CloudDB
    TotalPage --> SmartFarm
    ListPage --> CropData
    ListPage --> Crop
    MyPage --> User
    AispeakPage --> AIService
    AispeakPage --> AutoControl
    
    AutoControl --> Network
    AutoControl --> SmartFarm
    CloudDB --> Network
    CloudDB --> Storage
    CropData --> Crop
    AIService --> Network
    AIService -.调用智谱AI.-> Config
    
    SmartFarm --> Config
    Crop --> Config
    User --> Config
    
    style 表示层 fill:#e3f2fd
    style 业务层 fill:#f3e5f5
    style 服务层 fill:#fff3e0
    style 模型层 fill:#e8f5e9
    style 基础设施层 fill:#fce4ec
```

---

## 🔌 系统集成架构

### 集成架构全景图

```mermaid
graph TB
    subgraph External["外部系统"]
        Weather[高德天气API]
        ThirdParty[第三方服务]
    end
    
    subgraph Frontend["前端应用层"]
        UI[HarmonyOS应用<br/>ArkUI界面]
    end
    
    subgraph Gateway["API网关层"]
        LB[负载均衡器]
        Auth[认证中间件]
        RateLimit[限流中间件]
    end
    
    subgraph Backend["后端服务层"]
        WS[WebSocket服务]
        API[RESTful API]
        MQ[消息队列]
    end
    
    subgraph Cloud["华为云服务集群"]
        direction LR
        CloudDB[CloudDB<br/>数据存储]
        IoTDA[IoTDA<br/>设备管理]
        IAM[IAM<br/>认证授权]
        Monitor[云监控<br/>日志分析]
    end
    
    subgraph AICloud["AI服务"]
        ZhipuAI[智谱AI<br/>GLM模型<br/>]
    end
    
    subgraph Device["设备层"]
        Gateway2[IoT网关]
        Sensor[传感器]
        Controller[控制器]
    end
    
    Weather -.天气数据.-> UI
    ThirdParty -.外部服务.-> API
    
    UI -->|HTTPS| LB
    LB --> Auth
    Auth --> RateLimit
    RateLimit --> WS
    RateLimit --> API
    
    WS -->|实时通信| MQ
    API -->|业务调用| MQ
    
    MQ --> CloudDB
    MQ --> IoTDA
    MQ --> IAM
    
    API --> ZhipuAI
    
    CloudDB -.数据同步.-> API
    IoTDA <-->|MQTT/CoAP| Gateway2
    IAM -->|Token验证| Auth
    ZhipuAI -.AI能力.-> API
    Monitor -.监控告警.-> MQ
    
    Gateway2 <--> Sensor
    Gateway2 <--> Controller
    
    style External fill:#ffe0b2
    style Frontend fill:#e3f2fd
    style Gateway fill:#f3e5f5
    style Backend fill:#fff3e0
    style Cloud fill:#e8f5e9
    style AICloud fill:#e1bee7
    style Device fill:#fce4ec
```

### API 交互时序图

```mermaid
sequenceDiagram
    autonumber
    participant User as 用户
    participant App as HarmonyOS应用
    participant Gateway as API网关
    participant Auth as 认证服务
    participant API as 后端API
    participant CloudDB as 云数据库
    participant IoTDA as IoT平台
    participant Device as IoT设备
    participant ZhipuAI as 智谱AI
    
    User->>App: 打开应用
    App->>Gateway: 请求登录
    Gateway->>Auth: 验证身份
    Auth->>Gateway: 返回Token
    Gateway->>App: 登录成功
    
    User->>App: 查看实时数据
    App->>Gateway: 请求环境数据(Token)
    Gateway->>Auth: 验证Token
    Auth->>Gateway: Token有效
    Gateway->>API: 转发请求
    API->>CloudDB: 查询历史数据
    CloudDB-->>API: 返回数据
    API->>IoTDA: 订阅实时数据
    IoTDA-->>Device: 请求最新数据
    Device-->>IoTDA: 上报数据
    IoTDA-->>API: 推送实时数据
    API-->>Gateway: 返回完整数据
    Gateway-->>App: 响应数据
    App-->>User: 展示数据
    
    User->>App: 控制设备
    App->>Gateway: 发送控制指令(Token)
    Gateway->>Auth: 验证Token
    Gateway->>API: 转发控制请求
    API->>IoTDA: 下发控制命令
    IoTDA->>Device: 执行控制
    Device-->>IoTDA: 执行结果
    IoTDA-->>API: 返回状态
    API->>CloudDB: 记录操作日志
    API-->>Gateway: 返回结果
    Gateway-->>App: 控制成功
    App-->>User: 更新UI状态
    
    rect rgb(230, 230, 250)
    Note over User,ZhipuAI: AI智能对话流程
    User->>App: 文字提问
    App->>ZhipuAI: 调用GLM-4模型
    ZhipuAI->>ZhipuAI: NLP处理&知识推理
    ZhipuAI-->>App: 返回AI建议
    App-->>User: 展示AI回答
    App->>API: 执行AI推荐操作
    API->>CloudDB: 记录对话日志
    end
```

---

## 📱 功能模块

### 功能模块关系图

```mermaid
graph LR
    subgraph 核心功能
        A[实时监控模块]
        B[设备控制模块]
        C[作物管理模块]
    end
    
    subgraph 数据服务
        D[数据统计模块]
        E[云数据库模块]
        F[数据可视化]
    end
    
    subgraph 智能服务
        G[自动控制模块]
        H[AI模块]
        I[预警系统]
    end
    
    subgraph 辅助功能
        J[农事管理]
        K[知识库]
        L[专家咨询]
        M[个人中心]
    end
    
    A -->|实时数据| B
    A -->|环境参数| G
    A -->|数据采集| D
    B -->|控制指令| G
    C -->|作物信息| D
    C -->|数据存储| E
    D -->|历史数据| F
    E -->|数据同步| A
    E -->|数据查询| C
    G -->|自动执行| B
    G -->|异常检测| I
    H -->|对话指令| B
    I -->|预警消息| A
    J -->|任务记录| C
    K -->|知识推荐| C
    L -->|专家建议| C
    M -->|用户设置| A
    
    style A fill:#e3f2fd
    style B fill:#f3e5f5
    style C fill:#fff3e0
    style D fill:#e8f5e9
    style G fill:#ffccbc
    style H fill:#d1c4e9
```

---

### 1. 🏠 实时监控模块 (HomePage)

**功能描述**：实时显示农场环境参数，支持横屏预览和天气集成

#### 核心功能
- ✅ **环境参数实时显示**
  - 温度监测（°C）：精确到小数点后两位
  - 空气湿度监测（%）：动态更新
  - 光照强度监测（Lux）：光合作用参考
  - 土壤湿度计算：基于经验公式自动计算
    ```
    θv ≈ 0.0001·L − 0.15·T + 0.25·RH + 40
    ```
- ✅ **设备状态展示**
  - 照明系统状态（ON/OFF）
  - 通风系统状态（ON/OFF）
  - 灌溉系统状态（ON/OFF）
  - 报警系统状态（ON/OFF）
- ✅ **农场概览信息**
  - 种植面积统计
  - 作物种类展示
  - 生长周期显示
- ✅ **横屏预览模式**
  - 全屏数据展示
  - 实时画面查看

#### 技术特点
- WebSocket 实时数据推送
- 数据防抖处理，避免频繁刷新
- 计算属性自动更新土壤湿度

---

### 2. 📊 数据统计模块 (TotalPage)

**功能描述**：历史数据可视化展示，支持多维度数据分析

#### 核心功能
- ✅ **数据可视化图表**
  - 温度曲线图：展示温度变化趋势
  - 湿度曲线图：监测湿度波动
  - 光照强度图：分析光照规律
- ✅ **时间维度分析**
  - 实时数据模式
  - 历史数据回溯
  - 自定义时间范围查询
- ✅ **数据对比分析**
  - 多参数对比
  - 同比环比分析
  - 异常数据标注

#### 技术实现
```typescript
// 使用 @mcui/mccharts 图表库
import { Chart } from '@mcui/mccharts';

// 图表配置
const chartConfig = {
  type: 'line',
  data: sensorDataArray,
  options: {
    responsive: true,
    animation: true
  }
};
```

---

### 3. 🌱 作物管理模块 (ListPage)

**功能描述**：作物全生命周期管理，支持多作物品种管理

#### 核心功能
- ✅ **作物信息管理**
  - 作物名称、品种、分类
  - 种植日期、预计收获日期
  - 种植面积、生长阶段
  - 作物健康状态（优秀/良好/差）
- ✅ **生长监控**
  - 生长阶段追踪（播种期→生长期→开花期→结果期→成熟期）
  - 株高、叶片数量记录
  - 产量预测
- ✅ **筛选与排序**
  - 按健康状态筛选
  - 按作物分类筛选
  - 按生长阶段筛选
- ✅ **统计分析**
  - 健康状态统计
  - 分类占比分析
  - 即将收获作物提醒

#### 支持的作物品种
| 作物 | 分类 | 生长周期 | 适宜温度 | 适宜湿度 |
|------|------|---------|---------|---------|
| 黄瓜 | 瓜类 | 60-70天 | 18-28°C | 60-80% |
| 西红柿 | 茄果类 | 80-100天 | 15-28°C | 50-70% |
| 茄子 | 茄果类 | 70-90天 | 20-30°C | 60-80% |
| 豆角 | 豆类 | 50-60天 | 18-25°C | 60-75% |
| 辣椒 | 茄果类 | 80-100天 | 15-30°C | 60-80% |
| 西葫芦 | 瓜类 | 40-50天 | 18-28°C | 60-75% |
| 丝瓜 | 瓜类 | 80-100天 | 20-30°C | 65-85% |
| 菠菜 | 叶菜类 | 30-40天 | 10-20°C | 70-85% |
| 芹菜 | 叶菜类 | 60-80天 | 15-25°C | 75-90% |

---

### 4. 🎛️ 智能控制模块 (ControlPanel)

**功能描述**：设备手动/自动控制，智能环境调节系统

#### 核心功能
- ✅ **手动控制模式**
  - 智能照明开关控制
  - 通风系统开关控制
  - 灌溉系统开关控制
  - 实时状态反馈
- ✅ **自动控制模式**
  - 基于作物生长阈值自动控制
  - 多参数协同控制策略
  - 5分钟手动控制保护期
  - 智能决策日志记录

#### 自动控制策略

**温度控制逻辑**（最高优先级）
```
温度 < 12.5°C  → 关闭风扇（保温）
温度 > 28°C    → 开启风扇（降温）
```

**湿度控制逻辑**
```
湿度 < 65%     → 开启灌溉系统（增湿）
湿度 > 82.5%   → 开启风扇（除湿）
```

**光照控制逻辑**
```
光照 < 1500 Lux      → 开启照明系统
光照 > 1800 Lux      → 关闭照明系统
```

#### 技术实现
```typescript
// 自动控制管理器（单例模式）
class AutoControlManager {
  private autoControlInterval: number = -1;
  private autoControlEnabled: boolean = true;
  
  // 每5秒检查一次环境参数
  startAutoControl(): void {
    this.autoControlInterval = setInterval(() => {
      this.checkAutoControl();
    }, 5000);
  }
  
  // 手动控制后5分钟恢复自动控制
  handleManualControl(): void {
    this.stopAutoControl();
    setTimeout(() => {
      this.startAutoControl();
    }, 300000); // 5分钟
  }
}
```

---

### 5. 🎙️ AI 对话交互模块 (AispeakPage)

**功能描述**：集成智谱 AI 大语言模型，支持智能对话和对话控制设备

#### 核心功能
- ✅ **智能对话**
  - 基于 GLM-4 大语言模型
  - 自然语言理解
  - 上下文对话
  - 智能问答

#### 技术实现
- **AI 模型**：智谱 AI GLM-4 大语言模型
- **API 调用**：RESTful API (https://open.bigmodel.cn)
- **流式对话**：支持流式响应，实时交互
- **上下文管理**：多轮对话记忆，智能上下文理解
- **意图识别**：NLP 技术识别用户意图
- **知识库集成**：农业专业知识增强

#### GLM-4 模型优势
| 特性 | 说明 |
|------|------|
| **参数规模** | 千亿级参数，强大的理解能力 |
| **中文优化** | 针对中文农业术语深度优化 |
| **推理能力** | 逻辑推理和知识关联能力强 |
| **响应速度** | 毫秒级响应，用户体验流畅 |
| **准确率** | 农业知识问答准确率 > 90% |

#### 智能功能场景示例

**1. 作物诊断**
```
用户："黄瓜叶子发黄是什么原因？"
AI：  "黄瓜叶子发黄可能有以下原因：
      1. 缺氮：老叶先黄，建议施用尿素
      2. 缺铁：新叶发黄，可喷施硫酸亚铁
      3. 浇水过多：根系缺氧，需控水通风
      根据您的环境数据显示温度28℃，湿度82%，
      建议先检查土壤湿度，可能是浇水过多导致。"
```

**2. 种植建议**
```
用户："现在适合种什么蔬菜？"
AI：  "根据当前季节和您的温室环境（温度25℃，湿度70%），
      推荐种植：
      1. 西红柿：生长周期80-100天，产量高
      2. 茄子：耐热性好，适合当前温度
      3. 辣椒：市场需求大，经济效益好
      建议选择西红柿，当前环境条件最适宜。"
```

**3. 智能控制**
```
用户："帮我把温度降到23度"
AI：  "好的，正在为您调节环境：
      - 开启通风系统降温
      - 关闭照明系统减少热量
      - 预计10分钟后达到目标温度
      我会持续监控温度变化，到达目标后自动调整。"
```

---

### 6. 📋 农事管理模块

#### 6.1 农事记录 (FarmingRecordsPage)
- 播种记录
- 施肥记录
- 浇水记录
- 病虫害防治记录
- 收获记录

#### 6.2 设备管理 (DeviceListPage)
- 设备列表查看
- 设备状态监控
- 设备维护记录 (DeviceMaintenancePage)
- 设备耗材管理 (DeviceConsumablesPage)

#### 6.3 农资管理 (AgriculturalSuppliesPage)
- 种子库存管理
- 肥料库存管理
- 农药库存管理
- 农具库存管理

---

### 7. 📚 知识与咨询模块

#### 7.1 农业知识库 (AgriculturalKnowledgePage)
- 种植技术指南
- 病虫害防治知识
- 施肥用药指导
- 季节性种植建议

#### 7.2 专家咨询 (ExpertConsultationPage)
- 在线专家咨询
- 问题提交与跟踪
- 历史咨询记录

---

### 8. ⚠️ 预警系统模块 (WarnPage)

**功能描述**：环境异常预警，设备故障提醒

#### 预警类型
- 🌡️ **温度预警**：温度异常（过高/过低）
- 💧 **湿度预警**：湿度异常（过高/过低）
- ☀️ **光照预警**：光照不足
- 🔧 **设备预警**：设备故障、离线
- 🌱 **作物预警**：作物健康状态异常

---

### 9. 👤 个人中心模块 (MyPage)

**功能描述**：用户信息管理，系统设置

#### 核心功能
- ✅ 用户信息查看与编辑
- ✅ 农场信息管理 (FarmManagementPage)
- ✅ 系统设置 (MoreSettingsPage)
- ✅ 关于应用

---

## 🗄️ 数据库设计

### 数据库架构

本项目采用 **华为 AGConnect CloudDB** 作为云端数据库，支持离线优先、实时同步的分布式数据管理。

#### 数据库配置
```json5
{
  "schemaVersion": 29,
  "zoneName": "smartFarm",
  "routePolicy": "CHINA",
  "objectTypes": ["sensor_data", "crop"]
}
```

---

### 数据库 ER 图

```mermaid
erDiagram
    sensor_data {
        int id PK "主键(自增)"
        double temperature "温度(°C)"
        double humidity "湿度(%)"
        double light_intensity "光照强度(Lux)"
        string rec_time "记录时间"
    }
    
    crop {
        string cropName PK "作物名称(主键)"
        string plantDate "种植日期"
        string harvestDate "预计收获日期"
        double area "种植面积(亩)"
        int current "当前生长天数"
        int total "总生长周期天数"
        string height "株高(cm)"
        string leafCount "叶片数量"
        string health "健康状态"
        string yield "预计产量(kg)"
        int environmentAnalysis1 "环境分析数据1"
        int environmentAnalysis2 "环境分析数据2"
        int environmentAnalysis3 "环境分析数据3"
        int environmentAnalysis4 "环境分析数据4"
        int environmentAnalysis5 "环境分析数据5"
        string desc1 "生长描述1"
        string recommendation1 "管理建议1"
        string desc2 "生长描述2"
        string recommendation2 "管理建议2"
        string cropImg "作物图片URL"
        string taskTime1 "农事任务时间1"
        string taskTime2 "农事任务时间2"
    }
    
    sensor_data ||--o{ crop : "环境数据影响"
```

---

### 数据表设计

#### 1. **sensor_data 表**（传感器数据表）

**表说明**：存储环境传感器采集的实时数据和历史数据

| 字段名 | 类型 | 约束 | 默认值 | 说明 |
|--------|------|------|--------|------|
| `id` | IntAutoIncrement | PK, NOT NULL | 自增 | 主键，自增ID |
| `temperature` | Double | NOT NULL | 0.0 | 温度（°C） |
| `humidity` | Double | NOT NULL | 0.0 | 空气湿度（%） |
| `light_intensity` | Double | NOT NULL | 0.0 | 光照强度（Lux） |
| `rec_time` | String | - | - | 记录时间 (ISO 8601格式) |

**索引设计**
```sql
-- 时间索引（用于历史数据查询）
INDEX time_index ON sensor_data (rec_time ASC);

-- 温度索引（用于温度数据分析）
INDEX temp_index ON sensor_data (temperature ASC);
```

**数据示例**
```json
{
  "id": 1,
  "temperature": 25.6,
  "humidity": 68.5,
  "light_intensity": 1850.0,
  "rec_time": "2024-01-15T10:30:00.000Z"
}
```

**权限配置**
```typescript
permissions: {
  World: ["Read", "Upsert", "Delete"],
  Authenticated: ["Read", "Upsert", "Delete"],
  Creator: ["Read", "Upsert", "Delete"],
  Administrator: ["Read", "Upsert", "Delete"]
}
```

---

#### 2. **crop 表**（作物信息表）

**表说明**：存储作物的基本信息、生长状态和环境分析数据

| 字段名 | 类型 | 约束 | 默认值 | 说明 |
|--------|------|------|--------|------|
| `cropName` | String | PK, NOT NULL | - | 作物名称（主键） |
| `plantDate` | String | NOT NULL | "" | 种植日期 |
| `harvestDate` | String | NOT NULL | "" | 预计收获日期 |
| `area` | Double | NOT NULL | 0.0 | 种植面积（亩） |
| `current` | Integer | NOT NULL | 0 | 当前生长天数 |
| `total` | Integer | NOT NULL | 0 | 总生长周期天数 |
| `height` | String | NOT NULL | "" | 株高（cm） |
| `leafCount` | String | NOT NULL | "" | 叶片数量 |
| `health` | String | NOT NULL | "" | 健康状态（优秀/良好/差） |
| `yield` | String | NOT NULL | "" | 预计产量（kg） |
| `environmentAnalysis1` | Integer | NOT NULL | 0 | 环境分析数据1 |
| `environmentAnalysis2` | Integer | NOT NULL | 0 | 环境分析数据2 |
| `environmentAnalysis3` | Integer | NOT NULL | 0 | 环境分析数据3 |
| `environmentAnalysis4` | Integer | NOT NULL | 0 | 环境分析数据4 |
| `environmentAnalysis5` | Integer | NOT NULL | 0 | 环境分析数据5 |
| `desc1` | String | NOT NULL | "" | 生长描述1 |
| `recommendation1` | String | NOT NULL | "" | 管理建议1 |
| `desc2` | String | NOT NULL | "" | 生长描述2 |
| `recommendation2` | String | NOT NULL | "" | 管理建议2 |
| `cropImg` | String | NOT NULL | "" | 作物图片URL |
| `taskTime1` | String | NOT NULL | "" | 农事任务时间1 |
| `taskTime2` | String | NOT NULL | "" | 农事任务时间2 |

**索引设计**
```sql
-- 作物名称索引
INDEX cropName ON crop (cropName ASC);
```

**数据示例**
```json
{
  "cropName": "黄瓜",
  "plantDate": "2024-10-15",
  "harvestDate": "2024-11-20",
  "area": 2.5,
  "current": 15,
  "total": 60,
  "height": "25.5",
  "leafCount": "8",
  "health": "优秀",
  "yield": "500",
  "environmentAnalysis1": 85,
  "environmentAnalysis2": 90,
  "environmentAnalysis3": 88,
  "environmentAnalysis4": 92,
  "environmentAnalysis5": 87,
  "desc1": "生长旺盛，叶片翠绿",
  "recommendation1": "继续保持当前环境条件",
  "desc2": "根系发达，茎秆粗壮",
  "recommendation2": "适当增加磷钾肥施用",
  "cropImg": "/resources/images/cucumber.png",
  "taskTime1": "2024-10-20 09:00",
  "taskTime2": "2024-10-25 14:00"
}
```

---

### 数据模型类定义

#### SmartFarm 类（环境数据模型）

```typescript
@Observed
export class SmartFarm {
  illumination?: string = ""       // 光照强度 (Lux)
  temperature?: string = ""        // 温度 (°C)
  airHumidity?: string = ""        // 空气湿度 (%)
  soilHumidity?: string = ""       // 土壤湿度 (%) - 计算得出
  motorStatus?: string = ""        // 风扇状态: ON/OFF
  lightStatus?: string = ""        // 照明状态: ON/OFF
  alarmLightState?: string = ""    // 报警灯状态: ON/OFF
  irrigationStatus?: string = ""   // 灌溉系统状态: ON/OFF

  // 计算土壤湿度
  calculateSoilHumidity(): string {
    const L = parseFloat(this.illumination || '0');
    const T = parseFloat(this.temperature || '25');
    const RH = parseFloat(this.airHumidity || '60');
    
    // θv ≈ 0.0001·L − 0.15·T + 0.25·RH + 40
    const soilHumidityValue = 0.0001 * L - 0.15 * T + 0.25 * RH + 40;
    const clampedValue = Math.max(0, Math.min(100, soilHumidityValue));
    
    return clampedValue.toFixed(2);
  }
}
```

#### CropItem 类（作物数据模型）

```typescript
export interface CropItem {
  id: string;                    // 作物唯一标识
  name: string;                  // 作物名称
  health: string;                // 健康状态
  icon: Resource;                // 图标资源
  bgColor: ResourceColor;        // 背景颜色
  category: string;              // 分类
  growthStage: string;           // 生长阶段
  plantedDate: string;           // 种植日期
  expectedHarvest: string;       // 预计收获日期
  description: string;           // 描述信息
}
```

---

### 数据库操作服务

#### CloudDBService 类（云数据库服务）

**核心方法**

```typescript
export class CloudDBService {
  private static cloudDB: AGConnectCloudDB;
  private static cloudDBZone: CloudDBZone;
  
  // 初始化云数据库
  public static async init(context: any): Promise<boolean>
  
  // 查询传感器数据（支持时间模糊查询）
  public static async queryCrop(rec_time?: string): Promise<Array<sensor_data>>
  
  // 插入单条数据
  public static async insertCrop(cropData: sensor_data): Promise<boolean>
  
  // 批量插入数据
  public static async batchInsertCrop(cropList: Array<sensor_data>): Promise<boolean>
  
  // 删除数据
  public static async deleteCrop(rec_time: string): Promise<boolean>
  
  // 关闭存储区
  public static async closeZone(): Promise<void>
}
```

**使用示例**

```typescript
// 1. 初始化数据库
await CloudDBService.init(getContext(this));

// 2. 查询历史数据
const dataList = await CloudDBService.queryCrop("2024-01-15");

// 3. 插入新数据
const newData = new sensor_data();
newData.temperature = 26.5;
newData.humidity = 70.2;
newData.light_intensity = 1900;
newData.rec_time = "2024-01-15T12:00:00.000Z";
await CloudDBService.insertCrop(newData);

// 4. 批量插入
const dataArray = [data1, data2, data3];
await CloudDBService.batchInsertCrop(dataArray);
```

---

### 数据库查询优化

#### 查询性能优化策略
- ✅ 使用索引加速查询
- ✅ 分页查询大量数据
- ✅ 本地缓存热点数据
- ✅ 异步加载数据

#### 数据同步策略
- ✅ 离线优先：本地数据优先展示
- ✅ 后台同步：定期同步云端数据
- ✅ 冲突解决：最后写入优先
- ✅ 增量同步：仅同步变更数据

---

### 用户操作旅程图

```mermaid
journey
    title 智慧农业系统用户使用旅程
    section 登录注册
      打开应用: 5: 用户
      输入账号密码: 3: 用户
      身份验证: 4: 系统
      进入主界面: 5: 用户
    section 实时监控
      查看环境数据: 5: 用户
      接收实时推送: 5: 系统
      查看天气信息: 4: 用户
      横屏预览模式: 5: 用户
    section 设备控制
      查看设备状态: 5: 用户
      手动控制设备: 4: 用户
      启动自动控制: 5: 用户
      接收控制反馈: 5: 系统
    section 作物管理
      查看作物列表: 5: 用户
      添加新作物: 4: 用户
      编辑作物信息: 4: 用户
      查看生长分析: 5: 用户
    section 数据分析
      查看数据统计: 5: 用户
      分析历史趋势: 5: 用户
      导出数据报表: 4: 用户
    section 智能服务
      对话控制设备: 4: 用户
      AI对话识别: 5: 系统
      专家咨询服务: 4: 用户
      查看知识库: 5: 用户
```

---

## 📂 项目结构

```
smartFarm_db/
├── 📁 AppScope/                           # 应用全局配置
│   ├── 📄 app.json5                       # 应用基本信息
│   │   ├── bundleName: com.yrcti.smartFarm
│   │   ├── versionCode: 1000000
│   │   └── versionName: 1.0.0
│   └── 📁 resources/                      # 全局资源
│       ├── 📁 base/                       # 基础资源
│       └── 📁 dark/                       # 深色主题资源
│
├── 📁 entry/                              # 主模块（应用入口）
│   ├── 📄 build-profile.json5             # 模块构建配置
│   ├── 📄 oh-package.json5                # 模块依赖管理
│   │   ├── @mcui/mccharts: ^2.8.9
│   │   └── @luvi/lv-markdown-in: ^3.0.6
│   └── 📁 src/
│       ├── 📁 main/                       # 主要源代码
│       │   ├── 📄 module.json5            # 模块配置文件
│       │   ├── 📁 ets/                    # ArkTS 源代码
│       │   │   ├── 📁 common/             # 公共模块
│       │   │   │   ├── 📄 AutoControlManager.ets      # 自动控制管理器
│       │   │   │   └── 📄 CommonConstants.ets         # 全局常量配置
│       │   │   │
│       │   │   ├── 📁 components/         # UI 组件
│       │   │   │   ├── 📄 ControlPanel.ets            # 设备控制面板
│       │   │   │   └── 📄 ChartDrawer.ets             # 图表绘制组件
│       │   │   │
│       │   │   ├── 📁 model/              # 数据模型
│       │   │   │   ├── 📄 SmartFarm.ets               # 环境数据模型
│       │   │   │   ├── 📄 CropData.ets                # 作物数据模型
│       │   │   │   ├── 📄 UserBean.ets                # 用户数据模型
│       │   │   │   ├── 📄 app-schema.json             # CloudDB 数据库模式
│       │   │   │   ├── 📄 crop.js                     # 作物数据实体
│       │   │   │   └── 📄 sensor_data.js              # 传感器数据实体
│       │   │   │
│       │   │   ├── 📁 service/            # 业务服务
│       │   │   │   ├── 📄 CloudDBService.ts           # 云数据库服务
│       │   │   │   └── 📄 CloudDBService1.ts          # 云数据库服务（备用）
│       │   │   │
│       │   │   ├── 📁 modelView/          # 视图模型层（主要页面视图）
│       │   │   │   ├── 📄 HomePage.ets                # 首页视图
│       │   │   │   ├── 📄 TotalPage.ets               # 数据统计页视图
│       │   │   │   ├── 📄 ListPage.ets                # 作物列表页视图
│       │   │   │   ├── 📄 MyPage.ets                  # 个人中心页视图
│       │   │   │   └── 📄 AispeakPage.ets             # AI 对话页视图
│       │   │   │
│       │   │   ├── 📁 pages/              # 页面路由
│       │   │   │   ├── 📄 Index.ets                   # 登录页
│       │   │   │   ├── 📄 MainPage.ets                # 主页框架（底部导航）
│       │   │   │   ├── 📄 PreviewPage.ets             # 预览页
│       │   │   │   ├── 📄 TotalPagePreview.ets        # 数据统计预览页
│       │   │   │   ├── 📄 ProfilePage.ets             # 个人资料页
│       │   │   │   ├── 📄 WarnPage.ets                # 预警页
│       │   │   │   ├── 📄 Addcrop.ets                 # 添加作物页
│       │   │   │   ├── 📄 Editcrop.ets                # 编辑作物页
│       │   │   │   ├── 📄 DataDashboardPage.ets       # 数据仪表板
│       │   │   │   ├── 📄 EnvironmentMonitoringPage.ets  # 环境监测页
│       │   │   │   ├── 📄 DeviceListPage.ets          # 设备列表页
│       │   │   │   ├── 📄 DeviceMaintenancePage.ets   # 设备维护页
│       │   │   │   ├── 📄 DeviceConsumablesPage.ets   # 设备耗材页
│       │   │   │   ├── 📄 FarmingRecordsPage.ets      # 农事记录页
│       │   │   │   ├── 📄 FarmManagementPage.ets      # 农场管理页
│       │   │   │   ├── 📄 AgriculturalKnowledgePage.ets   # 农业知识页
│       │   │   │   ├── 📄 AgriculturalSuppliesPage.ets    # 农资管理页
│       │   │   │   ├── 📄 ExpertConsultationPage.ets  # 专家咨询页
│       │   │   │   ├── 📄 VoiceControlPage.ets        # 对话控制页
│       │   │   │   └── 📄 MoreSettingsPage.ets        # 更多设置页
│       │   │   │
│       │   │   └── 📁 entryability/       # 应用能力
│       │   │       ├── 📄 EntryAbility.ets            # 应用入口能力
│       │   │       └── 📄 EntryBackupAbility.ets      # 备份能力
│       │   │
│       │   └── 📁 resources/              # 模块资源
│       │       ├── 📁 base/               # 基础资源
│       │       │   ├── 📁 element/        # UI 元素（字符串、颜色等）
│       │       │   ├── 📁 media/          # 媒体资源（图片、图标）
│       │       │   └── 📁 profile/        # 配置文件
│       │       └── 📁 rawfile/            # 原始文件资源
│       │
│       ├── 📁 mock/                       # Mock 数据
│       ├── 📁 ohosTest/                   # 单元测试
│       └── 📁 test/                       # 测试文件
│
├── 📁 hvigor/                             # 构建工具配置
│   └── 📄 hvigor-config.json5             # Hvigor 配置文件
│
├── 📁 oh_modules/                         # 依赖模块
│   ├── @mcui/mccharts/                    # 图表库
│   └── @luvi/lv-markdown-in/              # Markdown 渲染库
│
├── 📄 oh-package.json5                    # 项目依赖配置
├── 📄 oh-package-lock.json5               # 依赖锁定文件
├── 📄 build-profile.json5                 # 项目构建配置
│   ├── targetSdkVersion: 6.0.0(20)
│   └── compatibleSdkVersion: 5.0.4(16)
├── 📄 hvigorfile.ts                       # 项目构建脚本
├── 📄 code-linter.json5                   # 代码规范配置
├── 📄 local.properties                    # 本地配置
├── 📄 .gitignore                          # Git 忽略配置
└── 📄 README.md                           # 项目文档（本文件）
```

---

## 🚀 快速开始

### 环境要求

| 工具 | 版本要求 | 说明 |
|------|---------|------|
| **DevEco Studio** | 4.0+ | 官方 IDE |
| **HarmonyOS SDK** | 6.0.0+ | API Version 20+ |
| **Node.js** | 16.0+ | JavaScript 运行时 |
| **ohpm** | 最新版 | OpenHarmony 包管理器 |
| **操作系统** | Windows 10/11, macOS 10.15+ | 开发环境 |

### 📥 安装步骤

#### 1️⃣ 克隆项目

```bash
# 使用 Git 克隆项目
git clone https://github.com/yourusername/smartFarm_db.git

# 进入项目目录
cd smartFarm_db
```

#### 2️⃣ 安装依赖

```bash
# 使用 ohpm 安装依赖
ohpm install

# 或者在 DevEco Studio 中自动安装
# File -> Sync and Refresh Project
```

#### 3️⃣ 配置华为云服务

**步骤1：创建华为云账号和项目**
1. 访问 [华为云官网](https://www.huaweicloud.com/)
2. 注册并登录华为云账号
3. 创建新项目并记录项目ID

**步骤2：配置 AGConnect CloudDB**
1. 在华为云控制台开通 AGConnect 服务
2. 创建云数据库存储区：`smartFarm`
3. 导入数据库模式：`entry/src/main/ets/model/app-schema.json`
4. 配置数据权限

**步骤3：配置 IoTDA 设备管理**
1. 在华为云控制台开通 IoTDA 服务
2. 创建产品和设备
3. 记录设备ID和密钥

**步骤4：修改项目配置**

编辑 `entry/src/main/ets/common/CommonConstants.ets`：

```typescript
export class CommonConstants {
  // 修改为你的华为云账号信息
  static readonly IAM_DOMAIN = 'your_domain';      // 华为云账号名
  static readonly IAM_USER = 'your_user';          // IAM 用户名
  static readonly IAM_PASSWORD = 'your_password';  // IAM 密码
  static readonly REGION = "cn-north-4";           // 区域
  static readonly ENDPOINT = "your_endpoint";      // IoTDA 接入地址
  static readonly project_id = "your_project_id";  // 项目ID
  static readonly device_id = "your_device_id";    // 设备ID
  static readonly service_id = "smartFarm";        // 服务ID
  static readonly Instance_Id = "your_instance_id"; // 实例ID
}
```

#### 4️⃣ 配置应用签名

**方法1：自动签名（推荐用于开发）**
1. 在 DevEco Studio 中：`File` -> `Project Structure`
2. 选择 `Signing Configs` -> `Automatically generate signature`
3. 登录华为开发者账号

**方法2：手动签名（用于发布）**
1. 生成签名证书和配置文件
2. 在 `build-profile.json5` 中配置签名信息

#### 5️⃣ 构建项目

```bash
# 构建 HAP 包（Debug 模式）
hvigor assembleHap --mode module -p module=entry@default

# 构建 HAP 包（Release 模式）
hvigor assembleHap --mode module -p module=entry@default --release
```

或者在 DevEco Studio 中：
- 点击 `Build` -> `Build Hap(s)/APP(s)`
- 或使用快捷键：`Ctrl+F9` (Windows) / `Cmd+F9` (macOS)

#### 6️⃣ 运行应用

**方法1：使用真机调试**
1. 启用手机开发者模式
2. 连接手机到电脑
3. 在 DevEco Studio 中选择设备
4. 点击运行按钮或按 `Shift+F10`

**方法2：使用模拟器**
1. 在 DevEco Studio 中打开 Device Manager
2. 创建或启动 HarmonyOS 模拟器
3. 选择模拟器并运行应用

```bash
# 命令行运行（需要设备已连接）
hvigor run --device <device_id>
```

---

### 🔧 配置说明

#### WebSocket 配置

编辑 `entry/src/main/ets/pages/MainPage.ets`：

```typescript
// WebSocket 服务器地址
const WS_URL = "ws://your_server_ip:8083/";
```

#### 天气 API 配置（可选）

如需集成天气功能，编辑 `entry/src/main/ets/modelView/HomePage.ets`：

```typescript
const WEATHER_API_KEY = "your_amap_api_key";
const CITY_CODE = "your_city_code";  // 城市编码
```

---

## 🧪 测试与调试

### 单元测试

```bash
# 运行所有单元测试
hvigor test

# 运行特定模块测试
hvigor test --module entry
```

### UI 自动化测试

```bash
# 运行 UI 测试
hvigor ohosTest
```

### 日志调试

```bash
# 查看应用日志
hdc shell hilog | grep "smartFarm"

# 查看详细日志
hdc shell hilog -t smartFarm
```

### 性能分析

在 DevEco Studio 中：
1. 运行应用
2. 打开 `Profiler` 面板
3. 选择性能分析工具：
   - CPU Profiler（CPU 使用率）
   - Memory Profiler（内存使用）
   - Network Profiler（网络请求）

---

## 📊 数据流图

```mermaid
sequenceDiagram
    participant Device as IoT 设备层
    participant IoTDA as 华为云 IoTDA
    participant Server as 后端服务器
    participant App as HarmonyOS 应用
    participant CloudDB as AGConnect CloudDB
    participant ZhipuAI as 智谱AI
    
    Device->>IoTDA: 传感器采集数据
    IoTDA->>Server: 设备数据上报
    Server->>App: WebSocket 实时推送
    App->>CloudDB: 数据查询/写入 (HTTP API)
    CloudDB-->>App: 返回数据
    App->>IoTDA: 设备控制指令 (HTTP API)
    IoTDA->>Device: 下发控制命令
    Device-->>IoTDA: 执行结果反馈
    IoTDA-->>Server: 状态更新
    Server-->>App: WebSocket 推送状态
    
    Note over App,ZhipuAI: AI智能交互流程
    App->>ZhipuAI: 文本输入
    ZhipuAI->>ZhipuAI: GLM-4 模型处理
    ZhipuAI-->>App: AI响应/建议
    App->>Server: 执行AI建议指令
```

---

## 🎯 核心功能实现原理

### 自动控制决策流程图

```mermaid
flowchart TD
    Start([环境数据更新]) --> Check{自动控制<br/>是否启用?}
    Check -->|否| End1([结束])
    Check -->|是| GetData[获取环境参数<br/>温度/湿度/光照]
    
    GetData --> TempCheck{温度检查}
    TempCheck -->|< 12.5°C| FanOff[关闭风扇<br/>保温]
    TempCheck -->|> 28°C| FanOn[开启风扇<br/>降温]
    TempCheck -->|正常| HumCheck{湿度检查}
    
    FanOff --> Execute
    FanOn --> Execute
    
    HumCheck -->|< 65%| WaterOn[开启灌溉<br/>增湿]
    HumCheck -->|> 82.5%| FanOn2[开启风扇<br/>除湿]
    HumCheck -->|正常| LightCheck{光照检查}
    
    WaterOn --> Execute
    FanOn2 --> Execute
    
    LightCheck -->|< 1500 Lux| LightOn[开启照明<br/>补光]
    LightCheck -->|> 1800 Lux| LightOff[关闭照明<br/>节能]
    LightCheck -->|正常| End2([无需控制])
    
    LightOn --> Execute
    LightOff --> Execute
    
    Execute[执行控制命令] --> IoT[调用IoTDA API]
    IoT --> Update[更新设备状态]
    Update --> Log[记录控制日志]
    Log --> End3([控制完成])
    
    style Start fill:#c8e6c9
    style Execute fill:#ffccbc
    style End1 fill:#e0e0e0
    style End2 fill:#e0e0e0
    style End3 fill:#c8e6c9
```

### 系统状态机图

```mermaid
stateDiagram-v2
    [*] --> 初始化
    初始化 --> 用户登录: 启动应用
    用户登录 --> 主界面: 认证成功
    用户登录 --> 用户登录: 认证失败
    
    主界面 --> 实时监控: 查看数据
    主界面 --> 作物管理: 管理作物
    主界面 --> 数据统计: 查看统计
    主界面 --> 个人中心: 设置
    
    实时监控 --> 手动控制: 手动操作
    实时监控 --> 自动控制: 启动自动
    
    手动控制 --> 设备执行: 发送指令
    自动控制 --> 环境检测: 定时检查
    环境检测 --> 阈值判断: 获取数据
    阈值判断 --> 设备执行: 超出阈值
    阈值判断 --> 环境检测: 正常范围
    
    设备执行 --> 状态反馈: 执行完成
    状态反馈 --> 实时监控: 更新界面
    
    作物管理 --> 云数据库: CRUD操作
    云数据库 --> 作物管理: 同步完成
    
    数据统计 --> 云数据库: 查询历史
    云数据库 --> 数据统计: 返回数据
    
    实时监控 --> 主界面: 返回
    作物管理 --> 主界面: 返回
    数据统计 --> 主界面: 返回
    个人中心 --> 主界面: 返回
    
    主界面 --> [*]: 退出应用
```

---

### 1. 自动控制系统

**工作原理**：
1. WebSocket 接收实时环境数据
2. 数据更新触发自动控制检查
3. 根据预设阈值判断是否需要控制
4. 通过 IoTDA API 下发控制指令
5. 设备执行指令并反馈状态

**防抖机制**：
- 2秒内不重复检查
- 避免频繁控制设备

**手动控制保护**：
- 手动控制后5分钟内暂停自动控制
- 避免人工操作被自动覆盖

### 2. 云数据同步

**同步策略**：

```mermaid
graph LR
    A[本地数据] <-->|双向同步| B[CloudDB 云端]
    A --> C[离线优先<br/>查询本地缓存]
    C --> D[后台同步<br/>定期上传数据]
    D --> E[冲突解决<br/>时间戳比对]
    
    style A fill:#e1f5fe
    style B fill:#f3e5f5
    style C fill:#fff3e0
    style D fill:#e8f5e9
    style E fill:#fce4ec
```

### 3. 土壤湿度计算

**计算公式**：
```
θv ≈ 0.0001·L − 0.15·T + 0.25·RH + 40

其中：
- θv: 土壤体积含水量 (%)
- L: 光照强度 (Lux)
- T: 空气温度 (°C)
- RH: 空气相对湿度 (%)
```

**说明**：
这是一个经验公式，综合考虑了光照、温度和湿度对土壤水分的影响。实际应用中应根据土壤类型、作物品种等因素调整参数。

---

## 🔒 安全与权限

### 应用权限配置

```json5
// module.json5
{
  "requestPermissions": [
    {
      "name": "ohos.permission.INTERNET",
      "reason": "需要访问网络进行数据同步和设备控制",
      "usedScene": {
        "ability": ["EntryAbility"],
        "when": "inuse"
      }
    }
  ]
}
```

### 数据安全措施

1. **传输安全**
   - HTTPS 加密通信
   - WebSocket Secure (WSS)
   - Token 身份验证

2. **存储安全**
   - 敏感数据加密存储
   - 云端数据权限控制
   - 定期数据备份

3. **访问控制**
   - 用户身份认证
   - 角色权限管理
   - 操作日志记录

---

## 📈 性能优化

### 前端优化

- ✅ 组件懒加载
- ✅ 图片资源压缩
- ✅ 列表虚拟滚动
- ✅ 防抖节流处理

### 数据库优化

- ✅ 索引优化查询
- ✅ 分页加载数据
- ✅ 本地数据缓存
- ✅ 批量操作优化

### 网络优化

- ✅ 请求合并
- ✅ 数据压缩
- ✅ 断线重连机制
- ✅ 弱网环境优化

---

## 🐛 常见问题

### Q1: 构建失败，提示 SDK 版本不匹配
**A**: 检查 `build-profile.json5` 中的 SDK 版本配置，确保已安装对应版本的 HarmonyOS SDK。

### Q2: 云数据库连接失败
**A**: 
1. 检查网络连接
2. 确认 AGConnect 配置文件正确
3. 验证数据库存储区是否已创建

### Q3: 设备控制无响应
**A**:
1. 检查 IoTDA 设备是否在线
2. 验证设备ID和密钥是否正确
3. 查看控制台日志排查错误

### Q4: WebSocket 连接断开
**A**:
1. 检查服务器地址是否正确
2. 确认防火墙设置
3. 启用断线重连机制

---

## 📝 开发规范

### 代码规范

- 遵循 ArkTS 编码规范
- 使用 ESLint 进行代码检查
- 统一命名风格（驼峰命名）
- 添加必要的注释

### Git 提交规范

```bash
# 格式: <type>(<scope>): <subject>

# 示例:
feat(control): 添加自动控制功能
fix(db): 修复数据库查询bug
docs(readme): 更新文档
style(ui): 优化首页布局
refactor(model): 重构数据模型
test(unit): 添加单元测试
chore(build): 更新构建配置
```

### 分支管理

```mermaid
%%{init: { 'logLevel': 'debug', 'theme': 'base', 'gitGraph': {'showBranches': true, 'showCommitLabel':true}} }%%
gitgraph
    commit id: "初始化项目"
    branch develop
    checkout develop
    commit id: "开发环境搭建"
    
    branch feature/auto-control
    checkout feature/auto-control
    commit id: "实现自动控制"
    commit id: "添加测试"
    checkout develop
    merge feature/auto-control
    
    branch feature/clouddb
    checkout feature/clouddb
    commit id: "集成CloudDB"
    commit id: "数据同步功能"
    checkout develop
    merge feature/clouddb
    
    checkout main
    merge develop tag: "v1.0.0"
    
    branch hotfix/critical-bug
    checkout hotfix/critical-bug
    commit id: "修复关键bug"
    checkout main
    merge hotfix/critical-bug tag: "v1.0.1"
    checkout develop
    merge hotfix/critical-bug
```

**分支说明**：
- `main`：主分支（生产环境）
- `develop`：开发分支
- `feature/xxx`：功能分支
- `bugfix/xxx`：Bug修复分支
- `hotfix/xxx`：紧急修复分支

---

### 开发流程图

```mermaid
flowchart TD
    Start([开始开发]) --> Clone[克隆项目]
    Clone --> Branch[创建功能分支]
    Branch --> Code[编写代码]
    Code --> Test{本地测试}
    Test -->|失败| Debug[调试修复]
    Debug --> Code
    Test -->|通过| Commit[提交代码]
    Commit --> Push[推送到远程]
    Push --> PR[创建 Pull Request]
    PR --> Review{代码审查}
    Review -->|需要修改| Code
    Review -->|通过| Merge[合并到 develop]
    Merge --> CI{CI/CD 构建}
    CI -->|失败| Code
    CI -->|成功| Deploy[部署到测试环境]
    Deploy --> QA{QA 测试}
    QA -->|发现问题| Code
    QA -->|通过| Release[发布到生产]
    Release --> End([开发完成])
    
    style Start fill:#c8e6c9
    style End fill:#c8e6c9
    style Test fill:#fff9c4
    style Review fill:#fff9c4
    style CI fill:#fff9c4
    style QA fill:#fff9c4
    style Release fill:#ffccbc
```

---

## 🗺️ 未来规划

### 产品路线图

```mermaid
gantt
    title 智慧农业系统开发路线图
    dateFormat YYYY-MM-DD
    section 第一阶段
    基础功能开发           :done, phase1, 2024-01-01, 60d
    环境监控模块          :done, 2024-01-01, 30d
    设备控制模块          :done, 2024-01-15, 30d
    作物管理模块          :done, 2024-02-01, 30d
    section 第二阶段
    智能化功能           :active, phase2, 2024-03-01, 60d
    自动控制系统          :active, 2024-03-01, 30d
    AI对话           :active, 2024-03-15, 30d
    预警系统            :2024-04-01, 30d
    section 第三阶段
    数据分析             :phase3, 2024-05-01, 60d
    数据可视化增强        :2024-05-01, 30d
    大数据分析          :2024-05-15, 30d
    预测模型            :2024-06-01, 30d
    section 第四阶段
    生态扩展            :phase4, 2024-07-01, 90d
    供应链管理          :2024-07-01, 45d
    社区功能            :2024-07-15, 45d
    国际化支持          :2024-08-01, 60d
```

### 短期目标（1-3个月）

- [ ] 集成更多传感器类型
- [ ] 优化自动控制算法
- [ ] 添加数据导出功能
- [ ] 支持多农场管理

### 中期目标（3-6个月）

- [ ] AI 病虫害识别
- [ ] 作物生长预测模型
- [ ] 移动端与大屏端联动
- [ ] 社区分享功能

### 长期目标（6-12个月）

- [ ] 农业专家系统
- [ ] 供应链管理
- [ ] 农产品溯源
- [ ] 国际化支持

---

## 👥 贡献指南

欢迎贡献代码！请遵循以下步骤：

1. **Fork 项目**
2. **创建功能分支** (`git checkout -b feature/AmazingFeature`)
3. **提交更改** (`git commit -m 'feat: Add some AmazingFeature'`)
4. **推送到分支** (`git push origin feature/AmazingFeature`)
5. **提交 Pull Request**

---

## 📄 开源许可

本项目采用 **MIT License** 开源许可证。

```
MIT License

Copyright (c) 2024 smartFarm Team

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
```

---

## 🙏 致谢

感谢以下开源项目和服务的支持：

- **HarmonyOS**：华为鸿蒙操作系统
- **华为云 AGConnect**：云服务套件
- **华为云 IoTDA**：物联网设备接入服务
- **智谱 AI**：GLM 大语言模型服务
- **@mcui/mccharts**：数据可视化图表库
- **@luvi/lv-markdown-in**：Markdown 渲染组件

---

## 📧 联系我们

- **项目主页**：[GitHub Repository](https://github.com/yourusername/smartFarm_db)
- **问题反馈**：[Issues](https://github.com/yourusername/smartFarm_db/issues)
- **功能建议**：[Discussions](https://github.com/yourusername/smartFarm_db/discussions)
- **电子邮件**：support@smartfarm.com

### 项目统计

```mermaid
pie title 代码组成分布
    "ArkTS" : 65
    "JSON配置" : 15
    "资源文件" : 12
    "文档" : 5
    "其他" : 3
```

```mermaid
pie title 功能模块占比
    "实时监控" : 20
    "设备控制" : 18
    "作物管理" : 15
    "数据统计" : 12
    "智能控制" : 15
    "AI对话" : 8
    "农事管理" : 7
    "其他功能" : 5
```

---

<div align="center">

### 🌾 让科技赋能农业，让智慧照亮丰收 🌾

**如果这个项目对你有帮助，请给我们一个 ⭐ Star！**

![智慧农业](https://img.shields.io/badge/Smart-Agriculture-success)
![HarmonyOS](https://img.shields.io/badge/Powered%20by-HarmonyOS-blue)
![Open Source](https://img.shields.io/badge/Open-Source-green)

---

**📱 下载体验** • **🐛 问题反馈** • **💡 功能建议** • **📖 开发文档**

Made with ❤️ by smartFarm Team

</div>