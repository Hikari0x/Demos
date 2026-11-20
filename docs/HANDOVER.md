# 工作交接文档（HANDOVER）

> **用途**：本文档是 Demos 项目架构改造工作的唯一交接入口，记录工作背景、已确认的决策、当前进度与关键技术事实。任何新会话或接手人应先读完本文档再继续工作。
> **维护约定**：每完成一个阶段性步骤（提交、打 tag、方案变更）后，必须同步更新本文档的「进度快照」与「下一步行动」两节。
> **最后更新**：2026-11-20（第一批重构完成，v1.1 已提交并打 tag）

---

## 1. 项目背景

- **项目**：HarmonyOS ArkTS/ArkUI 练习示例项目（bundleName: `com.example.demos`），包含路由、生命周期、状态管理、网络请求、弹球小游戏等 Demo。
- **业主工作流**：练习型项目 —— 通常「AI 生成一遍 → 手写一遍」学习。因此项目里存在刻意重复的页面，属正常现象，**不要**当垃圾代码删除。
- **改造目标**（业主原话）：改造成**可持续的企业级项目**，方便后续新增东西。
- **分支**：`main`；**远程**：cnb / gitcode / gitee / github 四个远程（提交时推送到哪个由业主指定，默认不主动 push）。

## 2. 已确认的决策（与业主对齐，勿反复讨论）

| 决策项 | 结论 |
|---|---|
| 改造节奏 | 分两批：第一批纯重构（行为不变），第二批增量能力 |
| 版本方案 | `v1.x` 数字顺延；`v1.0` = 存量基线，`v1.1` = 第一批重构，此后每批/每个里程碑递增 |
| 更新日志 | 根目录 `CHANGELOG.md`，按版本记录 |
| 提交方式 | 业主已授权自动提交 git；存量未提交改动先单独提交为 v1.0 基线，不与重构混合 |
| 文档 | README 更新 + CHANGELOG + 交接文档（本文件）+ 架构说明 |
| 模块形态 | 第一批仍单模块（entry）；common 稳定后再评估拆 HAR（第二批之后） |

## 3. 现状问题清单（已确认，第一批要解决的标 ★）

1. ★ **新增一个 demo 要改 4 处**：页面文件 → `@Builder` 导出 → `router_map.json` → `Index.ets` 的 `MENU_ITEMS` 菜单。路由表与菜单没有单一数据源。
2. ★ **没有共享层**：无 `common/`（组件/常量/主题/工具）、无 `model/`（`DemoMenuItem` 直接定义在 Index.ets 顶部）。
3. ★ **样式硬编码**：hex 颜色、字号、间距散落各处，无主题系统。
4. ★ **样板代码重复**：每页 `pathStack: NavPathStack = new NavPathStack()` + `.onReady(...)`；路由名为魔法字符串。
5. **UI 与业务耦合**（第二批）：`AxiosPage.ets` 内联 axios 实例，baseURL 硬编码 `http://192.168.1.108:3000`。
6. **文案硬编码**（第二批）：中文标题直接写代码，未用 `zh_CN`/`en_US` 资源。
7. ★ **`count` 存储键冲突**（读码时新发现）：`Index.ets:1` 的 `PersistentStorage.PersistProp('count', 0)` 与 `AppStoragePageOne.ets:1` 的 `AppStorage.SetOrCreate('count', 0)` 操作**同一个 AppStorage 键**。打开 AppStoragePageOne 会把首页持久化计数重置为 0，两个功能互相干扰。第一批重构时必须拆成两个独立 key（进 `AppConstants`，如 `PERSIST_COUNT_KEY` / `STORAGE_DEMO_COUNT_KEY`）。

## 4. 目标架构（已批准）

```
entry/src/main/ets/
├── entryability/EntryAbility.ets
├── common/
│   ├── constants/AppConstants.ets   # 存储 key、超时等常量
│   ├── constants/RouteName.ets      # 全部路由名常量（class + static readonly）
│   ├── theme/AppTheme.ets           # 颜色/字号/间距，唯一取色来源
│   ├── components/DemoCard.ets      # 通用菜单卡片组件
│   └── utils/                       # 工具（第一批可留空目录或仅放 Log）
├── model/
│   ├── DemoMenuItem.ets             # 菜单项模型
│   └── DemoConfig.ets               # 菜单单一数据源（新增 demo 只改这里 + router_map）
├── service/                         # 第二批填充（network 等）
└── pages/                           # 现有按主题分目录模式保留
```

**关键机制**：`RouteName` 常量 + `DemoConfig` 单一数据源，`router_map.json`（JSON 无法引用常量，保持手写但路由名字符串与 `RouteName` 一一对应）+ `DemoConfig` 引用 `RouteName`，消除不同步风险。

## 5. 分批实施计划

### 第一批（进行中）—— 纯重构，行为不变
1. 提交 18 个文件的存量改动作为 **v1.0 基线**（Navigation 路由表迁移成果，已可用）。
2. 新建 common/model 分层文件。
3. 重构 `Index.ets`（读 DemoConfig 渲染，壳层完全主题化）。
4. 全部页面：路由跳转改用 `RouteName` 常量；存储 key 改用 `AppConstants`（修复问题 7）；通用色值替换为 `AppTheme`（demo 专属样式保留，不强改）。
5. `devecocli check arkts`（所有改过的 .ets 一次性跑）→ `devecocli build` 必须成功。
6. 文档：更新 README（目录结构/新增步骤）、新建 CHANGELOG.md、架构说明（可并入 README 或 docs/）。
7. 提交 + 打 `v1.1` tag + 同步本文档。

### 第二批（待启动）
- `service/network/`：HttpClient 封装 axios（实例只建一次、baseURL 可配置、统一错误处理），API 按域分文件（如 `api/UserApi.ets`），页面只调 API 函数。
- 文案资源化：标题进 `$string`。
- 评估 common 拆 HAR。

## 6. 进度快照

- [x] 结构分析完成，改造方案获业主批准
- [x] 加载 ArkTS 开发技能（写 .ets 前必加载 `hmos-arkui-develop-skill`）
- [x] 通读全部 14 个页面源码 + module.json5 + router_map.json + main_pages.json
- [x] 本交接文档建立
- [x] v1.0 基线提交（存量改动，commit `690f3f1`，tag `v1.0`）
- [x] common/model 分层文件创建（AppTheme / AppConstants / RouteName / DemoCard / DemoMenuItem / DemoConfig）
- [x] Index.ets 及全部页面重构（路由名常量化、存储键拆分修复 `count` 冲突、通用色值主题化）
- [x] 静态检查 + 构建验证通过（`devecocli check arkts` 17 文件 0 错误；`devecocli build` SUCCESS，仅 2 个 V1 API 弃用 warning 属预期）
- [x] README / CHANGELOG / 架构文档（架构分层并入 README，CHANGELOG.md 记录 v1.0 / v1.1）
- [x] v1.1 提交 + tag + 本文档进度同步

## 7. 关键技术事实（读码结论，接手必读）

- **路由体系**：`Navigation(pathStack)` Stack 模式 + 系统路由表。`module.json5` 已声明 `"routerMap": "$profile:router_map"`；`main_pages.json` 仅注册 `pages/Index`（唯一 `@Entry`）。**不要再加 `.navDestination()` builder**（与路由表互斥）。
- **页面固定模式**：`@Component struct` + `build()` 根节点 `NavDestination` + 文件尾 `@Builder export function XxxPageBuilder(): void { XxxPage() }`。
- **V1/V2 状态管理并存**：`BallGamePage` 是 `@ComponentV2` + `@ObservedV2`/`@Trace`；其余页面是 V1 `@Component`。V1/V2 不可在同一 struct 内混用；新增页面任选一代，但整个 struct 必须一致。
- **取参方式**：`RouterParamsEndPage` 在 `NavDestination().onReady()` 里 `context.pathInfo.param as RouterParams` 取参（struct 内无法用生命周期钩子拿 NavDestinationContext）。
- **`LifecycleChild` 子组件**内嵌在 `LifecyclePageA.ets` 文件里。
- **构建命令链**：改完所有 .ets → `devecocli check arkts <files>`（一次性，勿逐文件跑）→ `devecocli build`（必须成功才算完成）。构建成功后如需真机运行用 `devecocli run --skip-build`。
- **ArkTS 硬约束**（高频）：禁 `any/unknown`、对象字面量必须有显式类型、`ForEach` 必须给 key、常量用 `class` + `static readonly`、禁解构、泛型调用显式标参、`@Builder` 返回 void 不可链式、文件顶层 interface/class 不可重名（`arkts-no-decl-merging`）。
- **签名**：`build-profile.json5` 已含本机调试签名（HarmonyOS 26.0.0），勿改动签名段落。

## 8. 新增 Demo 标准流程（第一批改造后生效）

1. 复制标准页面模板 → `pages/<topic>/XxxPage.ets`（struct + NavDestination 根 + 尾部 Builder 导出）；
2. `router_map.json` 登记一条（name / buildFunction / pageSourceFile）；
3. `model/DemoConfig.ets` 加一行菜单项（引用 `RouteName` 常量）；
4. 完成 —— **不需要改 `Index.ets`**。

## 9. 下一步行动

第一批（v1.1）已全部完成。待业主启动第二批时继续：

- `service/network/`：HttpClient 封装 axios（实例只建一次、baseURL 可配置、统一错误处理），API 按域分文件（如 `api/UserApi.ets`），页面只调 API 函数；
- 文案资源化：标题进 `$string`（`zh_CN` / `en_US`）；
- 评估 common 拆 HAR。
