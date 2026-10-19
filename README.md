# 农场物语 · Farm Story（暂定开发代号）

面向 **Steam Windows** 首发的原创 2D 俯视斜角、简笔画人物 + 手绘环境的农场经营/生活模拟/轻奇幻冒险游戏。

> 当前状态：P1-00 文档已通过 PR #1 合入 main；P1-01 状态同步与工程初始化方案已完成技术复核并获条件合并授权，实际合并状态见 [PR #2](https://github.com/wz901943-cmyk/farm-story/pull/2)。P1-00 独立人工验收记录尚待核实。**未创建 Godot 游戏工程，未开始编码。**

## 已确认的发行方向
- 首发：Steam · **Windows**，买断制、单机离线、英语和简体中文。
- 后续：macOS/Linux 不属于首发承诺；Android/iOS 仅在 Steam 销售表现满意后评估移植可能，不承诺推出。
- Godot 4.7.2 + GDScript：**原则批准的优先候选**，还未最终冻结。

## 玩法定位
深度农业、动物与宠物、四季天气、自由网格建设、装修、NPC动态生活与家庭、自由选择小镇修复、钓鱼采集、加工贸易、矿洞Boss战斗、分支剧情和丰富收藏。核心特色是「经营与奇幻秘密交织」「有生命力的小镇」。首发商业规模目标约4–5个高密度主要区域，具体内容量未冻结。

## 权威文档导航
- [完整设计 GDD V0.7.1](docs/gdd/GDD_V0.7.1.md)
- [PLAT-01 平台决定](docs/decisions/PLAT-01.md)
- [P0 V1.0 操作原型需求](docs/prototype/P0_V1.0.md)
- [T0-GATE-01 条件通过](docs/gates/T0-GATE-01.md)
- [ADR 技术决策](docs/decisions/)
- [决策登记](docs/registers/DECISION_REGISTER.md)
- [未决问题](docs/registers/OPEN_QUESTIONS.md)
- [执行规范](AGENTS.md)
- [项目进度](PROJECT_PROGRESS.md)
- [工程初始化方案 V0.1（待审）](docs/plans/P1-01_ENGINEERING_PREPARATION.md)
- [本次文档核验](docs/verification/P1-01_DOCUMENT_CHECKS.md)
- [素材授权登记](docs/assets/ASSET_LICENSE_REGISTER.md)

## 仓库协作
- main 为稳定分支；正式变更使用独立分支及 PR。
- 每次任务先阅读 AGENTS.md、PROJECT_PROGRESS.md、适用 GDD/P0/ADR。
- 所有检查必须报告真实执行结果；人工验收与 PR 合并需要单独明确授权。
- P1-00 PR #1 已合并是仓库事实，不自动补足人工验收或历史授权记录。
- 当前 P1-01 已授权状态同步、只读技术核验、方案及技术评审；用户明确授权技术评审通过后合并 PR #2。引擎/渲染器建议待确认；工程创建、游戏编码、CI、Steam 接入及其他 PR 合并均未授权。

所有未定参数按 pending 管理，文档中示例和建议不自动升级为最终产品决定。
