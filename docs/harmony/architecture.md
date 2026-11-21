# 架构说明（architecture）

> 本文档描述 Demos 仓库的目录规范与 harmony/ 工程的内部架构。版本路线见 [CHANGELOG.md](../../CHANGELOG.md)，开发记录与决策见 [HANDOVER.md](../../HANDOVER.md)。

## 1. 仓库结构（v1.4 对齐 mark-reading 目录规范；v1.5 起 `mobile/` 更名 `harmony/`；v1.6 确立工程与文档目录命名规范）

```
Demos/
├── harmony/         鸿蒙移动端工程（整体：AppScope / entry / hvigor 构建体系）
├── docs/            文档包（按项目分同名子目录）
│   └── harmony/     鸿蒙移动端文档（本文件）
├── README.md        项目说明文档
├── CHANGELOG.md     变更记录文档（按 1.x 版本记录）
├── HANDOVER.md      开发记录 / 交接文档（决策、进度、技术事实）
└── .gitignore       根级通用忽略规则（HarmonyOS 专用规则在 harmony/.gitignore）
```

### 目录命名规范（2026-11-21 业主确立）

| 项目类型 | 根目录工程文件夹 | docs/ 文档文件夹 |
|---|---|---|
| 前端项目 | `web/` | `docs/web/` |
| 后端项目 | `server/` | `docs/server/` |
| 鸿蒙移动端项目 | `harmony/` | `docs/harmony/` |

- 三份核心文档（README / CHANGELOG / HANDOVER）固定放仓库根级；
- 各项目架构与设计文档放 `docs/<项目名>/`，与根目录工程文件夹同名一一对应；
- `harmony/` 内保留原 HarmonyOS 专用 `.gitignore`（oh_modules / build / .hvigor 等）。

## 2. harmony/ 工程架构

```
harmony/
├── AppScope/app.json5        应用级配置（bundleName: com.example.demos、versionName 与 git tag 同步）
└── entry/                    唯一 HAP 模块
    └── src/main/
        ├── module.json5      模块配置（routerMap / mainPages 声明，无敏感权限）
        ├── resources/
        │   ├── base/profile/router_map.json   系统路由表（2 条路由）
        │   ├── base/profile/main_pages.json   @Entry 注册表（仅首页 Index）
        │   └── base/media/                    图片资源（仅开关灯作业使用）
        └── ets/
            ├── entryability/  EntryAbility 入口
            ├── common/        共享层
            │   ├── components/DemoCard.ets    通用菜单卡片
            │   ├── constants/RouteName.ets    路由名常量
            │   └── theme/AppTheme.ets         主题（颜色/字号/间距唯一来源）
            ├── model/
            │   ├── DemoMenuItem.ets           菜单项模型
            │   └── DemoConfig.ets             菜单单一数据源
            └── pages/
                ├── Index.ets                  首页（唯一 @Entry，双入口启动器）
                ├── ballgame/BallGamePage.ets  弹球小游戏（项目主体）
                └── light/LightPage.ets        开关灯（课程作业）
```

### 路由体系

- `Navigation(pathStack)` Stack 模式 + 系统路由表（`module.json5` 声明 `"routerMap": "$profile:router_map"`）；
- 仅首页 `pages/Index` 保留 `@Entry` 并在 `main_pages.json` 注册；其余页面 `build()` 根节点为 `NavDestination`，文件尾 `@Builder export function XxxPageBuilder(): void { XxxPage() }`；
- 路由名收敛到 `RouteName` 常量，菜单数据源为 `DemoConfig`（新增页面不改 `Index.ets`）。

### 弹球游戏

- `@ComponentV2` + `@ObservedV2`/`@Trace` 驱动渲染，`setInterval` 16ms 定时器驱动物理循环；
- 发展方向：纯代码绘制、不导入图片资源（Shape/渐变/粒子/Canvas），玩法向有目标的关卡制演进，路线图见 [HANDOVER.md](../HANDOVER.md) 第 9 节。

## 3. 构建与运行（均在 harmony/ 目录内执行）

```bash
cd harmony
ohpm install          # 安装依赖（ohpm 位于 DevEco Studio 内置工具链）
devecocli build       # 构建（或 hvigorw assembleHap）
devecocli run --skip-build   # 运行到已连接设备/模拟器
```

DevEco Studio 需打开 **`harmony/` 子目录**才能识别工程；直接打开仓库根目录会提示「无法识别鸿蒙工程」（根目录仅存放文档，不含 build-profile.json5 等工程标志文件）。

## 4. 版本管理

- git 版本 1.x 顺延（v1.4 → tag `v1.4`），`AppScope/app.json5` 的 `versionName`（1.4.0）与 `versionCode`（1040000）随版本同步。
