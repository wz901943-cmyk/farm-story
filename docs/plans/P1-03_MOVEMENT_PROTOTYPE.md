# P1-03｜角色移动与碰撞原型

- 日期：2026-10-19；状态：技术评审 PASS、用户总体试玩已认可，本轮已获 PR #4 条件合并授权；实际合并结果见 PR 页面。
- 基线：PR #3 已合并，main `5cd674f77009412b643de6ebe56799c56fa6aa57`。
- 用户任务授权：“好，你进行下一步吧”，指向角色移动与碰撞原型、验证并提交待审 PR。
- 用户参数确认：“采用这组参数（推荐）”，对应行走 180 像素/秒、奔跑 300 像素/秒、脚底圆形碰撞半径 10 像素。仅为本次可调试玩参数，不冻结商业版数值。
- 上述原始实施/参数授权不自动包含人工验收或合并；本轮用户的试玩认可与 PR #4 条件合并授权单独记录如下，不追溯代签 P1-02。

## 范围与实现

P0 AT-01：WASD 连续移动、按住 Shift 奔跑、四边边界与矩形占位障碍碰撞、对角方向归一化。原生基础形状占位；独立测试房间，没有农田格子或正式美术。角色碰撞中心位于脚底，半径 10；身体显示可延伸到碰撞圆上方。

使用 CharacterBody2D 的俯视移动模式及 move_and_slide，InputMap 的物理 WASD 键位与 Shift。松键即停止；失去应用焦点时释放按键状态，避免切回后持续移动。速度在角色的导出属性中可调，调整需重新记录受测值。

本次原生 SceneTree 测试入口不引入第三方框架或插件。以 30/60/120 物理帧率检查同一生产场景、实际输入事件、位移与引擎碰撞；帧率是测试条件，不是正式性能承诺。Debug/Release 各独立导出，检查真实窗口、原生键盘事件、缩放及正常关闭；用户另行确认手感。

## 文件范围

- project.godot、export_presets.cfg：移动场景入口、输入映射、只导出游戏依赖，不导出 tests。
- scenes/prototype/player.tscn、movement.tscn 与 scripts/prototype/*.gd：角色与测试房间。
- tests/movement_test.gd：同一角色/场景的自动化回归。
- AGENTS.md、README.md、PROJECT_PROGRESS.md、相关 ADR、问题登记、环境和验证记录：同步本次授权与真实结果。
- 不改 GDD/P0 产品范围、P1-02 启动场景、原始策划 TXT、既有构建与证据。

## 排除与停止点

不实施网格/选格/交互距离/工具/农业/背包/拾取/存档/NPC/战斗/Steam/CI/正式素材。Q-04 的交互距离与提示、Q-05 的农田碰撞等仍 pending；本次脚底碰撞不等于冻结这些后续项目。

原始实施在待审 PR 后停止，已执行；本轮新授权记录总体试玩认可、评审 PR #4，无阻塞则合并后停止，不开始下一个玩法任务。

## 验收清单

- [x] 技术检查：四方向与四对角行走/奔跑；对角无额外速度。
- [x] 技术检查：对向键抵消、松键停止、松 Shift 恢复行走、切出应用不残留输入。
- [x] 技术检查：奔跑无法穿过边界/障碍，贴墙可沿切向继续移动。
- [x] 静态/资源检查、真实逻辑测试、Windows Debug/Release 独立验证及证据，见 [验证记录](../verification/P1-03_MOVEMENT_CHECKS.md)。
- [x] 用户本人确认本次总体试玩可接受（据本聊天原话记录，不虚构逐项验收）。

依据：[P0 V1.0](../prototype/P0_V1.0.md)、[ADR-T0-02](../decisions/ADR-T0-02.md)、[ADR-T0-05](../decisions/ADR-T0-05.md)。
API 方法核对：[CharacterBody2D](https://docs.godotengine.org/en/4.7/classes/class_characterbody2d.html)、[Input](https://docs.godotengine.org/en/4.7/classes/class_input.html)、[Windows 导出](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_windows.html)。API 文档不代替项目实测。

## PR #4 本轮试玩确认与条件合并（2026-10-19）

用户在本聊天表示“可以，我试玩过了，下一步是什么”，随后在助手已明确本轮下一步为“记录本次试玩验收，评审 PR #4，无阻塞则合并，合并后停止”后，回复“我试玩后觉得可以，下一步吧”。本轮据此记录 P1-03 的总体试玩认可，并执行 PR #4 技术评审及条件合并；不把用户回复改写为逐项按键验收清单或 P1-04 授权。
