# 更新日志（Changelog）

本项目所有显著变更均记录在此文件中。格式参考 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)。

**版本策略**：采用 **1.x 顺延** —— 每个开发批次或里程碑递增 0.1（`1.0 → 1.1 → 1.2 …`），每个版本对应一个 git tag；文档优化等无代码变更的批次同样占用版本号；自本版起 `AppScope/app.json5` 的 `versionName` / `versionCode` 随版本同步更新。

## [1.7] - 2026-11-23

弹球游戏玩法重构：连击计分 + 关卡制弹珠台 + 每日挑战（方案一 / 二 / 三一次性落地）。

### 新增

- **连击 Combo 计分**：2 秒窗口内连续击碎圆点形成连击，得分 = 基础分 × 连击数（上限 ×8），连击徽标按档位变色（蓝 → 橙 → 红）；
- **关卡模式（Peggle 弹珠台）**：拖动瞄准 + 引导线、松手发球；击碎全部圆点过关，剩余球折算奖励分（200 分/球）；关卡布局由固定种子经 LCG 确定性生成（网格 / 菱形 / 圆环三种模式），球速随关卡递增、用球数递减；失败可重试本关（累计分保留）；
- **每日挑战**：以当日日期为种子生成同题关卡，记录今日最佳，破纪录时结算页展示「新纪录！」；
- **战绩持久化**：最高分 / 最高关卡 / 今日最佳经 `Preferences` 本地存储；
- 新增分层文件：`GameConfig` / `GameStorageKeys`（常量与存储键收敛）、`GameScoreStore`（战绩存取）、`SeededRandom`（LCG 确定性随机 + 日期工具）、`Peg` / `LevelGenerator`（关卡数据模型与生成器）。

### 变更

- **BallGamePage 整体重构**：游戏由「自由弹跳碰撞计数」升级为「菜单 / 进行中 / 结算」状态机；原「发球 / +1 球 / 碰撞计数」玩法由「瞄准发球 / 圆点 / 连击」取代；
- 「关灯」开关移至底部控制栏，明暗双主题适配全部新元素（圆点 / 引导线 / 面板）；
- `AppScope/app.json5`：versionName 1.6.0 → **1.7.0**，versionCode 1060000 → 1070000。

## [1.6] - 2026-11-21

确立项目初始结构规范：工程文件夹与 `docs/` 文档包按项目类型统一命名。

### 变更

- **目录命名规范确立**（业主 2026-11-21 指令）：根目录工程文件夹 —— 前端 `web/`、后端 `server/`、鸿蒙移动端 `harmony/`；`docs/` 文档包下按同规范分同名文件夹 —— `docs/web/`、`docs/server/`、`docs/harmony/`（各项目架构与设计文档放 `docs/<项目名>/`，与工程文件夹一一对应）；
- `docs/architecture.md` 迁移至 **`docs/harmony/architecture.md`**（git rename 保留历史），内部相对链接与目录规范表格同步更新；
- README 文档导航 / 目录结构、HANDOVER 决策表与进度快照同步新路径；
- `AppScope/app.json5`：versionName 1.5.0 → **1.6.0**，versionCode 1050000 → 1060000。

## [1.5] - 2026-11-21

移动端目录更名 `mobile/` → `harmony/`，并修复 DevEco Studio 打开工程识别问题。

### 变更

- **`mobile/` 目录整体更名为 `harmony/`**（git rename 保留历史），工程名与平台对齐，与未来 `web/`、`server/` 命名规范保持一致；
- README / docs/architecture.md / HANDOVER 中全部 `mobile/` 引用同步为 `harmony/`；
- `AppScope/app.json5`：versionName 1.4.0 → **1.5.0**，versionCode 1040000 → 1050000。

### 修复

- **DevEco Studio 打开工程提示「无法识别鸿蒙工程」**：v1.4 工程迁入子目录后，仓库根目录残留的旧 `.idea/` 工作区缓存（未纳入 git）会使 DevEco 误将根目录当作可打开工程，直接打开根目录即报错。已清理该残留缓存，并在文档中显式标注 **DevEco Studio 必须打开 `harmony/` 子目录**（根目录仅存放文档，不含 build-profile.json5 等工程标志文件）。

## [1.4] - 2026-11-21

目录规范对齐（参考 mark-reading 仓库结构）：根级文档三件套 + 平台工程子目录。

### 变更

- **HarmonyOS 工程整体迁入 `mobile/`**（AppScope、entry、hvigor 构建体系、构建脚本与配置，git 历史保留为 rename）；
- **HANDOVER.md 从 `docs/` 移至仓库根级**，与 README.md / CHANGELOG.md 并列；
- **`.gitignore` 拆分**：根级保留通用忽略规则（macOS / IDE），HarmonyOS 专用规则随工程保留在 `mobile/.gitignore`；
- README 同步新目录结构、构建命令（需先进入 `mobile/`）与文档导航；
- `AppScope/app.json5`：versionName 1.3.0 → **1.4.0**，versionCode 1030000 → 1040000。

### 新增

- **`docs/architecture.md`**：仓库目录规范说明、mobile/ 工程内部架构（路由体系 / 分层 / 弹球游戏）、构建方式与版本管理约定。

## [1.3] - 2026-11-21

功能收敛：确立项目主体（弹球小游戏 + 开关灯作业入口），移除全部无关示例。

### 移除

- **12 个示例页面**：页面生命周期（`LifecyclePageA/B`）、路由示例（push/replace、返回、参数传递共 6 页）、AppStorage 状态共享（3 页）、网络请求（`AxiosPage`）；
- **首页持久化计数器**（PersistentStorage 演示，含 `AppConstants` 常量类）；
- **@ohos/axios 依赖** 与 **`ohos.permission.INTERNET`** 权限声明；
- 未使用图片资源 `icon_back.png`。

### 变更

- 首页简化为双入口启动器（开关灯 / 弹球游戏）；
- 路由表（`router_map.json`）、`RouteName`、`DemoConfig` 同步收敛至 2 条路由；
- `AppScope/app.json5` 版本号与 git 版本策略对齐：`versionName` 1.0.0 → **1.3.0**，`versionCode` 1000000 → 1030000（此后每版同步）；
- **确立弹球游戏发展方向**：纯代码绘制、不导入图片资源，玩法向有目标的关卡制演进（路线图见 `docs/HANDOVER.md`）。

## [1.2] - 2026-11-20

文档体系优化（无代码变更）。

### 变更

- **README（项目说明文档）重构**：
  - 新增「文档导航」章节，明确 README / CHANGELOG / HANDOVER 三份文档的定位与入口；
  - 新增「版本策略」章节，确立 1.x 顺延规则；
  - 新增「开发工作流」章节（静态检查 → 构建 → 运行的标准命令链与批次收尾动作）；
  - 「新增页面步骤」补充可直接复制的标准页面模板（含取栈、取参写法）；
  - 新增「开发约定」章节（V1/V2 状态管理不混用、取值收敛到常量、ArkTS 硬约束、路由禁用项）。
- **CHANGELOG（变更记录文档）**：头部补充版本策略说明。
- **HANDOVER（开发记录文档）优化**：问题清单改为带解决状态表格（第一批 5 项标记已解决、第二批 2 项待办）、第一批计划归档、新增 Demo 标准流程与 README 同步为 4 步、进度快照补记本批次。

## [1.1] - 2026-11-20

第一批架构重构：**行为不变，纯结构调整**，为可持续迭代打基础。

### 新增

- 新建 `common/` 共享层：
  - `theme/AppTheme`：颜色 / 字号 / 间距等设计常量，唯一取色来源；
  - `constants/AppConstants`：存储 key 等应用级常量；
  - `constants/RouteName`：全部路由名常量（`class` + `static readonly`）；
  - `components/DemoCard`：通用菜单卡片组件。
- 新建 `model/` 数据层：
  - `DemoMenuItem`：菜单项模型（从 `Index.ets` 内抽离）；
  - `DemoConfig`：菜单单一数据源 —— 新增 Demo 只需改这里 + `router_map.json`，**不再需要改 `Index.ets`**。
- 新建 `docs/HANDOVER.md` 工作交接文档（项目背景、决策记录、实施计划、技术事实）。

### 变更

- 首页 `Index.ets` 改为读取 `DemoConfig` 渲染菜单，壳层样式完全主题化，瘦身约 60 行；
- 全部页面路由跳转（`pushPathByName` / `replacePathByName`）改用 `RouteName` 常量，消除路由魔法字符串；
- 各页面通用色值（主色、文字色、页面背景色等）统一替换为 `AppTheme` 主题常量；Demo 专属样式保留不强改；
- `CHANGELOG.md`（本文件）建立，README 同步更新架构说明与新增页面流程。

### 修复

- 拆分持久化存储键，修复两个功能互相干扰的缺陷：首页持久化计数与 AppStorage 示例原先共用 `count` 键，打开 `AppStoragePageOne` 会把首页计数重置为 0。现拆分为 `AppConstants.PERSIST_COUNT_KEY`（`persistCount`）与 `AppConstants.STORAGE_DEMO_COUNT_KEY`（`storageDemoCount`）。

## [1.0] - 2026-11-20

存量功能基线：完成 Navigation 系统路由表迁移，功能可用，作为后续重构的对照点。

### 变更

- 路由体系从已弃用的 `@ohos.router` 迁移到 `Navigation` + `NavPathStack` + 系统路由表（`router_map.json`）：
  - `main_pages.json` 仅注册首页 `pages/Index`（唯一 `@Entry`）；
  - 其余 14 个页面改为 `NavDestination` 根节点 + `@Builder` 导出，由 `module.json5` 声明的 `"routerMap": "$profile:router_map"` 统一管理；
  - 页面间跳转 / 返回 / 参数传递全部走 `pathStack`。

### 功能清单（基线时点）

- 开关灯、弹球小游戏（`@ComponentV2` + `@ObservedV2`/`@Trace`）、网络请求（axios）、页面生命周期、路由示例（push / replace / back / params）、AppStorage 状态共享、首页持久化计数。
