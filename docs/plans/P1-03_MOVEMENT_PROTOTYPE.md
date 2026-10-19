# P1-03｜角色移动与碰撞原型

- 日期：2026-10-19；状态：review；PR #4 已提交待审、未合并，独立人工体验验收 pending。
- 基线：PR #3 已合并，main `5cd674f77009412b643de6ebe56799c56fa6aa57`。
- 用户任务授权：“好，你进行下一步吧”，指向角色移动与碰撞原型、验证并提交待审 PR。
- 用户参数确认：“采用这组参数（推荐）”，对应行走 180 像素/秒、奔跑 300 像素/秒、脚底圆形碰撞半径 10 像素。仅为本次可调试玩参数，不冻结商业版数值。
- 不据此代签 P1-02 或本次人工验收；不延伸为 PR 合并授权。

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

完成实现、适用检查和待审 PR 后停止；人工体验验收 pending，合并需单独授权，不开始下一个玩法任务。

## 验收清单

- [x] 技术检查：四方向与四对角行走/奔跑；对角无额外速度。
- [x] 技术检查：对向键抵消、松键停止、松 Shift 恢复行走、切出应用不残留输入。
- [x] 技术检查：奔跑无法穿过边界/障碍，贴墙可沿切向继续移动。
- [x] 静态/资源检查、真实逻辑测试、Windows Debug/Release 独立验证及证据，见 [验证记录](../verification/P1-03_MOVEMENT_CHECKS.md)。
- [ ] 用户最终人工手感验收（不由助手勾选）。

依据：[P0 V1.0](../prototype/P0_V1.0.md)、[ADR-T0-02](../decisions/ADR-T0-02.md)、[ADR-T0-05](../decisions/ADR-T0-05.md)。
API 方法核对：[CharacterBody2D](https://docs.godotengine.org/en/4.7/classes/class_characterbody2d.html)、[Input](https://docs.godotengine.org/en/4.7/classes/class_input.html)、[Windows 导出](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_windows.html)。API 文档不代替项目实测。
