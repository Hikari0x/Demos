# Demos — HarmonyOS 学习示例项目

一个基于 ArkTS / ArkUI 的 HarmonyOS 应用示例项目，涵盖路由导航、页面生命周期、状态管理、网络请求等常见开发场景，并包含一个完整的弹球小游戏示例。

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
- **网络**：[@ohos/axios](https://ohpm.openharmony.cn/#/cn/detail/@ohos%2Faxios) ^2.2.0
- **构建**：hvigor
- **测试**：@ohos/hypium + @ohos/hamock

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

## 功能模块

| 模块 | 路由名 | 页面路径 | 说明 |
|---|---|---|---|
| 首页 | — | `pages/Index` | Navigation 宿主（唯一 `@Entry`），含 PersistentStorage 持久化计数及各示例导航菜单 |
| 开关灯 | `LightPage` | `pages/light/LightPage` | `@State` 状态驱动、Image/Button 基础组件 |
| 弹球小游戏 | `BallGamePage` | `pages/ballgame/BallGamePage` | 见下文 |
| 网络请求 | `AxiosPage` | `pages/network/AxiosPage` | axios 发起 HTTP 请求及错误处理 |
| 页面生命周期 | `LifecyclePageA` / `LifecyclePageB` | `pages/lifecycle/` | `aboutToAppear` / `onShown` / `onBackPressed` 等生命周期回调观察 |
| 路由 — push & replace | `RouterPushReplacePage` → `RouterPushReplaceTargetPage` | `pages/router/` | `pushPathByName` / `replacePathByName` 用法 |
| 路由 — 返回 | `RouterBackFromPage` → `RouterBackToPage` | `pages/router/` | `pop` 及页面间返回 |
| 路由 — 参数传递 | `RouterParamsStartPage` → `RouterParamsEndPage` | `pages/router/` | 跳转携带与接收参数（`ctx.pathInfo.param`） |
| AppStorage | `AppStoragePageOne` ~ `AppStoragePageThree` | `pages/storage/` | `AppStorage` 跨页面共享应用级状态 |

### 弹球小游戏

- 点击「发球」，白球从底部中央出口以随机角度射出；
- 球撞击四周边界反弹并计入碰撞数；
- 球回到底部中央出口时消失，全部消失即本轮结束；
- 屏幕中央实时显示**累计碰撞总数**与**本轮碰撞数**（总数跨轮累计）；
- 「+1 球」最多同时 8 个球，球与球碰撞后随机弹开，同样计分；
- 右上角「关灯」：场景变暗、球体变黑并保留微光描边，可随时切换。

实现要点：`@ComponentV2` + `@ObservedV2`/`@Trace` 驱动球体位置刷新，`setInterval` 16ms 定时器驱动物理循环（碰撞检测、边界反弹、出口回收）。

## 目录结构

```
Demos
├── AppScope/                     # 应用级配置与资源
│   └── app.json5                 # bundleName: com.example.demos
├── docs/
│   └── HANDOVER.md               # 工作交接文档（背景/决策/计划/技术事实）
├── entry/                        # 主模块（唯一 HAP 模块）
│   ├── src/main/ets/
│   │   ├── entryability/         # EntryAbility 入口
│   │   ├── common/               # 共享层（组件/常量/主题）
│   │   ├── model/                # 数据层（菜单模型与单一数据源）
│   │   └── pages/                # 全部页面，按功能域分目录
│   │       ├── Index.ets         # 首页（应用入口）
│   │       ├── ballgame/         # 弹球小游戏
│   │       ├── light/            # 开关灯示例
│   │       ├── lifecycle/        # 页面生命周期示例
│   │       ├── network/          # 网络请求示例（axios）
│   │       ├── router/           # 路由示例（push/replace/back/params）
│   │       └── storage/          # AppStorage 状态共享示例
│   ├── src/main/resources/
│   │   ├── base/profile/main_pages.json   # @Entry 页面注册表（仅首页 Index）
│   │   ├── base/profile/router_map.json   # 系统路由表（NavDestination 页面注册）
│   │   └── base/media/                    # 图片资源
│   └── src/ohosTest/             # 单元测试
├── build-profile.json5           # 签名、SDK 版本、模块配置
├── oh-package.json5              # 依赖（@ohos/axios 等）
├── CHANGELOG.md                  # 更新日志（按版本记录）
└── hvigorfile.ts                 # 构建脚本入口
```

## 快速开始

### 方式一：DevEco Studio

1. 使用 DevEco Studio 打开项目根目录；
2. 等待 ohpm 自动安装依赖（或手动执行 `ohpm install`）；
3. 连接真机或启动模拟器，配置签名（File → Project Structure → Signing Configs）；
4. 点击 Run 运行。

### 方式二：命令行

```bash
# 安装依赖
ohpm install

# 构建 debug 包
hvigorw assembleHap --mode module -p product=default

# 或使用 devecocli 一键构建 / 运行
devecocli build
devecocli run
```

## 新增页面步骤

1. 在 `entry/src/main/ets/pages/` 下按功能域建目录并创建 `.ets` 页面文件：去掉 `@Entry`，`build()` 根节点为 `NavDestination`，并在文件末尾导出 `@Builder export function XxxBuilder(): void { XxxPage() }`；
2. 在 `entry/src/main/resources/base/profile/router_map.json` 中登记一条：`name`（路由名，与 `RouteName` 常量保持一致）、`pageSourceFile`（页面文件路径）、`buildFunction`（Builder 函数名）；
3. 在 `entry/src/main/ets/common/constants/RouteName.ets` 中新增对应路由名常量；
4. 在 `entry/src/main/ets/model/DemoConfig.ets` 的 `MENU_ITEMS` 中追加一条菜单项（引用 `RouteName` 常量）—— **不需要改 `Index.ets`**；
5. 目标页在 `NavDestination().onReady((ctx: NavDestinationContext) => {...})` 中通过 `ctx.pathStack` 取栈、`ctx.pathInfo.param` 取参。

> 说明：仅首页 `pages/Index` 保留 `@Entry` 并在 `main_pages.json` 注册，其余页面均由 Navigation 系统路由表管理；`Index.ets` 只负责读取 `DemoConfig` 渲染菜单。

## 权限说明

| 权限 | 用途 |
|---|---|
| `ohos.permission.INTERNET` | 网络请求示例（axios）访问网络 |

已在 `entry/src/main/module.json5` 的 `requestPermissions` 中声明。

## 测试

测试用例位于 `entry/src/ohosTest/`，基于 hypium 框架，可在 DevEco Studio 中运行或在真机/模拟器上执行。
