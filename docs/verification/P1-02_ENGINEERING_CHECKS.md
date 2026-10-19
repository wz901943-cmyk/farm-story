# P1-02｜工程初始化验证记录

日期：2026-10-19（Asia/Shanghai）。
基线 main：`399263229159c2bb8001bd9640856aa760bf6dc5`；分支：`feat/p1-02-bootstrap`。
原始初始化授权：用户确认当前文档基线，批准 4.7.2 标准版＋GDScript＋Compatibility，允许最小工程与匹配模板准备；完成验证并提交 PR 后停止，不合并。
原始授权、工程范围和复现命令见[环境说明](../development/ENVIRONMENT.md)。

## 实际环境与来源

- Windows：Microsoft Windows 11 家庭版 中文版，10.0.26200，64 位（本轮正常权限下 CIM 只读查询）。
- GPU：AMD Radeon(TM) 780M；Windows 驱动版本 32.0.21030.1005。
- 运行日志：OpenGL API 3.3.0 Core Profile Context 25.10.30.01.250923 — Compatibility — AMD Radeon(TM) 780M。没有改用其他渲染器。
- Godot：`4.7.2.stable.official.ed1daf0bf`；标准版，非 .NET；`--version` 退出码 0。
- 编辑器位于 `D:/farm/.tools/godot-4.7.2/editor/`，使用 `_sc_` 便携模式；原始 `D:/godot` 文件未修改。
- 模板包 `version.txt` 为 `4.7.2.stable`；安装四个 Windows x86_64 Debug/Release 主程序/console 模板及 version.txt，未配置其他平台。
- 官方来源：`https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/` 下的标准 Windows ZIP、标准模板 TPZ 与 SHA512-SUMS.txt。两个包均与官方校验文件一致；本机两个编辑器可执行文件也与官方 ZIP 内对应内容 SHA256 一致。

| 包 | SHA512（已与官方 SHA512-SUMS.txt 核对） |
|---|---|
| Godot_v4.7.2-stable_win64.exe.zip | 83decd58fdf67b9d657958a1ae6bf1929c20785315a81effe245874cdc57acb709bf868e00778a96984338c1b29dafdb453c6847747694621c6ecf5da2259993 |
| Godot_v4.7.2-stable_export_templates.tpz | ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079 |

包校验及安装文件 SHA256 细目保存在 `D:/farm/.tools/godot-4.7.2/` 的 engine_provenance.json、template_provenance.json、installed_templates.json。模板 TPZ 为完整官方包，安装仅取本任务所需平台。
外部 SHA512 清单与发布包均来自官方 HTTPS 来源；没有额外声称独立签名验证。

## 已执行检查

下表日志均位于 `D:/farm/artifacts/P1-02-20261019-01/logs/`。调用方式为环境说明中的本机命令，每次显式指定 --log-file。

| 检查 | 实际方法 | 结果 |
|---|---|---|
| 版本 | console.exe --version | PASS：完整版本匹配，退出 0 |
| 资源解析与导入 | --headless --path 项目 --import | PASS：正常权限下重跑退出 0，import_verified.log 无 ERROR |
| 运行入口 | --headless --path 项目 --quit-after 120 | PASS：退出 0，headless_start.log 无 ERROR |
| Debug 导出 | --headless --path 项目 --export-debug 'Windows Desktop' 外部输出.exe | PASS：退出 0，export_debug.log 无 ERROR |
| Release 导出 | 同上，使用 --export-release | PASS：退出 0，export_release.log 无 ERROR |
| Debug 独立运行 | 直接启动 debug/FarmStory.exe，按进程 ID 检查窗口并发送系统关闭消息；再启动一次 | PASS：两次均正常关闭，退出码 0，运行日志无 ERROR |
| Release 独立运行 | 直接启动 release/FarmStory.exe，同上；再启动一次 | PASS：两次均正常关闭，退出码 0，运行日志无 ERROR |
| 窗口缩放 | 两种产物各一次从 1280×720 客户区改到 978×564 | PASS：窗口响应正常、尺寸改变、文字可见且没有裁切 |
| 助手图像复核 | debug/release 的 initial/resized 四图及 release_client.png | PASS：标题/中文状态/环境文字可读；不等于用户人工验收 |
| 包完整性 | Python zipfile.testzip，对 Debug/Release 交付 ZIP | PASS：均返回 None |
| 文档/范围/哈希 | check_scope.py、Git 过滤后 blob 哈希、git diff --check | PASS：26 文件、15 个变更（10 修改/5 新增）、51 相对链接无断链；11 基线 blob 和 7 原始 TXT 未变；受测三份源文件 SHA256 未变 |
| 游戏业务逻辑测试 | 无 .gd、无业务逻辑 | NOT_RUN（本次不适用，不编写凑数测试） |
| 游戏手感/最低配置/其他 Windows 主机 | 未执行 | NOT_RUN |
| CI | 未配置、未执行 | NOT_RUN |
| 用户最终人工验收 | 待用户实际确认 | pending |

原生 Windows 验证仅操作本次启动的进程/窗口：枚举其 PID、检查响应、调整大小、截取其窗口/客户区、发送 WM_CLOSE，并记录退出码。未强制结束其他进程。
Debug 自动添加 `(DEBUG)` 标题后缀，Release 无后缀。截图助手已逐张查看；没有把窗口存在或构建成功当作文字显示已验证。

## 本地交付物

目录：`D:/farm/artifacts/P1-02-20261019-01/`。

| 文件 | 字节数 | SHA256 |
|---|---|---|
| debug/FarmStory.exe | 103035904 | 89a17001fb245d984782704d37348a8d698a1d89006a55d83a3c74d09ab51822 |
| release/FarmStory.exe | 109127680 | 9ac2daa5ecf87b83e94967fdac2f522769e03c9eddd61e26ffda830bab7340eb |
| 两种构建各自的 FarmStory.pck | 3104 | ad1feb71da97d64e46a8f7fe4348ae945def7a0498916c782d55cb3537d48635 |
| FarmStory-P1-02-Windows-debug.zip | 34397838 | 33183bfa6bdaff04cde0d4b5b6ce54fc00c694af2a2c24a1b0dbaba36f8ae40f |
| FarmStory-P1-02-Windows-release.zip | 38045886 | 40a5a563262e367974e6cd017b8161db77bb04028b4761a3fd700af7ddd727e3 |

exe 与同目录 pck 需一起保留；ZIP 解压后再启动。包内同时保留 Godot 官方 LICENSE/COPYRIGHT 文本和简短运行说明。
完整产物哈希与受测源文件 SHA256 见本地 artifact_manifest.json；四次窗口启动/关闭详情见 window_checks.json。包、截图、原始日志和本机验证辅助脚本只保存于本地，不上传 Git。
截图路径为 screenshots/debug_initial.png、debug_resized.png、release_initial.png、release_resized.png；仅客户区预览为 screenshots/release_client.png。

## 受测源文件

构建发生在提交前；随后仅更新文档。最终提交前对三份受测输入再次核对哈希，不能仅凭提交号推断运行证据。

| 文件 | 构建时 SHA256 |
|---|---|
| project.godot | aef73cc0e038c569d194d4666b04a9efda787db4718a62ebbaa0fe5a9900eeff |
| export_presets.cfg | d2658858598259058ea16603cd28a1b2c3b16eb7d887b40f2bd6facc46f3374f |
| scenes/bootstrap/main.tscn | 7dc3bddcdae1c05876f76bc9523933c398ac0d4d31c20240ac6a34bf912c0a41 |

## 失败与修正过程（保留记录）

- 本地 Git 克隆首次因沙箱内凭据助手进程错误失败；正常本机凭据访问下重试成功，未重写远端或更改身份。
- 第一次 headless import 退出 0，但有用户目录权限 ERROR，判为 FAIL；便携编辑器的沙箱内重试仍有 user:// 权限 ERROR，也判为 FAIL。正常目录权限下重跑无 ERROR 后才记为 PASS。
- 失败日志保留为 import_initial_permission_failure.log、import_portable.log；成功日志为 import_verified.log。
- 窗口验证脚本初版过早读取空标题，并曾要求 Debug 标题与 Release 完全相同；已改为等待标题就绪并接受 Godot 的 Debug 后缀。修正验证辅助脚本后重跑，未修改应用逻辑来掩盖失败。
- 范围检查脚本初版将 Windows 检出时的 CRLF 原始字节与 Git 仓库 LF blob 直接比较，误报 .gitattributes 变化；改为 Git hash-object --path 按仓库过滤规则比较，确认其 blob 未变。原始 TXT 与受测输入仍比较实际文件 SHA256。
- Godot MCP 未连接；没有为此安装插件或把 MCP 当作构建前提。
- 首次 API 发布元数据查询触发公共速率限制，改从官方发布资产 HTTPS 地址取得包；没有使用第三方镜像或更换版本。

## 官方依据与停止点

[稳定版归档](https://godotengine.org/download/archive/4.7.2-stable/)、[4.7 CLI](https://docs.godotengine.org/en/4.7/tutorials/editor/command_line_tutorial.html)、[Windows 导出](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_windows.html)、[数据路径/便携模式](https://docs.godotengine.org/en/4.7/tutorials/io/data_paths.html)用于核对来源与操作方法；项目结果以实际日志和截图为准。
初始化阶段仅当前机器技术验证，不宣称商业兼容性、性能或 P0 可玩原型通过。原始授权在提交 PR 后停止；本轮另行授权 PR #3 条件合并，合并后停止，不启动后续玩法。

## PR #3 本轮技术评审（2026-10-19）

- 用户授权原文：“帮我评审 PR #3，没有阻塞问题就合并，合并后停止，不开始后续开发。”
- 评审起点 HEAD：`ca8f4f41a47acf54f2f2dc5d45688febfa67bd14`；main 基线：`399263229159c2bb8001bd9640856aa760bf6dc5`。本轮只同步当前授权与评审记录，不修改三份受测工程输入。
- 工程、主场景、Windows 导出预设与 GDD/P0、限定任务范围一致；没有游戏业务逻辑、插件或其他平台导出。
- 本轮实际执行 evidence audit：三份受测源文件 SHA256 与构建 manifest 一致；12 项交付物 SHA256 全匹配；两份 ZIP 的 testzip 通过，包内 exe/pck 与对应产物哈希相同；7 份原始 TXT 未变。
- 原始成功日志重新读取，无 ERROR/SCRIPT ERROR；原窗口记录含 Debug/Release 各两次正常关闭，均为退出码 0。本轮再次查看 Release 客户区及 Debug 缩放截图，文字显示可接受。
- 本轮没有重跑资源导入、构建或窗口操作；上述运行结果沿用原始记录，并用受测源文件/提交/产物哈希建立对应关系，不把历史测试冒充本轮重跑。
- 本轮授权/记录修订后，再核对最终文件树、受测源文件、链接、变更范围与合并前状态。CI 未配置，不将无 checks/status/workflow 当作 CI PASS。
- 结论：助手技术评审 PASS，无未解决的合并阻塞问题。用户已提供条件合并授权，不代表独立人工体验验收已通过；该项仍保持 pending。
- 受审最终 HEAD 由合并操作的 expected_head_sha 锁定，合并前后证据及本轮 JSON 审计保存在本地 `D:/farm/artifacts/PR3-review-20261019/`；实际合并状态以 GitHub PR #3 为准。
