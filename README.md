# 农场物语 · Farm Story（暂定开发代号）

面向 **Steam Windows** 首发的原创 2D 俯视斜角、简笔画人物 + 手绘环境的农场经营/生活模拟/轻奇幻冒险游戏。

> 当前状态：PR #10已实际合并至main（4678a28d22d22c6517f8bbbced4f46c892203f93），上一停止点已完成。用户现授权GDD-COLOR-01：将本聊天已确认的乡村添色方向加入GDD，更新相关索引/进度与文档核验，提交独立待审PR后停止。P1-09试玩与P0整体验收仍pending；不实现添色、存档或其他玩法，不自动合并新PR。

## 已确认的发行方向
- 首发：Steam · **Windows**，买断制、单机离线、英语和简体中文。
- 后续：macOS/Linux 不属于首发承诺；Android/iOS 仅在 Steam 销售表现满意后评估移植可能，不承诺推出。
- 当前工程选型：**Godot 4.7.2 标准版＋GDScript＋Compatibility**，由用户在 P1-02 明确批准。

## 玩法定位
深度农业、动物与宠物、四季天气、自由网格建设、装修、NPC动态生活与家庭、自由选择小镇修复、钓鱼采集、加工贸易、矿洞Boss战斗、分支剧情和丰富收藏。核心特色是「经营与奇幻秘密交织」「有生命力的小镇」。首发商业规模目标约4–5个高密度主要区域，具体内容量未冻结。

## 权威文档导航
- [当前分支 GDD V0.8：乡村添色增补（待审文本）](docs/gdd/GDD_V0.8.md)
- [历史设计 GDD V0.7.1](docs/gdd/GDD_V0.7.1.md)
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
- 当前仅执行[GDD-COLOR-01文档任务](docs/plans/GDD-COLOR-01_DESIGN_UPDATE.md)，完成待审PR后停止；P0人工验收及新PR合并仍pending，不启动功能实现。

所有未定参数按 pending 管理，文档中示例和建议不自动升级为最终产品决定。

## 试玩移动原型

Godot 4.7.2 标准版导入 project.godot 后运行主场景。WASD 移动，按住 Shift 奔跑；青绿色角色与黄色障碍、房间边界碰撞。原型暂用行走 180、奔跑 300 像素/秒，脚底圆形碰撞半径 10 像素。构建包解压后保持 exe/pck 同目录，通过 FarmStory.exe 启动；游戏中没有存档。

## P1-04 历史试玩方法

主入口已改为选格原型，沿用 WASD/Shift。绿色框表示近距可选、红框表示超距、灰框表示障碍占用；左键确认后显示金色边框及坐标。48×48 像素格、脚底到格中心距离 ≤96 像素为本次可调试玩设置。超距需自行靠近，鼠标确认不执行农业操作。构建包解压后保持 exe/pck 同目录，运行 FarmStory.exe。

## P1-06 历史试玩方法

启动时未选中；数字键 1–6 或左键点击底部槽位切换，金框为当前槽位，左侧显示当前物品及数量。初始锄头/水壶各 1、测试种子 10，其余空；六槽与上限仅本次可调试玩值。WASD/Shift 与近距左键确认目标继续有效。当前选择不执行工具或农业，不扣除物品。

## P1-07 历史试玩方法

Godot 导入后运行 farming.tscn 主入口，或解压本次 Windows 包并保持 exe/pck 同目录，运行 FarmStory.exe。WASD/Shift 移动；启动未选择工具，数字键1选锄头后左键近处非障碍格开垦，3选测试种子播种，2选水壶浇水，也可点击底部槽位。

每格成功播种扣1粒，重复/非法操作不扣；允许先浇后种。棕色沟纹是耕地，黄色小粒是种子，深色加蓝点是湿润，三者可同时存在。每次左键按下操作一次，按住不连发。六槽与初始种子10、48像素格/96像素距离等仅临时试玩值。不扣体力/水量，无生长/收获/存档，重启恢复初始内容。

- [P1-06 快捷栏任务](docs/plans/P1-06_TOOL_HOTBAR.md) / [验证](docs/verification/P1-06_TOOL_HOTBAR_CHECKS.md)
- [P1-07 农业任务](docs/plans/P1-07_FARMING.md) / [验证](docs/verification/P1-07_FARMING_CHECKS.md)

## P1-08 历史试玩方法

运行新pickup.tscn主入口，或解压本次Windows包，保持exe/pck同目录后运行FarmStory.exe。移动、手动选工具、近距左键农业继续有效；靠近紫色种子包，按E拾取最近的一整堆，按住不连发。顶部显示目标数量/距离与成功或空间不足反馈，底部直接显示共享库存。

本次三堆为5、380、5粒测试种子。初始未先播种时，按此顺序拾取前两堆后，种子共395（99/99/99/98），余1空位无法整堆装入最后5粒，物品会留地；播种4格腾出空间后再按E可成功拾取，四堆均99。380仅为跨槽/背包满测试量。鼠标仍用于农业，地面包不碰撞，不做丢弃、拖放、生长/收获或存档，重启恢复初始内容。

- [P1-08 拾取任务](docs/plans/P1-08_PICKUP.md) / [验证](docs/verification/P1-08_PICKUP_CHECKS.md)

## P1-09 当前试玩方法

运行hud.tscn主入口，或解压本次Windows包并保持exe/pck同目录，运行FarmStory.exe。WASD移动、Shift奔跑，数字键1–6/点击切槽；1锄头开垦、3种子播种、2水壶浇水，左键近距使用；E拾取附近最近整堆。绿色/红色/灰色表示近距可选/超距/障碍，农业与拾取各有一行状态反馈。

右上日期、金币、体力的“—”表示尚未启用，不代表可花费资源或时间进度。底部显示当前库存与选中槽位；三堆5/380/5粒及背包满重试步骤沿用上一节。没有新增操作规则、生长、收获或存档，重启恢复原始测试内容。

- [P1-09 HUD任务](docs/plans/P1-09_HUD_INTEGRATION.md) / [验证及P0 AT-01～AT-07映射](docs/verification/P1-09_HUD_INTEGRATION_CHECKS.md)

## PR #10 技术评审与单独合并授权（2026-10-20）

用户在本聊天明确表示：“好，那你审核完就合并吧”。本轮据此只授权技术审核无阻塞后合并PR #10，合并后停止。该原话没有声明已试玩，不记录P1-09试玩认可，不代签AT-01～AT-07或P0整体验收；相关人工reviewer、reviewed_at、approval_evidence继续为null。

以最终expected_head_sha锁定受审HEAD、普通Merge Commit执行，仅PR #10；合并前后复核main、HEAD/base、文件范围及完整树。不预写合并成功；实际状态见[PR #10](https://github.com/wz901943-cmyk/farm-story/pull/10)，收据位于仓库外D:/farm/artifacts/PR10-review-20261020-01。合并后停止；P0整体人工验收仍pending，不启动乡村添色、生长/收获、WorldState/存档、Steam、CI或其他任务。

## 乡村添色方向

八大色域按线稿、淡彩、浓彩三阶段成长；色彩值与对应里程碑共同决定转换，奖励、视觉和存档状态一致且防重复。先验证自家院落与稻田最小测试田的“活动→进度→里程碑→显色→睡觉存档→重新加载”。本轮只更新设计，完整原表现已取回，详见[16条状态规则](docs/gdd/COLOR_RULES_V0.1.md)与[来源索引](docs/references/COLOR_SOURCE_20261020.md)；原型参数和未实现前置仍待落实，其他旧玩法的替换未在本次决定。详见[GDD V0.8第18节](docs/gdd/GDD_V0.8.md#18-乡村添色色域成长与世界反馈)。
