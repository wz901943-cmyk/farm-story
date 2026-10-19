# P1-04｜正交网格与近距离鼠标选格验证

日期：2026-10-19（Asia/Shanghai）。基线 main `959c8a1fdedf2782e0cfe0af8bcd5229abc63590`，PR #4 已合并；独立分支 feat/p1-04-grid-selection。

用户授权本任务，并另行确认 48×48 像素逻辑格、脚底到格中心直线距离 ≤96 像素可选、鼠标左键确认，均为可调试玩设置。范围见 [任务](../plans/P1-04_GRID_SELECTION.md)，原始实施不包含工具/农业或合并；本轮 PR #5 收尾确认另记于末尾，后续玩法仍不在范围内。

## 本次实际结果

本次沿用已核实的 Godot 4.7.2 标准版、Compatibility 与匹配 Windows x86_64 模板，在当前 Windows 主机重新执行以下适用检查；没有沿用旧运行结果冒充本次重跑。复现命令见 [环境](../development/ENVIRONMENT.md)。

| 检查 | 方法与证据 | 结果 |
|---|---|---|
| 资源导入 | --headless --import；import_verified.log | PASS：退出 0，无 ERROR/SCRIPT ERROR |
| 正常主入口 | --headless --quit-after 60；main_headless.log | PASS：退出 0，无错误 |
| 选格逻辑/输入分发 | --fixed-fps 60 --script res://tests/grid_selection_test.gd；grid_iteration_3.log | PASS：38 项，失败 0 |
| 移动回归 | 原 tests/movement_test.gd，60 物理帧率；movement_regression.log | PASS：35 项，失败 0；原移动实现和测试未改 |
| Debug/Release 导出 | 独立 --export-debug/--export-release；export_debug/release.log | PASS：两种退出 0，无错误 |
| Windows 真正独立运行 | 最终 r3 轮次直接运行两种 exe/pck，各两次启动/正常关闭 | PASS：4 次退出均 0，日志无 ERROR/SCRIPT ERROR |
| 原生鼠标/键盘与缩放选格 | 最终 window_checks_r3.json，各构建 20 项；SendInput 扫描码/鼠标与截图边框检查 | PASS：40 项；包括近/远/障碍/右键/UI、静止鼠标随移动更新、Shift、离窗/恢复、缩放后坐标映射 |
| 窗口缩放 | 1280×720 客户区变为 978×564，处理黑边与缩放坐标 | PASS：两种程序正常响应，缩放后仍选中预期格子 |
| 助手图像复核 | debug_near_r3、debug_resized_selection_r3、release_selected/far/blocked/resized_selection_r3 共六图 | PASS：三种状态与确认框可辨，中文字完整；不替代用户手感验收 |
| 包与源码对应/范围保护 | artifact_manifest.json、包内枚举与本地审计 | PASS：15 项受测输入、12 项本次产物、24 项历史产物、8 项原移动输入、7 份原始 TXT 一致；2 个 ZIP 完整，包内各 15 个资源无 tests/docs/bootstrap；19 项变更在范围内，相对链接无断链，计数见本地 JSON |
| 用户总体试玩认可 | 本聊天用户表示“可以，我试玩后感觉还行，进行下一步吧” | accepted；reviewer=本聊天用户，reviewed_at=2026-10-19（仅日期精度），approval_evidence=上述用户原话；不推断逐项操作清单 |
| CI/其他 Windows 主机/正式最低配置与性能 | 未配置/未执行 | NOT_RUN |

38 项选格检查覆盖：物理世界就绪门禁、半开边界和负偏移向下取整、全部 216 个中心坐标往返（合为一项检查）、24 个障碍相交格及排除玩家自身、距离恰为 96/稍内/稍外、对角欧氏距离、合法确认、按住/松开/右键/滚轮、超距/障碍/四边外点击、点击位置与当时角色距离重新校验、静止指针随角色移动更新、有效格上覆盖 UI 后确实消费点击、窗口退出/失焦清悬停、平移与缩放画布坐标转换。

原生测试通过截图颜色和边框位置检查可见行为，不声称直接读取了导出程序内部状态；精确边界与 GUI 消费逻辑由原生 SceneTree 测试另行验证。最后金色框只是历史确认，远离后不代表还能执行；本次没有农业执行接口。

## 交付与保护

本地独立目录 `D:/farm/artifacts/P1-04-20261019-01/`，不上传二进制/原始日志/截图。

- debug/、release/：各 FarmStory.exe、FarmStory.pck、Godot_LICENSE.txt、Godot_COPYRIGHT.txt、README.txt。解压后保持 exe/pck 同目录。
- FarmStory-P1-04-Windows-debug.zip 与 FarmStory-P1-04-Windows-release.zip。
- artifact_manifest.json 登记 12 项交付物及 15 项受测工程/场景/脚本/测试输入 SHA256；后续仅文档变更不改变这些受测文件。
- logs/ 保存导入、主入口、选格、移动回归、导出、每轮窗口运行及包枚举日志；最终成功原生窗口证据是 window_checks_r3.json，前两轮失败另存。
- screenshots/ 保留各轮图片，只有 r3 轮次的上述六张用于本次图像结论。
- verify_windows.py 在输入/截图前检查游戏前台窗口，按 PID 核对，只激活/缩放/关闭本次游戏；异常释放模拟输入。本地辅助脚本不进入游戏包。

原始 TXT、GDD/P0、P1-03 的两份场景/移动脚本/UID/测试及历史交付不变；project.godot 和导出预设按本次任务更新入口与版本。正式素材/地图规格、工具机制和完整 P0 尚未验收。

## 失败和仍存在的验证限制

- 初次选格测试脚本因 Node2D 返回值无法推断四个 Vector2 局部变量类型而解析失败，退出 1；显式声明类型后继续，grid_initial.log 保留。
- 第二轮本配置下使用 Input.parse_input_event 的鼠标事件未走预期的 Viewport/GUI 分发，13 项断言失败；改用根 Viewport.push_input(event,true) 后 38 项通过，仍经过 GUI 与 _unhandled_input，没有直接调用游戏点击函数代替输入。第二轮日志保留，不把失败记成通过。
- 首次窗口轮次 Debug 全部通过；Release 的“返回后再次确认近格”断言失败，整体 FAIL。该初轮没有返回坐标/失败瞬间截图，**根因未确证**，不能声称已定位为游戏问题或仅辅助脚本问题。原 window_checks.json 与日志保留。
- r2 诊断轮次因游戏未取得前台而在发送输入前被保护性停止，整体 FAIL；window_checks_r2.json 保留。辅助脚本随后改为只激活 PID 已确认的游戏并等待前台就绪，输入及截图再次核对前台；同时记录每步结果和返回位置。r3 同一代码/同一构建完整重跑通过，Debug/Release 返回位置均为 (300,421) 的截图测量值。
- 上述原生诊断期间没有修改游戏代码/场景或重新构建来绕过断言；最终通过结论只基于 r3 全套结果。先前未确证失败是本次自动化可靠性的限制，供评审/用户试玩时关注。
- Godot MCP 本次实测未连接，没有新增插件；使用命令行和原生 Windows 验证。

## 停止点

原始停止点已完成；用户已认可总体试玩，并在本轮明确收尾范围后回复“继续”，无阻塞则仅合并 PR #5 并停止，不延伸至工具、农业或背包。

## PR #5 本轮试玩认可与收尾授权（2026-10-19）

用户在本聊天表示“可以，我试玩后感觉还行，进行下一步吧”。助手随后明确本轮按上一阶段收尾顺序，仅记录 P1-04 总体试玩认可、评审 PR #5，无阻塞则合并并停止；用户随后回复“继续”。本轮据此仅收尾 PR #5，不扩展为 P1-05、工具/农业/背包或其他 PR 授权；不把总体反馈改写为逐项操作验收。

本轮技术评审 PASS，无未解决的合并阻塞问题。重新运行原有 Debug/Release（没有重建）：各 20 项原生输入/缩放检查通过，共 40 项；各两次启动与正常关闭，4 次退出均 0，日志无 ERROR/SCRIPT ERROR。历史首次窗口断言未在本轮复现，原失败记录及未确证根因仍保留；不把本轮通过当作根因已经定位。资源导入、38/35 项逻辑测试与构建没有在本轮重跑，依据受测源码/产物哈希关联既有证据。

本轮复核 19 项变更、完整远端/本地树、15 项受测输入、12 项本次交付物、24 项历史产物、7 份原始 TXT、8 项原移动输入和两份 ZIP 内容，均匹配。再次查看本轮 Release 确认/缩放截图，显示可接受。新运行日志/截图与审计保存在仓库外独立 PR5-review-20261019 目录，不覆盖原 manifest、原失败或成功记录。

最终受审提交由 expected_head_sha 锁定，使用普通 Merge Commit；合并前后核对 main、PR HEAD/base、文件范围与完整树，不预写合并成功。CI 未配置，不记作 CI PASS；用户总体认可不追溯代签早期验收。
