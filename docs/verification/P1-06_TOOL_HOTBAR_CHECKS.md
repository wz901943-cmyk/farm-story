# P1-06｜快捷栏与工具选择验证

日期：2026-10-19；基线 main `050e1479ae97213eeddd87cc8c4fe04337e55c33`；分支 `feat/p1-06-tool-hotbar`。用户授权下一项并另行确认六槽/1–6/左键及初始物品/上限，仅可调试玩值。任务见 [P1-06](../plans/P1-06_TOOL_HOTBAR.md)。

本次证据/交付放在仓库外新目录 `D:/farm/artifacts/P1-06-20261019-01`，不覆盖历史输出。沿用 Godot 4.7.2.stable.official.ed1daf0bf 标准版/GDScript/Compatibility，现有 Windows x86_64 模板，无新增依赖。以下为实际结果，未以测试计划替代证据。

| 检查 | 实际结果 | 证据 |
|---|---|---|
| 资源导入、主入口 | PASS；无 ERROR/SCRIPT ERROR，正常退出 0 | logs/import_1.log、main_headless.log |
| 快捷栏场景输入/共享状态 | PASS：49 项，失败 0；正常 Viewport GUI 与按键分发 | logs/hotbar_2.log；tests/tool_hotbar_test.gd |
| 原模型/选格/移动 | PASS：58 / 38 / 35 项，失败 0；旧脚本未改 | logs/model_regression.log、grid_regression.log、movement_regression.log |
| Debug/Release 导出 | PASS；分别独立导出，退出 0 | logs/export_debug.log、export_release.log |
| 两 PCK 内场景与模型 | PASS：每包各 58 项模型及 49 项快捷栏，由同版本编辑器加载 PCK、包外测试入口 | logs/pack_*_model.log、pack_*_hotbar.log；不是标准模板逐项运行这些契约的证据 |
| PCK 隔离与完整性 | PASS：各 33 个生产资源，全部模型、界面和原型定义在包内，无 tests/docs/bootstrap | logs/pack_*_contents.log、pack_checks.json |
| 独立程序原生输入与缩放 | PASS：Debug/Release 各 40 项，共 80 项；实际数字键 1–6、左/右键、空槽、地图目标、焦点恢复及缩放后选择 | window_checks_p106.json；每种还含既有移动/选格回归 |
| 启动/重启/正常关闭 | PASS：每种两次，共 4 次退出 0；重启均未选中，无存档；Compatibility 日志无 ERROR/SCRIPT ERROR | logs/*_window_*_p106.log；对应 JSON |
| 助手图像复核 | PASS：三图，初始未选中、种子数量 10/金框、缩放后空槽 4 清楚，中文和提示无裁切 | debug_initial_1_p106、release_hotbar_seed_p106、release_resized_hotbar_p106；不替代用户体验验收 |
| 包与保护审计 | PASS：两个 ZIP 各五文件、12 项产物、34 项受测输入哈希匹配；334 份旧证据和 7 份 TXT 不变 | artifact_manifest.json、evidence_audit_*.json |
| 用户人工验收 | pending；reviewer=null，reviewed_at=null，approval_evidence=null | 不沿用历史试玩认可 |
| CI/其他主机/正式性能 | NOT_RUN；未配置/未执行 | 不记作 CI PASS |

本次只切换与显示，不操作土地、不扣种子；不是完整背包或农业系统。参数不冻结正式游戏。实现和适用验证及待审 PR 完成后停止，不自动合并。

## 覆盖与证据边界

49 项场景检查覆盖初始配置与上限、无自动选中、全部数字/鼠标槽位、唯一选中框、空槽、echo/组合键、文本输入焦点优先、Space/Enter 不误选、实时数量增减/失败不变/耗尽/重填、UI 放在合法地图目标上时消费按钮及背景点击、CanvasLayer 坐标、重绑定时旧信号断开及退出清理。测试中的库存增减仅驱动同一生产视图检验同步，游戏没有新增调试增减按钮。

独立程序真实操作经生产启动器和 Inventory 驱动界面，补足此前 P1-05 未接入实际窗口操作的场景；但不能把这些原生选择检查说成全部模型边界契约已在标准模板逐项运行。全套场景/模型包内契约仍由同版本编辑器加载 PCK 执行。正式硬件/性能和其他主机覆盖未做。

## 失败与修正

首轮 hotbar_1.log 报 InputMap 动作 select_slot_1 不存在，因配置名称误带一个加号；49 项中“数字键选择槽位 1”失败。已修正生产 InputMap 名称，完整重跑 49 项通过且无 ERROR，再执行回归与导出/包/独立窗口验证。首轮日志保留，不将其改写为成功。

既有 P1-04 未确证根因、P1-05 漏脚本的旧包/日志和无效脚本入口尝试继续保留，不宣称历史根因已解决。

## 范围与停止点

基线 54 个文件中，42 个范围外文件保持原字节（包括原模型、移动/选格场景脚本与旧测试）；24 项变更符合本任务清单。全部 334 份旧证据/产物与 7 份 TXT 哈希不变，34 项受测输入与 12 项交付物关联，两个 ZIP payload 与受测程序一致，115 个文档相对链接有效。最终受审 HEAD/远端树在提交后再核对。

当前完成实现和适用技术验证，[PR #7](https://github.com/wz901943-cmyk/farm-story/pull/7) 已提交待审、未合并，本轮在此停止。用户另行试玩，本次人工验收和新 PR 合并授权 pending，不启动农业或拾取。
