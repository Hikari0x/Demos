# 更新日志（Changelog）

本项目所有显著变更均记录在此文件中。格式参考 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，版本号遵循语义化版本（`v主.次`）。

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
