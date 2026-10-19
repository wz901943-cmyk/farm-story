# P1-01｜文档与只读核验记录

日期：2026-10-19（Asia/Shanghai）。任务为状态同步与工程初始化方案，不涉及游戏工程实现。
基线 main：`219beee5752996631bf6e34d62ff9fdfbe26a2b2`；基线树：`9f44aabadf37f603e21a80be9eb59616ff03c749`。

## 已执行的远端核验

| 项目 | 方式 | 实际结果 |
|---|---|---|
| PR #1 | GitHub PR 元数据及 REST GET pulls/1 | PASS：closed、merged=true；合并操作者 wz901943-cmyk |
| 合并时间 | PR merged_at | 2026-10-19T05:59:23Z，即北京时间 13:59:23 |
| main HEAD | GET branches/main | PASS：与 PR 合并提交一致 |
| 基线文件范围 | GET git/trees/219beee…?recursive=1 | PASS：truncated=false，19 文件；无工程、源码、二进制资源 |
| 权威输入 | 逐文件读取基线 19 文件 | PASS：全部可读取；已读 AGENTS/进度/GDD/P0/六份 ADR/门禁/登记 |
| 历史人工验收 | 读取 PR 描述和 discussion timeline | UNVERIFIED：可读取材料仅有待验收的技术复核，未发现独立最终验收记录 |
| 历史合并授权记录 | 同上 | UNVERIFIED：实际合并已确认，不倒填合并前授权 |

## 已执行的本机与官方资料核验

- PASS：官方 [4.7.2 归档](https://godotengine.org/download/archive/4.7.2-stable/)、[4.7 渲染器说明](https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html)、[4.7 命令行说明](https://docs.godotengine.org/en/4.7/tutorials/editor/command_line_tutorial.html)可读取；仅据此形成待审技术建议。
- PASS：`& 'D:\godot\Godot_v4.7.2-stable_win64_console.exe' --version`，退出码 0；输出 `4.7.2.stable.official.ed1daf0bf`。
- PASS（位置检查）：`Test-Path` 检查默认 `%APPDATA%/Godot/export_templates/4.7.2.stable` 及 Windows Debug/Release 模板文件，均为 false。只证明默认位置未找到，不证明所有自定义位置都不存在。
- PASS（环境读取）：`[System.Environment]::OSVersion.VersionString` 为 `Microsoft Windows NT 10.0.26200.0`；`Is64BitOperatingSystem=True`。
- UNVERIFIED：`Get-CimInstance Win32_OperatingSystem/Win32_VideoController` 返回“无法从客户端中访问 CIM 资源”；未取得 GPU/驱动信息。
- UNVERIFIED：Godot MCP `get_info` 报告未连接 `ws://127.0.0.1:6550`；未借此推断工程可运行。
- PASS（范围检查）：D:\farm 未发现 Git 工作副本；原始 7 份 TXT 已做修改前 SHA256 记录。本次另建审阅副本，未编辑原始 TXT。
- 未打开 Godot 编辑器；未下载、安装或启用模板、插件、依赖。

## 本次文档检查

文档检查结果：PASS。实际执行 `python D:\farm\review\P1-01\check_documents.py`，退出码 0：21 个文件，11 个 Markdown 变更，10 个基线文件 Git blob SHA 未变；38 个相对链接无断链；7 份原始 TXT 的 SHA256 全部未变。
另已人工逐项核对授权语义、历史记录、建议状态和原型排除项；结构检查不能代替用户对内容的人工验收。
检查范围：预期 21 文件中仅 11 份 Markdown 变化（9 修改、2 新增）；其余 10 个基线文件保持原 Git blob SHA，包括 GDD/P0/PLAT、ADR-T0-02/03/04 与素材登记和 Git 配置。
检查相对链接、变更白名单、无工程/源码/二进制新增、原始 TXT 哈希及状态语义。
检查脚本和 JSON 明细仅保存于本地审阅目录，不进入项目源码范围。

## 实施与验收状态

| 项目 | 状态 | 原因 |
|---|---|---|
| 资源导入/工程解析 | NOT_RUN | 本次没有 Godot 工程 |
| 自动化游戏逻辑测试 | NOT_RUN | 本次没有游戏代码 |
| Windows Debug/Release 导出与独立启动 | NOT_RUN | 本次为文档准备；模板也尚未在默认目录发现 |
| Compatibility 图形/性能验证 | NOT_RUN | 未启动工程，GPU/驱动未核实 |
| 人工游戏手感验收 | NOT_RUN | 尚无可操作原型 |
| CI | NOT_RUN | 未获授权配置 |
| P1-01 人工文档验收 | pending | 由用户评审，不由助手勾选 |
| 技术选型最终冻结 | pending | 本次方案为 proposed |
| 新 PR 合并 | pending | 需用户单独明确授权 |
| P1-02 工程创建/编码 | 未授权 | 提交或合并文档均不自动授权实施 |

## 复核边界

PR 链接、最终提交、diff 文件清单以及 main 是否保持不变，以本次实际创建的待审 PR 和远端复读结果为准。
本文件不将未来验证命令、历史文档复核、版本输出或合并事实冒充本次游戏测试或人工验收。
