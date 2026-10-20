# DEMO-BASELINE-01｜文档核验

日期：2026-10-20（Asia/Shanghai）；检查范围：本次文档替换。基线为 main `4678a28d22d22c6517f8bbbced4f46c892203f93`；分支 `docs/demo-v0-1-baseline`。

## 实际检查与证据边界

本次只检查文档，不运行游戏。初始检出干净；只读核验远端 main 与旧添色分支 HEAD，分别仍为 `4678a28d22d22c6517f8bbbced4f46c892203f93`、`35b430da628eae953685702457b8a0de7efb1f8b`。GitHub 查询确认私有仓库、默认 main、PR #11 仍 open/unmerged；本轮不合并或关闭它。

| 检查项 | 实际方式 | 结果 |
|---|---|---|
| 范围 | `git status --short --branch`、基于 main 的差异/新增文件白名单 | PASS：15 项 Markdown，9 项既有更新＋6 项新增，无代码/场景/资源/配置/测试改动 |
| 范围外保护 | 读取 main 的 93 项完整树；逐项比较未授权修改的文件内容及 `git hash-object --path` 与原 Git blob | PASS：84 项范围外基线文件匹配，包含全部工程输入/测试和既有 ADR/验证 |
| 历史正文 | 比较原正文作为新正文的完整连续子串 | PASS：旧 GDD、P0、工程准备、环境、进度及未决登记六项历史正文保留；只增当前/历史说明 |
| 其他历史与替代关系 | 人工逐差异核对 AGENTS/README/决策登记，旧提交可追溯 | PASS：README 当前介绍改为新方案，旧试玩正文保留；治理/登记明确新优先级，不改写历史验收 |
| 文档链接 | 扫描全部 41 项 Markdown 的本地相对链接并检查目标，代码围栏与远端 URL 除外 | PASS：217 项相对链接目标存在；本次扫描无片段锚点，不声称验证了远端链接可用性 |
| 固定范围 | 提取配方表、验收 ID 与未决 ID；人工对照用户直接要求 | PASS：恰好四道指定菜和对应材料；DEMO-AT-01～10、DQ-01～09 各自唯一 |
| 可达性与排除 | 人工审阅四日流程/原料矩阵/添色及替代清单 | PASS（文档）：允许同日/跨日做菜，记录作物/猪肉/补给缺口；范围外系统不恢复为未来承诺，尚未证明运行可达 |
| 格式 | `git diff --check`（含新增文件进入暂存后复核） | PASS：退出0；不使用空白检查替代内容审阅 |
| 自动化游戏逻辑 | 本轮未调用引擎或既有游戏测试 | NOT_RUN：纯文档，无玩法输入变化 |
| Windows Debug/Release 构建/启动 | 本轮不导入/导出/启动 | NOT_RUN：纯文档；旧构建/测试只是历史证据 |
| 人工游戏体验 | 本轮未进行用户试玩 | NOT_RUN；P1-09/P0 人工验收仍 pending |
| CI | 本轮未新增、配置或触发游戏 CI | NOT_RUN，不报告 CI PASS |

本机一次性核验辅助与 JSON 明细位于本工作区仓库外的 `work/check_demo_docs.py` 和 `work/demo-baseline-01-checks.json`；JSON 保存逐文件 Git blob、工作区 SHA-256、变更列表和检查结果。辅助未纳入游戏仓库，不是游戏测试或 CI；本表记录实际方法，其他机器复核需使用其本地检出并执行相同差异/链接/哈希检查。

内容检查仅能证明文档已表达四日、四菜与范围限制，不能证明成长/经济/添色数值可玩或运行约 40 分钟；这些是后续实施的未决项与真实验收目标。

## 同日补充：院内休息点

用户明确将睡觉地点设为院子里的一张竹床或躺椅。同步 Demo GDD、README、进度、替代决定、架构/路线、决策/未决登记与任务说明，另在本记录留痕，共10项既有文档修订；本 PR 相对 main 仍为同15项文档。

核对睡觉、日推进与存档统一指向院内一处休息点，Day 1 引导及 DEMO-AT-02/09 同步；竹床/躺椅二选一和造型/摆放位置仍待定，未新增室内、午睡或其他玩法。重新执行文档范围、相对链接、历史正文、84项范围外 Git blob 及空白检查，结果 PASS；217项相对链接仍有效。游戏测试/构建/人工体验仍 NOT_RUN。D:/farm/farm-story 旧检出仅只读检查，原分支及内容未改动。

## 同日补充：猪肉直接收集

用户进一步指定猪肉可收集时提醒、走近点击猪直接收集，不杀猪、不需要屠户。当前 GDD/README、四菜来源、Day 2 引导、DEMO-AT-04、架构/路线、决策/未决登记及任务/进度同步，原画面外屠户方案仅在替代留痕中提及，不再是有效前置。

检查提醒与待领取状态一致、成功入包后本批标记清除且猪保留、失败保留产物与重复领取防护等文档语义；首次产出条件/时点及后续间隔/数量保持待定。文档全量范围/链接/历史正文/范围外保护及空白检查重新 PASS，仍15项相对 main 的文档、217项相对链接及84项范围外匹配；不将文档核对称为真实运行测试，游戏/构建/人工体验仍 NOT_RUN。

本轮辅助首查因旧断言仍要求“画面外”而 FAIL；已按用户最新决定改为校验院内休息点、提醒/靠近点击/猪保留及无屠户交付。失败 JSON 单独保留在仓库外 `work/demo-baseline-01-pig-first-check-failure.json`，不改成成功收据；随后重查结果见上述记录。此失败属于过期的文档检查条件，不是游戏测试失败。

## 本次完整文件清单

| 文件 | 变更 |
|---|---|
| `AGENTS.md` | 更新当前权威依据/授权/历史范围，保留相容治理 |
| `PROJECT_PROGRESS.md` | 新增当前 Demo 阶段、真实仓库事实、未决与停止点，旧进度保留 |
| `README.md` | 改为 Demo 入口、范围与当前事实，旧玩法退出当前定位 |
| `docs/gdd/DEMO_V0.1.md` | 新增唯一当前设计、四菜原料、四日引导、最小添色、排除与未来验收 |
| `docs/decisions/DEMO-BASELINE-01.md` | 新增逐项替代清单与文档优先级 |
| `docs/development/DEMO_V0.1_ARCHITECTURE.md` | 新增现有能力与最小职责衔接，不冻结格式/字段 |
| `docs/plans/DEMO_V0.1_ROADMAP.md` | 新增按里程碑制作顺序，未授权实施 |
| `docs/plans/DEMO-BASELINE-01_DOCUMENT_UPDATE.md` | 新增本轮任务、授权范围与人工停止点 |
| `docs/verification/DEMO-BASELINE-01_DOCUMENT_CHECKS.md` | 新增本记录 |
| `docs/gdd/GDD_V0.7.1.md` | 增加已取代提示，历史正文保留 |
| `docs/prototype/P0_V1.0.md` | 增加历史原型提示，旧排除不限制新 Demo |
| `docs/plans/P1-01_ENGINEERING_PREPARATION.md` | 增加历史准备/路线提示 |
| `docs/development/ENVIRONMENT.md` | 增加本次文档检出位置与历史环境边界 |
| `docs/registers/DECISION_REGISTER.md` | 登记新基线 approved、旧设计 superseded，区分人工门禁 |
| `docs/registers/OPEN_QUESTIONS.md` | 新增九项 Demo 未决问题，旧高级系统退出当前待办 |

## 提交与停止

工作分支 `docs/demo-v0-1-baseline`；本轮只提交上述文档并创建待审 PR，PR 和最终提交标识以远端实际记录为准。本次 main 保持原提交；没有 PR 合并授权，没有新玩法实施授权。

文档独立人工验收 reviewer=null、reviewed_at=null、approval_evidence=null。不以助手文档检查补签 P0 验收。PR #11 中未合并内容不搬入当前分支，只有本次用户明确要求的添色不变量在新 GDD 中独立重述。
