# 开发记录文档（HANDOVER）

> **用途**：本文档是 Demos 项目的开发记录与交接入口，记录工作背景、已确认的决策、问题清单及解决状态、当前进度与关键技术事实。任何新会话或接手人应先读完本文档再继续工作。
> **维护约定**：每完成一个阶段性步骤（提交、打 tag、方案变更）后，必须同步更新本文档的「进度快照」与「下一步行动」两节；每批次收尾时同步 CHANGELOG.md。
> **最后更新**：2026-11-23（v1.7：弹球游戏玩法重构 —— 连击计分 + 关卡制弹珠台 + 每日挑战，已推送 cnb，下步 v1.8 打击感 Juice 包 / 成就收集）

---

## 1. 项目背景

- **项目**：HarmonyOS ArkTS/ArkUI 应用（bundleName: `com.example.demos`），主体为**弹球小游戏**，保留**开关灯**课程作业入口（历史示例页面已于 v1.3 按业主要求移除，详见 CHANGELOG [1.3]）。
- **业主工作流**：练习型项目 —— 通常「AI 生成一遍 → 手写一遍」学习。（历史备注：早期「刻意重复的页面不要删」的约定已被 v1.3 转向取代，以业主最新指令为准。）
- **改造目标**（业主原话）：改造成**可持续的企业级项目**，方便后续新增东西。
- **项目定位**（2026-11-21 业主确认转向）：主体 = **弹球小游戏**（业主自己的 AI 扩展应用，主发展方向，纯代码绘制、不导入图片资源）；**开关灯**为老师要求的课程作业，保留入口；其余示例全部移除。
- **分支**：`main`；**远程**：cnb（业主指定推送目标，2026-11-20 确认）/ gitcode / gitee / github 四个远程；**提交**：业主已授权自动提交，推送走 cnb。

## 2. 已确认的决策（与业主对齐，勿反复讨论）

| 决策项 | 结论 |
|---|---|
| 改造节奏 | 分两批：第一批纯重构（行为不变），第二批增量能力 |
| 版本方案 | `v1.x` 数字顺延；`v1.0` = 存量基线，`v1.1` = 第一批重构，此后每批/每个里程碑递增，文档批次同样占号 |
| 更新日志 | 根目录 `CHANGELOG.md`，按版本记录 |
| 提交方式 | 业主已授权自动提交 git；存量未提交改动先单独提交为 v1.0 基线，不与重构混合 |
| 推送远程 | cnb（业主 2026-11-20 指定：「remote 里有 cnb 的仓库列表，直接推送就可以了」） |
| 文档 | README（项目说明）+ CHANGELOG（变更记录）+ 本文件（开发记录），三份每批次同步 |
| 模块形态 | 第一批仍单模块（entry）；common 稳定后再评估拆 HAR（第二批之后） |
| 目录命名规范（2026-11-21） | 根目录工程文件夹：前端 `web/`、后端 `server/`、鸿蒙移动端 `harmony/`；`docs/` 文档包下按同规范分同名文件夹：`docs/web/`、`docs/server/`、`docs/harmony/`（各项目架构与设计文档放 `docs/<项目名>/`，与工程文件夹一一对应） |

## 3. 问题清单（★ = 第一批项，已于 v1.1 解决；其余为第二批待办）

| # | 问题 | 状态 |
|---|---|---|
| 1 ★ | 新增一个 demo 要改 4 处（页面 → Builder 导出 → router_map → Index 菜单），无单一数据源 | ✅ v1.1 解决：`DemoConfig` 单一数据源 + `DemoCard` 组件，新增不再改 `Index.ets` |
| 2 ★ | 没有共享层：无 `common/`、`model/`（`DemoMenuItem` 定义在 Index.ets 顶部） | ✅ v1.1 解决：`common/`（components/constants/theme）+ `model/` 建立 |
| 3 ★ | 样式硬编码：hex 颜色、字号、间距散落各处 | ✅ v1.1 解决：`AppTheme` 主题系统，通用色值全部收敛 |
| 4 ★ | 路由名为魔法字符串；每页 `onReady` 取栈样板代码 | ✅ v1.1 解决：`RouteName` 常量化（`onReady` 取栈属框架必需，保留） |
| 5 | UI 与业务耦合：`AxiosPage.ets` 内联 axios 实例，baseURL 硬编码 `http://192.168.1.108:3000` | ✅ v1.3 消解：网络示例随功能收敛整体移除，axios 依赖与 INTERNET 权限一并删除 |
| 6 | 文案硬编码：中文标题直接写代码，未用 `zh_CN`/`en_US` 资源 | ⏳ 范围缩小：仅剩开关灯与游戏文案，随游戏迭代一并处理 |
| 7 ★ | `count` 存储键冲突：首页 `PersistProp('count')` 与 `AppStoragePageOne` 的 `SetOrCreate('count')` 操作同一键，互相重置 | ✅ v1.1 解决：拆分 `PERSIST_COUNT_KEY`（persistCount）/ `STORAGE_DEMO_COUNT_KEY`（storageDemoCount） |

## 4. 目标架构（v1.1 历史规划，关键机制仍有效）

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

> 落地说明（v1.5 时点）：工程实际位于 `harmony/entry/src/main/ets/`；`AppConstants.ets` 已随 v1.3 首页计数器移除而删除（游戏需要存储 key 时重建）；`utils/`、`service/` 未建，游戏需要时再建；上图 `service/` 规划已作废。

## 5. 分批实施计划

### 第一批（已完成 · v1.1）—— 纯重构，行为不变

全部 7 步已于 2026-11-20 完成：v1.0 基线提交 → common/model 分层 → Index.ets 重构 → 全部页面常量化/主题化 → check + build 通过 → 文档 → v1.1 提交 + tag。详见 CHANGELOG [1.1]。

### 第二批（已被 v1.3 转向取代）

原计划（service/network 封装、文案资源化、拆 HAR）随 v1.3 功能收敛作废：网络示例整体移除。新方向见第 9 节「弹球游戏发展路线」。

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
- [x] v1.2 文档体系优化（README 新增文档导航/版本策略/开发工作流/标准页面模板/开发约定；CHANGELOG 补版本策略；本文档问题清单状态化、计划归档）+ 提交 + tag + 推送 cnb
- [x] v1.3 功能收敛（2026-11-21 业主确认主体 = 弹球游戏 + 开关灯作业入口）：移除 12 个无关示例页面、首页持久化计数器、axios 依赖与 INTERNET 权限；AppScope 版本对齐（1.3.0）；check/build 通过
- [x] v1.4 目录规范对齐（参考 mark-reading）：HarmonyOS 工程整体迁入 `mobile/`（git rename 保留历史）；HANDOVER.md 移至根级；.gitignore 拆分为根级通用 + mobile/ 专用；新增 `docs/architecture.md`；AppScope 版本 1.4.0；mobile/ 内构建验证通过
- [x] v1.5 移动端目录更名（2026-11-21 业主指令）：`mobile/` → `harmony/`（git rename 保留历史）+ 修复 DevEco Studio 打开工程识别问题（清理仓库根目录残留的旧 `.idea/` 缓存；文档显式标注 DevEco 需打开 `harmony/` 子目录、直接打开根目录会提示「无法识别鸿蒙工程」）；README / architecture / HANDOVER 全部引用同步；AppScope 版本 1.5.0；harmony/ 内构建验证通过
- [x] v1.6 目录命名规范确立（2026-11-21 业主指令）：根目录工程文件夹 web / server / harmony + `docs/` 文档包同名子目录；`docs/architecture.md` 迁入 `docs/harmony/architecture.md`（git rename 保留历史），内部相对链接同步；README / HANDOVER 引用路径同步；AppScope 版本 1.6.0；harmony/ 内构建验证通过
- [x] v1.7 弹球游戏玩法重构（2026-11-23 业主确认「方案一/二/三都做」）：连击 Combo 计分 + 关卡制弹珠台（瞄准发球 / 圆点 / 三种种子布局 / 剩球奖励）+ 每日挑战（日期种子同题关卡）；战绩 Preferences 持久化；BallGamePage 重构为菜单/进行中/结算状态机；新增 GameConfig / GameStorageKeys / GameScoreStore / SeededRandom / Peg / LevelGenerator 六个分层文件；check 0 错误、build SUCCESS；AppScope 版本 1.7.0

## 7. 关键技术事实（读码结论，接手必读）

- **路由体系**：`Navigation(pathStack)` Stack 模式 + 系统路由表。`module.json5` 已声明 `"routerMap": "$profile:router_map"`；`main_pages.json` 仅注册 `pages/Index`（唯一 `@Entry`）。**不要再加 `.navDestination()` builder**（与路由表互斥）。
- **页面固定模式**：`@Component struct` + `build()` 根节点 `NavDestination` + 文件尾 `@Builder export function XxxPageBuilder(): void { XxxPage() }`。
- **V1/V2 状态管理并存**：`BallGamePage` 是 `@ComponentV2` + `@ObservedV2`/`@Trace`；其余页面是 V1 `@Component`。V1/V2 不可在同一 struct 内混用；新增页面任选一代，但整个 struct 必须一致。
- **取参方式**：目标页在 `NavDestination().onReady((ctx: NavDestinationContext) => {...})` 里 `ctx.pathInfo.param as XxxParams` 取参（struct 内无法用生命周期钩子拿 NavDestinationContext）。
- **现存页面**（v1.3 后仅 3 个）：`Index`（首页启动器）、`LightPage`（开关灯，使用 img_light/img_dark/icon_switch 三张图片）、`BallGamePage`（弹球游戏，纯 Shape 绘制、无图片资源）。
- **构建命令链**（v1.5 起均在 `harmony/` 工程目录内执行）：改完所有 .ets → `devecocli check arkts <files>`（一次性，勿逐文件跑）→ `devecocli build`（必须成功才算完成）。构建成功后如需真机运行用 `devecocli run --skip-build`。
- **弹球游戏架构（v1.7）**：`BallGamePage` 状态机 MENU / PLAYING / RESULT；物理 `setInterval` 16ms 固定步长（单球：边界/圆点反弹、底部出口回收、单球 14.4s 超时）；关卡生成 `LevelGenerator`（种子 → 网格/菱形/圆环布局，`SeededRandom` LCG），每日挑战种子 = 当日日期数值；战绩 `GameScoreStore`（Preferences：最高分/最高关卡/今日最佳，存储键见 `GameStorageKeys`）；常量收敛 `GameConfig`。新增圆点类 `Peg`（@ObservedV2 + @Trace alive）。
- **ArkTS 硬约束**（高频）：禁 `any/unknown`、对象字面量必须有显式类型、`ForEach` 必须给 key、常量用 `class` + `static readonly`、禁解构、泛型调用显式标参、`@Builder` 返回 void 不可链式、文件顶层 interface/class 不可重名（`arkts-no-decl-merging`）；preferences 模块用默认导入 `import preferences from '@ohos.data.preferences'`；组件内取 Context 用 `this.getUIContext().getHostContext()`（`getContext` 已弃用）。
- **签名**：`build-profile.json5` 已含本机调试签名（HarmonyOS 26.0.0），勿改动签名段落。

## 8. 新增 Demo 标准流程（v1.1 起生效）

1. 复制 README「新增页面步骤」中的标准页面模板 → `pages/<topic>/XxxPage.ets`（struct + NavDestination 根 + 尾部 Builder 导出）；
2. `router_map.json` 登记一条（name / buildFunction / pageSourceFile）；
3. `common/constants/RouteName.ets` 新增路由名常量；
4. `model/DemoConfig.ets` 加一行菜单项（引用 `RouteName` 常量）；
5. 完成 —— **不需要改 `Index.ets`**。

## 9. 下一步行动

v1.1（第一批重构）/ v1.2（文档优化）/ v1.3（功能收敛）/ v1.4（目录规范对齐）/ v1.5（`mobile/` 更名 `harmony/` + DevEco 打开工程修复）/ v1.6（目录命名规范确立）/ v1.7（弹球游戏玩法重构：连击计分 + 关卡制弹珠台 + 每日挑战）均已完成并推送 cnb（最新 tag `v1.7`）。项目已转向**弹球游戏发展方向**：

- **弹球游戏发展路线（无图片资源、纯代码绘制）**：
  1. 视觉：Shape 体系（Circle/Polygon/Path）+ 三种渐变（linear/radial/sweep）+ shadow 辉光 + 纯代码粒子系统（拖尾残影、碰撞爆裂）；实体增多后改 Canvas 逐帧自绘；
  2. UI 图标：SymbolGlyph 系统图标库（`sys.symbol.*`，系统内置、非图片资源）；
  3. 打击感 Juice 包：`@ohos.vibrator` 震动反馈 + `animateTo` 屏幕震动 / 缩放脉冲 + 音效；
  4. 玩法目标：✅ v1.7 完成（钉板 Peggle 关卡制 + combo 连击 + 每日挑战 + 战绩持久化）；
  5. 架构：✅ v1.7 完成（菜单/进行中/结算状态机、16ms 固定步长物理、常量收敛 `GameConfig`/`GameStorageKeys`）；暂停态未做，需要时补；
  6. 收集与成就：里程碑成就（千分 / 高连击 / 通关数）+ 球体拖尾配色、主题皮肤解锁；
  7. 逐版本迭代，每版交付一个可感知的玩法 / 视觉增量。
- 文案资源化（问题清单 #6）：v1.7 新增游戏文案较多，优先级提升，随 v1.8 一并处理。
- **下个会话从这里开始**：与业主确认 v1.8 主题后，从路线第 1+3 条（打击感 Juice 包：粒子拖尾 + 渐变辉光 + 震动反馈 + 音效）或第 6 条（成就与皮肤收集）入手；构建命令在 `harmony/` 内执行；完成后按惯例更新 CHANGELOG / 本文档并推送 cnb。
