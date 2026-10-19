# 决策登记表｜Decision Register

规则：`approved` 表示用户明确确认；`principle_approved` 为用户原则批准；`conditional_pass` 为有条件通过；`pending` 为待决；`superseded` 为被后续批准决定取代。本登记随 P1-00 文档导入 PR 提交，只有合并后才成为 main 的权威记录。

| 编号/基线 | 状态 | 关键信息 | 文档 |
|---|---|---|---|
| GDD 第1～7轮 | approved_direction | 2D手绘、农场经营、NPC家庭、冒险、建设、收藏、两大卖点等；具体数值未定 | [GDD V0.7.1](../gdd/GDD_V0.7.1.md) |
| GDD 旧手机首发计划 | superseded | Android+iOS 原首发不再适用 | [PLAT-01](../decisions/PLAT-01.md) |
| PLAT-01 | approved | Steam Windows 唯一首发；买断/离线；手机以后视销量评估 | [PLAT-01](../decisions/PLAT-01.md) |
| P0 V1.0 | approved_scope | WASD/Shift、近距鼠标选格、只开垦播种浇水、无生长、无存档 | [P0](../prototype/P0_V1.0.md) |
| T0-01 | principle_approved | Godot 4.7.2+GDScript 优先候选，非最终冻结 | [ADR](../decisions/ADR-T0-01.md) |
| T0-02 | principle_approved | 正交逻辑网格、连续移动碰撞、鼠标近距操作 | [ADR](../decisions/ADR-T0-02.md) |
| T0-03 | principle_approved | 数据定义/实例分离、稳定ID、组合农田状态、统一校验 | [ADR](../decisions/ADR-T0-03.md) |
| T0-04 | principle_approved | WorldState、睡觉正式快照、多槽、格式版本、安全写入恢复 | [ADR](../decisions/ADR-T0-04.md) |
| T0-05 | principle_approved | 四层测试、Windows构建证据、人工验收；Compatibility仅候选 | [ADR](../decisions/ADR-T0-05.md) |
| T0-06 | principle_approved | GitHub/Codex任务、分支、PR、许可与人工合并治理 | [ADR](../decisions/ADR-T0-06.md) |
| T0-GATE-01 | conditional_pass | 六项相容性文档预审通过；允许独立授权 P1-00 | [Gate](../gates/T0-GATE-01.md) |
| P1-00 V0.1 | approved_execution_limited | farm-story 私有仓库+文档 PR；**不得合并/创建Godot/编码** | [进度](../../PROJECT_PROGRESS.md) |

未在此登记为已批准的实例数值和技术方案，均依照 [待决问题登记](OPEN_QUESTIONS.md) 管理，不得推断为已冻结。
