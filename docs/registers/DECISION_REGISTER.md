# 决策登记表｜Decision Register

规则：`approved` 表示用户明确确认；`principle_approved` 为用户原则批准；`conditional_pass` 为有条件通过；`proposed` 为待审建议；`pending` 为待决；`superseded` 为被后续批准决定取代。原始登记已随 P1-00 PR #1 合入 main；本次 P1-01 增补经独立 PR #2 技术复核，已获用户条件合并授权；实际合并状态以该 PR 为准。不以任务执行授权代替技术方案批准。

| 编号/基线 | 状态 | 关键信息 | 文档 |
|---|---|---|---|
| GDD 第1～7轮 | approved | 2D手绘、农场经营、NPC家庭、冒险、建设、收藏、两大卖点等；具体数值未定 | [GDD V0.7.1](../gdd/GDD_V0.7.1.md) |
| GDD 旧手机首发计划 | superseded | Android+iOS 原首发不再适用 | [PLAT-01](../decisions/PLAT-01.md) |
| PLAT-01 | approved | Steam Windows 唯一首发；买断/离线；手机以后视销量评估 | [PLAT-01](../decisions/PLAT-01.md) |
| P0 V1.0 | approved | WASD/Shift、近距鼠标选格、只开垦播种浇水、无生长、无存档 | [P0](../prototype/P0_V1.0.md) |
| T0-01/P1-02 版本与渲染器 | approved | 用户现批准 4.7.2 标准版＋GDScript＋Compatibility；不包含全部硬件/性能/插件参数 | [ADR](../decisions/ADR-T0-01.md) |
| T0-02 | principle_approved | 正交逻辑网格、连续移动碰撞、鼠标近距操作 | [ADR](../decisions/ADR-T0-02.md) |
| T0-03 | principle_approved | 数据定义/实例分离、稳定ID、组合农田状态、统一校验 | [ADR](../decisions/ADR-T0-03.md) |
| T0-04 | principle_approved | WorldState、睡觉正式快照、多槽、格式版本、安全写入恢复 | [ADR](../decisions/ADR-T0-04.md) |
| T0-05 | principle_approved | 四层测试、Windows构建证据、人工验收；Compatibility 已另获 P1-02 明确批准 | [ADR](../decisions/ADR-T0-05.md) |
| T0-06 | principle_approved | GitHub/Codex任务、分支、PR、许可与人工合并治理 | [ADR](../decisions/ADR-T0-06.md) |
| T0-GATE-01 | conditional_pass | 六项相容性文档预审通过；允许独立授权 P1-00 | [Gate](../gates/T0-GATE-01.md) |
| P1-00 V0.1 原始执行范围 | approved | 历史授权为私有仓库+文档待审 PR，不含合并/工程/编码；PR #1 已实际合并，独立验收与历史合并授权记录仍待核实 | [进度](../../PROJECT_PROGRESS.md) |
| P1-01 当前准备工作范围 | approved | 用户明确授权状态同步、只读技术核验、工程初始化方案及待审 PR；原始准备授权不含最终技术冻结、工程创建/编码/安装/构建或合并；PR #2 的后续条件合并授权单列 | [方案](../plans/P1-01_ENGINEERING_PREPARATION.md) |
| P1-01 PR #2 条件合并授权 | approved | 用户明确委托助手技术评审，通过后合并 PR #2；不记作独立人工逐项验收，不授权工程实施或其他 PR 合并 | [进度](../../PROJECT_PROGRESS.md) |
| P1-01 技术与 P1-02 范围建议 | proposed | 4.7.2 标准版+GDScript、Compatibility、最小启动与导出验证建议；待用户评审，不授权实施 | [方案](../plans/P1-01_ENGINEERING_PREPARATION.md) |

未在此登记为已批准的实例数值和技术方案，均依照 [待决问题登记](OPEN_QUESTIONS.md) 管理，不得推断为已冻结。

## P1-02 当前授权

| 编号 | 状态 | 明确范围 | 依据 |
|---|---|---|---|
| 当前文档基线作为后续依据 | approved | 本次确认生效；不追溯补签 PR #1 历史独立验收 | [环境说明](../development/ENVIRONMENT.md) |
| P1-02 实施 | approved | 最小原生启动场景、匹配模板、Windows Debug/Release 导出及运行验证；提交 PR 后停止，不合并 | [环境说明](../development/ENVIRONMENT.md) |

P1-01 技术提案中仅本次明确批准的版本/语言/渲染器和限定实施范围转为 approved；其余 Q-02～Q-18 及后续玩法仍按待决登记管理。

## PR #3 当前合并授权（2026-10-19）

| 编号 | 状态 | 明确范围 |
|---|---|---|
| PR #3 技术评审及条件合并 | approved | 用户明确授权无阻塞问题时合并 PR #3；合并后停止，不开始后续开发，不合并其他 PR；不代签独立人工体验验收 |

上方 P1-02 表中的“提交 PR 后停止，不合并”为原始实施授权快照，本轮最新合并授权以本节为准。

## P1-03 当前授权（2026-10-19）

PR #3 已合并，历史停止点已执行。以下为后续单独授权，不追溯补签人工验收。

| 编号 | 状态 | 明确范围 |
|---|---|---|
| P1-03 移动与碰撞原型 | approved | 用户授权下一步：占位角色/房间、WASD/Shift、碰撞与对角归一化、适用验证和待审 PR；完成后停止，不合并、不做其他玩法 |
| P1-03 试玩参数 | approved | 用户另行选择推荐值：行走 180、奔跑 300 像素/秒、脚底圆形半径 10 像素；仅可调原型参数，不冻结正式数值 |
| P1-03 总体试玩认可 | approved | 本轮用户本人确认试玩可接受；按总体原话记录，不倒填逐项操作清单或历史验收 |
| P1-03 PR #4 条件合并 | approved | 本轮在明确任务后由用户授权：记录试玩、技术评审无阻塞则合并，合并后停止；不延伸至其他 PR 或 P1-04 |

任务依据与边界见 [P1-03](../plans/P1-03_MOVEMENT_PROTOTYPE.md)；Q-04 未整体关闭，Q-03 的长期框架/CI、其余参数仍按未决登记管理。

## PR #4 本轮试玩确认与条件合并（2026-10-19）

用户在本聊天表示“可以，我试玩过了，下一步是什么”，随后在助手已明确本轮下一步为“记录本次试玩验收，评审 PR #4，无阻塞则合并，合并后停止”后，回复“我试玩后觉得可以，下一步吧”。本轮据此记录 P1-03 的总体试玩认可，并执行 PR #4 技术评审及条件合并；不把用户回复改写为逐项按键验收清单或 P1-04 授权。

## P1-04 当前授权（2026-10-19）

| 项目 | 状态 | 范围 |
|---|---|---|
| P1-04 实施 | approved | 用户在明确下一项后授权“下一步吧”：选格、高亮/非法目标反馈、适用验证和待审 PR；完成后停止 |
| P1-04 试玩参数 | approved | 用户选择推荐项：48×48 像素格、脚底至格中心直线距离 ≤96 像素可选、左键确认；仅可调试玩值 |
| P1-04 人工体验验收 | pending | 用户另行试玩，不沿用 P1-03 总体认可 |
| P1-04 PR 合并 | pending | 本次无合并授权，不沿用 PR #4 授权 |

PR #4 已实际合并；当前范围见 [P1-04 任务](../plans/P1-04_GRID_SELECTION.md)，其余参数仍按未决登记管理。
