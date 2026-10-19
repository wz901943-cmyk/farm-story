# P1-04｜正交网格与近距离鼠标选格

- 日期：2026-10-19；状态：review；PR #5 已提交待审、未合并，独立人工体验验收 pending。
- 基线：PR #4 已合并，main `959c8a1fdedf2782e0cfe0af8bcd5229abc63590`。
- 用户在上轮明确下一项为 P1-04 后授权“下一步吧”，范围为本次实现、适用验证与待审 PR；不包含合并或后续玩法。
- 用户另行选择“采用这组参数（推荐）”：48×48 像素逻辑格；脚底到格子中心的直线距离 ≤96 像素可选；鼠标左键确认。仅本次可调试玩值，不冻结正式配置。

## 任务范围

以 P1-03 移动房间为基础增加独立继承场景，保留原角色、移动场景和测试。显示正交网格、角色脚底距离圆、当前格子与合法性反馈；左键只确认合法目标并显示结果，不执行农业操作。

本次测试网格原点 (64,184)，24 列×9 行，半开区域 [64,1216)×[184,616)。像素到格坐标向下取整；范围按角色脚底至格子中心的欧氏距离计算，恰好 96 可选。测试房间的任一静态障碍与格内部相交，则整格标为占用（忽略 0.1 像素边界接触）；角色自身不占用格子。静态障碍信息在物理世界就绪后生成一次；本任务没有动态放置/拆除。

绿色可选，红色超距，灰色障碍；网格外不高亮。最后确认的目标用独立金色边框显示，只代表过去的确认；每次点击重新校验当时的格子/距离/障碍，不把旧确认作为执行权限。UI 消费点击后不确认地图目标；松键/右键/滚轮不确认，按住左键不自动连发；鼠标离开窗口或失焦清除悬停。超距只提示靠近，不自动寻路。

## 实现与文件范围

- 新增 scenes/prototype/grid_selection.tscn 与 scripts/prototype/grid_selection.gd 及其 UID。
- 新增 tests/grid_selection_test.gd 及 UID；保留 P1-03 移动回归入口。
- 修改 project.godot、export_presets.cfg，入口/导出改为选格场景及其生产依赖，排除 tests/docs。
- 同步 AGENTS、README、PROJECT_PROGRESS、ADR-T0-02/05/06、环境、登记与本次验证记录；不改 GDD/P0、原始 TXT、P1-03 代码/场景/测试或历史产物。

## 验证与停止点

原生 SceneTree 检查坐标边界、96 像素边界、对角距离、障碍排除自身、非法点击不改变上次确认、点击位置即时校验、静止鼠标随角色移动更新、UI 输入隔离、失焦/鼠标离开与缩放坐标转换，并回归既有移动。独立 Windows Debug/Release 导出后实际验证鼠标/键盘/缩放/关闭，保存日志、截图、受测输入及产物哈希；用户另行试玩。

完成实现、验证和待审 PR 后停止；不合并。工具/农业/背包/拾取/生长/存档/NPC/战斗/Steam/CI/正式素材均不在本任务内。

- [x] 静态/资源与范围检查。
- [x] 选格自动化及移动回归。
- [x] Windows Debug/Release 导出、真实输入、缩放、正常关闭与助手图像复核。
- [x] 包与受测源码/历史产物保护审计；真实结果和早期失败限制见 [验证](../verification/P1-04_GRID_CHECKS.md)。
- [x] 提交 PR #5，待审、未合并。
- [ ] 用户独立人工体验验收。

依据：[P0](../prototype/P0_V1.0.md)、[ADR-T0-02](../decisions/ADR-T0-02.md)。API 核对：[输入分发](https://docs.godotengine.org/en/4.7/tutorials/inputs/inputevent.html)、[CanvasItem](https://docs.godotengine.org/en/4.7/classes/class_canvasitem.html)、[物理形状查询](https://docs.godotengine.org/en/4.7/classes/class_physicsshapequeryparameters2d.html)；文档不替代实测。
