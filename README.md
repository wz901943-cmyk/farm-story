# 农场物语 · Farm Story（暂定开发代号）

面向 **Steam Windows** 首发的原创 2D 俯视斜角、简笔画人物 + 手绘环境的农场经营/生活模拟/轻奇幻冒险游戏。

> 当前状态：[PR #5](https://github.com/wz901943-cmyk/farm-story/pull/5) 已合并，P1-04 已获用户总体试玩认可。P1-05 最小物品/背包/工具数据模型已实现，通过适用技术验证与 [PR #6](https://github.com/wz901943-cmyk/farm-story/pull/6) 技术评审；已获本 PR 单独合并授权，实际合并状态见 PR 页面，见[任务](docs/plans/P1-05_ITEM_MODEL.md)及[验证](docs/verification/P1-05_ITEM_MODEL_CHECKS.md)。模型尚未接入操作界面，窗口继续显示已验收的选格房间。

## 已确认的发行方向
- 首发：Steam · **Windows**，买断制、单机离线、英语和简体中文。
- 后续：macOS/Linux 不属于首发承诺；Android/iOS 仅在 Steam 销售表现满意后评估移植可能，不承诺推出。
- 当前工程选型：**Godot 4.7.2 标准版＋GDScript＋Compatibility**，由用户在 P1-02 明确批准。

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
- [工程初始化方案 V0.1（历史准备）](docs/plans/P1-01_ENGINEERING_PREPARATION.md)
- [开发环境与复现方法](docs/development/ENVIRONMENT.md)
- [P1-02 工程验证](docs/verification/P1-02_ENGINEERING_CHECKS.md)
- [P1-03 移动与碰撞任务](docs/plans/P1-03_MOVEMENT_PROTOTYPE.md)
- [P1-03 验证](docs/verification/P1-03_MOVEMENT_CHECKS.md)
- [P1-04 选格任务](docs/plans/P1-04_GRID_SELECTION.md)
- [P1-04 验证](docs/verification/P1-04_GRID_CHECKS.md)
- [P1-05 物品/库存数据模型](docs/plans/P1-05_ITEM_MODEL.md)
- [P1-05 验证](docs/verification/P1-05_ITEM_MODEL_CHECKS.md)
- [本次文档核验](docs/verification/P1-01_DOCUMENT_CHECKS.md)
- [素材授权登记](docs/assets/ASSET_LICENSE_REGISTER.md)

## 仓库协作
- main 为稳定分支；正式变更使用独立分支及 PR。
- 每次任务先阅读 AGENTS.md、PROJECT_PROGRESS.md、适用 GDD/P0/ADR。
- 所有检查必须报告真实执行结果；人工验收与 PR 合并需要单独明确授权。
- P1-00 PR #1 已合并是仓库事实，不自动补足人工验收或历史授权记录。
- 当前仅按用户单独授权收尾 PR #6，合并后停止；独立人工验收仍 pending。操作界面、农业、拾取、存档、CI、Steam 接入和其他 PR 合并不在本轮授权。

所有未定参数按 pending 管理，文档中示例和建议不自动升级为最终产品决定。

## 试玩移动原型

Godot 4.7.2 标准版导入 project.godot 后运行主场景。WASD 移动，按住 Shift 奔跑；青绿色角色与黄色障碍、房间边界碰撞。原型暂用行走 180、奔跑 300 像素/秒，脚底圆形碰撞半径 10 像素。构建包解压后保持 exe/pck 同目录，通过 FarmStory.exe 启动；游戏中没有存档。

## P1-04 当前试玩方法

主入口已改为选格原型，沿用 WASD/Shift。绿色框表示近距可选、红框表示超距、灰框表示障碍占用；左键确认后显示金色边框及坐标。48×48 像素格、脚底到格中心距离 ≤96 像素为本次可调试玩设置。超距需自行靠近，鼠标确认不执行农业操作。构建包解压后保持 exe/pck 同目录，运行 FarmStory.exe。
