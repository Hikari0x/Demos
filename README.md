# Demos — HarmonyOS 学习示例项目

一个基于 ArkTS / ArkUI 的 HarmonyOS 应用项目，主体是**弹球小游戏**（主发展方向，纯代码绘制、不导入图片资源），并保留**开关灯**示例作为课程作业入口。项目按可持续迭代的企业级工程结构组织，新功能接入只改配置与数据源，不动核心代码。

## 文档导航

| 文档 | 定位 |
|---|---|
| [README.md](README.md) | 项目说明文档（本文件）：项目是什么、怎么跑起来、怎么扩展 |
| [CHANGELOG.md](CHANGELOG.md) | 变更记录文档：按版本记录所有显著变更 |
| [HANDOVER.md](HANDOVER.md) | 开发记录文档：改造背景、已确认决策、实施计划与关键技术事实 |
| [docs/harmony/architecture.md](docs/harmony/architecture.md) | 架构说明：仓库目录规范（工程与 docs 文档文件夹按 web / server / harmony 命名）与 harmony/ 工程内部架构 |

## 版本策略

版本号采用 **1.x 顺延**：每个开发批次或里程碑递增 0.1（`1.0 → 1.1 → 1.2 …`），每个版本对应一个 git tag，文档优化等无代码变更的批次同样占用版本号。自 v1.3 起，`AppScope/app.json5` 的 `versionName` / `versionCode` 随版本同步更新。各版本内容详见 [CHANGELOG.md](CHANGELOG.md)。

## 环境要求

| 项 | 要求 |
|---|---|
| 操作系统 | HarmonyOS |
| SDK 版本 | HarmonyOS SDK 26.0.0（compatibleSdkVersion / targetSdkVersion 均为 26.0.0） |
| 开发工具 | DevEco Studio（推荐）或 Command Line Tools |
| 依赖管理 | ohpm |

## 技术栈

- **语言**：ArkTS（.ets）
- **UI 框架**：ArkUI 声明式范式（V1 `@Component` / V2 `@ComponentV2` 状态管理）
- **路由**：Navigation + NavPathStack 系统路由表（`router_map.json`），替代已弃用的 `@ohos.router`；路由名统一收敛到 `RouteName` 常量
- **构建**：hvigor
- **测试**：@ohos/hypium + @ohos/hamock

## 功能模块

| 模块 | 路由名 | 页面路径 | 说明 |
|---|---|---|---|
| 首页 | — | `pages/Index` | Navigation 宿主（唯一 `@Entry`），双入口启动器（开关灯 / 弹球游戏） |
| 开关灯 | `LightPage` | `pages/light/LightPage` | 课程作业：`@State` 状态驱动、Image/Button 基础组件 |
| 弹球小游戏 | `BallGamePage` | `pages/ballgame/BallGamePage` | 项目主体与发展方向，见下文 |

### 弹球小游戏

弹珠闯关玩法（v1.7 重构，原自由弹跳计数模式由关卡制取代）：

- **关卡模式**：拖动瞄准、松手发球，球在场地内反弹并击碎圆点，清除全部圆点即过关；每关 6 球（随关卡递减，最低 4 球），剩余球按 200 分/球折算奖励分；关卡由固定种子生成（网格 / 菱形 / 圆环三种布局），球速随关卡递增；
- **连击计分**：2 秒窗口内连续击碎圆点形成连击，得分 = 基础分 × 连击数（上限 ×8）；紫色圆点为双倍分；
- **每日挑战**：以当日日期为种子生成同题关卡，记录并显示今日最佳；
- **战绩持久化**：最高分 / 最高关卡 / 今日最佳通过 Preferences 本地存储；失败可「重试本关」（累计分保留）；
- 「关灯」切换明暗主题：场景变暗、球体与圆点保留微光描边。

实现要点：`@ComponentV2` + `@ObservedV2`/`@Trace` 驱动渲染；`setInterval` 16ms 固定步长物理（边界/圆点反弹、出口回收、连击窗口）；`SeededRandom`（LCG 确定性随机）驱动关卡与每日挑战生成；游戏常量收敛 `GameConfig`，存储键收敛 `GameStorageKeys`。

**发展方向**（v1.3 确立）：**纯代码绘制、不导入任何图片资源** —— 全部视觉由 ArkUI 图形能力（Shape 体系、渐变、阴影、粒子）实现。后续路线：打击感 Juice 包（粒子拖尾 + 震动 + 音效）、成就与皮肤收集。路线图见 [HANDOVER.md](HANDOVER.md)。

## 架构分层

```
entry/src/main/ets/
├── common/                 # 共享层
│   ├── components/         # 通用组件（DemoCard 菜单卡片）
│   ├── constants/          # 常量（AppConstants 存储 key、RouteName 路由名）
│   └── theme/              # 主题（AppTheme：颜色/字号/间距，唯一取色来源）
├── model/                  # 数据层
│   ├── DemoMenuItem.ets    # 菜单项模型
│   └── DemoConfig.ets      # 菜单单一数据源（新增 Demo 只改这里 + router_map）
└── pages/                  # 页面，按功能域分目录
```

关键机制：`RouteName` 常量 + `DemoConfig` 单一数据源。`router_map.json` 为 JSON 无法引用常量、保持手写，但路由名字符串与 `RouteName` 一一对应；`DemoConfig` 引用 `RouteName`，消除不同步风险。

## 目录结构

仓库根级文档 + 平台工程子目录（v1.4 起对齐 mark-reading 目录规范，v1.5 起 `mobile/` 更名为 `harmony/`，v1.6 确立工程与 docs 文档文件夹按 web / server / harmony 统一命名，详见 [docs/harmony/architecture.md](docs/harmony/architecture.md)）：

```
Demos
├── harmony/                       # HarmonyOS 工程（v1.5 起由 mobile/ 更名）
│   ├── AppScope/                  # 应用级配置（app.json5：包名 / versionName 与 git tag 同步）
│   ├── entry/                     # 唯一 HAP 模块
│   │   └── src/main/ets/
│   │       ├── entryability/      # EntryAbility 入口
│   │       ├── common/            # 共享层（组件 / 常量 / 主题）
│   │       ├── model/             # 数据层（菜单模型与单一数据源）
│   │       └── pages/             # Index（首页）/ ballgame（弹球游戏）/ light（开关灯）
│   ├── build-profile.json5        # 签名、SDK 版本、模块配置
│   ├── oh-package.json5           # 依赖
│   └── hvigorfile.ts              # 构建脚本入口
├── docs/
│   └── harmony/
│       └── architecture.md        # 架构说明（docs 文档包按项目分同名子目录：web / server / harmony）
├── README.md                      # 项目说明文档（本文件）
├── CHANGELOG.md                   # 变更记录文档
├── HANDOVER.md                    # 开发记录文档
└── .gitignore                     # 根级忽略规则（HarmonyOS 专用规则在 harmony/.gitignore）
```

## 快速开始

### 方式一：DevEco Studio

1. 使用 DevEco Studio 打开仓库内的 **`harmony/` 子目录**（v1.5 起工程位于该目录；**注意：直接打开仓库根目录会提示「无法识别鸿蒙工程」**，根目录仅存放文档，不含 build-profile.json5 等工程标志文件）；
2. 等待 ohpm 自动安装依赖（或手动执行 `ohpm install`）；
3. 连接真机或启动模拟器，配置签名（File → Project Structure → Signing Configs）；
4. 点击 Run 运行。

### 方式二：命令行

```bash
cd harmony

# 安装依赖
ohpm install

# 构建 debug 包
hvigorw assembleHap --mode module -p product=default

# 或使用 devecocli 一键构建 / 运行
devecocli build
devecocli run
```

## 开发工作流

以下命令均在 `harmony/` 目录内执行：

```bash
# 1. 静态检查：对本批次改动的全部 .ets 文件一次性执行（勿逐文件跑）
devecocli check arkts <改动的文件...>

# 2. 构建：必须成功才算批次完成
devecocli build

# 3. 运行到已连接的设备/模拟器（复用上一次构建产物）
devecocli run --skip-build
```

批次完成后同步三份文档（CHANGELOG 记版本、HANDOVER 更新进度快照），提交并按 1.x 顺延打 tag。

## 新增页面步骤

1. 在 `entry/src/main/ets/pages/` 下按功能域建目录，复制下方标准页面模板创建 `.ets` 文件；
2. 在 `entry/src/main/resources/base/profile/router_map.json` 中登记一条：`name`（路由名，与 `RouteName` 常量保持一致）、`pageSourceFile`（页面文件路径）、`buildFunction`（Builder 函数名）；
3. 在 `entry/src/main/ets/common/constants/RouteName.ets` 中新增对应路由名常量；
4. 在 `entry/src/main/ets/model/DemoConfig.ets` 的 `MENU_ITEMS` 中追加一条菜单项（引用 `RouteName` 常量）—— **不需要改 `Index.ets`**。

标准页面模板：

```ets
@Component
struct XxxPage {
  pathStack: NavPathStack = new NavPathStack()

  build() {
    NavDestination() {
      Column() {
        // 页面内容
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .title('页面标题')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack
      // 需要接收参数时：const params = context.pathInfo.param as XxxParams
    })
  }
}

@Builder
export function XxxPageBuilder(): void {
  XxxPage()
}
```

> 说明：仅首页 `pages/Index` 保留 `@Entry` 并在 `main_pages.json` 注册，其余页面均由 Navigation 系统路由表管理；`Index.ets` 只负责读取 `DemoConfig` 渲染菜单。

## 开发约定

- **状态管理**：V1（`@Component` + `@State`/`@StorageLink`…）与 V2（`@ComponentV2` + `@Local`/`@Trace`…）不得在同一个 struct 内混用；新增页面任选一代，整个 struct 保持一致；
- **取值收敛**：颜色/字号/间距一律走 `AppTheme`，路由名一律走 `RouteName`，存储 key 一律走 `AppConstants`，不再出现魔法字符串与硬编码色值；
- **ArkTS 硬约束**：`ForEach` 必须显式提供 key；对象字面量必须有显式类型；常量用 `class` + `static readonly`；禁 `any`/`unknown`、禁解构、泛型调用显式标参；
- **路由**：禁止再使用已弃用的 `@ohos.router`；不要再给 `Navigation` 挂 `.navDestination()` builder（与系统路由表互斥）。

## 权限说明

应用未申请任何敏感权限（v1.3 移除网络示例后，`requestPermissions` 已清空）。

## 测试

测试用例位于 `entry/src/ohosTest/`，基于 hypium 框架，可在 DevEco Studio 中运行或在真机/模拟器上执行。
