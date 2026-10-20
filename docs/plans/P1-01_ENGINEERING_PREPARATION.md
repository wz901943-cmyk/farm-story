# P1-01｜状态同步与工程初始化方案 V0.1

> **历史准备方案｜不代表当前路线或授权。** 工程初始化和旧 P0 分步已形成历史交付；当前设计、架构和制作顺序分别见 [Demo GDD](../gdd/DEMO_V0.1.md)、[架构衔接](../development/DEMO_V0.1_ARCHITECTURE.md) 与 [Demo 路线图](DEMO_V0.1_ROADMAP.md)。旧商业范围与长期系统已被 [DEMO-BASELINE-01](../decisions/DEMO-BASELINE-01.md) 取代。以下历史正文保留。

- 日期：2026-10-19（Asia/Shanghai）
- 当前任务：状态同步、只读技术核验、工程初始化方案与待审 PR。
- 状态：技术建议 proposed；独立人工验收 pending；文档技术复核 PASS；已获条件合并授权，实际结果以 PR #2 为准。
- 授权依据：用户在确认“先同步状态和准备方案，方案确认后再创建 Godot 工程”后明确回复“好，那你帮我做吧”。
- 本次授权不含：批准历史验收、最终冻结技术、创建工程、编写游戏代码、安装依赖、游戏构建、CI、Steam 接入或其他 PR 合并。
- 后续授权：2026-10-19 用户在本聊天明确表示：“评审完你要是觉得可以就合并”。该授权仅适用于 PR #2，条件为技术评审通过；不追认为 PR #1 人工验收，不冻结技术建议，不授权工程创建或编码。
- 下文 P1-02 是为下一项工程初始化任务提出的编号和范围，尚未获实施授权。

## 1. 合并事实与验收记录

| 项目 | 已核实记录 |
|---|---|
| 仓库 | wz901943-cmyk/farm-story，私有，默认 main |
| PR #1 | closed / merged；非 Draft |
| 合并时间 | 2026-10-19 13:59:23，北京时间（API：2026-10-19T05:59:23Z） |
| 合并操作者 | wz901943-cmyk |
| 合并提交及本次基线 | 219beee5752996631bf6e34d62ff9fdfbe26a2b2 |
| main 文件树 | 完整递归查询，19 个文件，只有文档与治理配置 |
| 历史技术复核 | PR #1 评论记录文档技术复核 PASS，属于历史结论；本次另做文档检查 |
| P1-00 人工验收 | 本次可读取的 PR 描述和讨论未提供独立明确的最终人工验收记录；保持 unverified |
| 历史合并授权 | 实际合并已发生；不据此补写合并前存在独立授权记录 |
| 当前任务授权 | 本方案准备、状态同步及技术评审；通过后合并 PR #2；不追认为 P1-00 最终人工验收 |

人工字段：reviewer=null；reviewed_at=null；approval_evidence=null。操作者记录不自动填入人工验收字段。
合并事实已完成，但 P1-00 的人工验收记录仍需负责人确认；不把这一记录缺口误写为 PR 尚未合并。

证据：[PR #1](https://github.com/wz901943-cmyk/farm-story/pull/1)、[合并提交](https://github.com/wz901943-cmyk/farm-story/commit/219beee5752996631bf6e34d62ff9fdfbe26a2b2)、[历史文档复核](https://github.com/wz901943-cmyk/farm-story/pull/1#issuecomment-6260709492)。

## 2. 只读环境核验

| 检查 | 实际结果 | 能证明的范围 |
|---|---|---|
| Windows 进程环境 | Microsoft Windows NT 10.0.26200.0；64 位 | 当前主机环境；不是正式 Windows 支持范围 |
| 本地编辑器 | D:\godot\Godot_v4.7.2-stable_win64.exe 存在 | 文件存在，不代表图形渲染实测通过 |
| console --version | 4.7.2.stable.official.ed1daf0bf；退出码 0 | 本机命令行可执行并报告版本 |
| PATH | godot/godot4 未找到 | 后续使用已核实的绝对路径；不宣称本机没安装 Godot |
| 默认导出模板目录 | %APPDATA%/Godot/export_templates/4.7.2.stable 不存在 | 仅检查默认位置；未排查全部自定义路径 |
| Godot MCP get_info | 无法连接 ws://127.0.0.1:6550 | 未获得在线工程信息；不把连接失败当作引擎故障 |
| OS/GPU CIM 查询 | 无法从客户端访问 CIM 资源 | GPU 型号/驱动/图形兼容性未验证 |
| 工作目录 | D:\farm 尚非 Git 检出，仅原始策划 TXT 与本次审阅副本 | 后续工程执行前需获得真实 Git 工作副本 |

本次只执行 --version，没有打开编辑器或运行项目。未下载编辑器、导出模板、测试插件或其他依赖。
本地可执行文件 SHA256 仅用于复现，不等同于完成官方签名/发布包来源核验：

- console：C8F0A6BC45A19B33541501E57F6F7CD972AB18453743266339D495CBBE846643
- editor：AB1824F85BFD8E0E4128182C000C4003A3E042245B2967848D089B2A04B22424

## 3. 待审技术建议

| 决策 | 建议 | 理由与限制 | 当前状态 |
|---|---|---|---|
| 引擎/语言 | Godot 4.7.2 stable 标准版 + GDScript | 与 ADR 候选及本机版本相符；官方稳定版归档可读取；仍需工程实测 | proposed |
| 渲染器 | Compatibility（gl_compatibility）用于首个 Windows 原型 | 官方将其列为适合 2D、较广硬件范围的选项；项目暂无已批准的高级渲染需求 | proposed |
| 导出 | Windows Desktop x86_64，Debug 与 Release 均验证 | 与当前 64 位开发机匹配；不自动排除或承诺其他 Windows 架构 | proposed |
| 初期测试方式 | 资源导入/解析、独立构建启动、人工窗口检查；业务逻辑出现后增加无第三方依赖的 SceneTree 测试入口 | 初始化无业务逻辑，不编写凑数测试；若需要测试框架，先单独评估版本与许可 | proposed |
| 第三方插件 | 初始化阶段不引入；MCP 不作为构建必需依赖 | 本地命令行能核验版本；MCP 当前不可用，不能承诺自动视觉验收 | proposed |
| 分辨率与性能 | 初始化窗口临时建议 1280×720、可调整；不冻结目标帧率与最低硬件 | 只是启动验证窗口；正式适配和性能目标在相关任务评审 | proposed |

建议批准后将精确版本与渲染器写入 ADR/环境说明，再执行工程初始化；不自动升级到其他版本。
若实测出现渲染问题，记录日志和现象，提交变更建议；不静默切换渲染器或把自动回退视为原方案验证成功。
Windows 正式支持范围、最低配置、性能基准、商业美术规范和其他未决问题仍保持 pending。

官方依据（访问日期 2026-10-19）：

- [Godot 4.7.2 稳定版归档](https://godotengine.org/download/archive/4.7.2-stable/)：提供 Windows 标准版和导出模板。
- [Godot 4.7 渲染器说明](https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html)：用于支持 Compatibility 建议；该建议是项目判断，不是性能实测结论。
- [Godot 4.7 命令行说明](https://docs.godotengine.org/en/4.7/tutorials/editor/command_line_tutorial.html)：核对 import、脚本检查、Debug/Release 导出入口。

## 4. 下一任务 P1-02：最小工程初始化（仅提案）

目标：建立能在当前 Windows 机器启动、关闭、重新导入并独立导出的空白工程基线。

准入条件：

1. 用户确认本次状态同步与方案；P1-00 人工验收记录缺口得到明确处理。
2. 用户明确选择引擎版本、渲染器和本节范围，并另行授权实施 P1-02。
3. 执行前重新读取远端 main 与 AGENTS；使用真实 Git 工作副本和独立分支，保留 D:\farm 原始 TXT。
4. 核验编辑器及匹配导出模板的来源/版本。若模板仍缺失，在获授权的工程任务范围内下载匹配模板；本次不安装。
5. 确认临时窗口、验证环境、构建输出路径；正式硬件范围和业务参数不因初始化被默认冻结。

允许内容（仅在上述准入满足后）：

- 仓库根目录 project.godot。
- scenes/bootstrap/main.tscn：单一启动场景，显示开发代号与“工程启动验证”文字；使用原生节点。
- export_presets.cfg：Windows Desktop x86_64 预设，检查不含凭证。
- 按需更新 .gitignore，排除本机缓存、构建产物与本地敏感配置。
- docs/development/ENVIRONMENT.md 与该任务的真实验证记录。
- 若启动场景无需脚本，不增加 .gd；不预建农业/NPC/存档框架或空模块目录。

建议目录（尚未创建）：

~~~text
repository/
  project.godot
  export_presets.cfg
  scenes/bootstrap/main.tscn
  docs/development/ENVIRONMENT.md
  docs/verification/P1-02_ENGINEERING_CHECKS.md
~~~

构建产物放在仓库外的独立版本目录，Debug/Release 分开；不提交 exe/pck、编辑器或导出模板。
后续实现角色、农田、背包时再分别确定具体目录、字段与节点，不提前实现 WorldState 或存档。

明确排除：角色移动、碰撞玩法、选格、工具、农业、背包、日期经济系统、作物生长、存档、NPC、战斗、正式美术音频、Steam、移动平台、CI、分支保护、LFS。
原型与商业版方向继续依据 GDD/P0，本任务没有删减正式玩法。

## 5. 未来验证方法（全部尚未执行）

以下为待实施任务的命令示例。路径、预设名须在实际工作副本中核对；不能将这些示例当作运行证据。
命令行参数已对照官方 4.7 文档；实际执行时记录每条命令、退出码、stdout/stderr 与环境。

~~~powershell
$FarmGodotExe = 'D:\godot\Godot_v4.7.2-stable_win64_console.exe'
$FarmRepoPath = '<实际 Git 工作副本绝对路径>'
$FarmBuildRoot = '<仓库外本次版本的构建目录>'
& $FarmGodotExe --version
& $FarmGodotExe --headless --path $FarmRepoPath --import
& $FarmGodotExe --headless --path $FarmRepoPath --quit-after 120
& $FarmGodotExe --headless --path $FarmRepoPath --export-debug 'Windows Desktop' "$FarmBuildRoot/debug/FarmStory.exe"
& $FarmGodotExe --headless --path $FarmRepoPath --export-release 'Windows Desktop' "$FarmBuildRoot/release/FarmStory.exe"
~~~

执行导出前须已存在输出子目录和匹配的导出模板。每条命令失败即检查原因，不能继续把后续结果记为 PASS。
headless 导入/启动只能验证相应资源和运行入口，不能验证 Compatibility 实际绘制效果。

| 门禁 | 下一任务预期检查 | 通过条件 |
|---|---|---|
| 静态/资源 | 文本差异、缓存/凭证排除、headless import | 退出码符合预期，无未处理解析/资源错误 |
| 自动化业务逻辑 | 初始化无业务逻辑时记录 NOT_RUN（不适用） | 不用引擎源码的 --test 代替游戏业务测试；业务任务另建相应测试 |
| Windows 构建与启动 | Debug、Release 导出后分别直接运行产物 | 保存日志、版本/环境、产物哈希；两种产物均可启动和正常关闭 |
| 图形与人工体验 | 实际图形窗口、文字显示、缩放/关闭，再次启动 | 记录实际渲染器和驱动；用户确认；构建成功不替代人工验收 |

无论自动化结果如何，人工验收保持 pending，直到用户明确确认。

## 6. 首个操作原型后续拆分（路线建议，未授权）

| 顺序 | 独立任务范围 | 对应原型验收与先决参数 |
|---|---|---|
| 1 | 连续移动、Shift 奔跑、障碍碰撞、对角速度处理 | AT-01；先评审 Q-04 速度与碰撞相关参数 |
| 2 | 正交网格、近距鼠标选格、高亮、超距拦截 | AT-02；先评审 Q-04/Q-05 网格与交互距离 |
| 3 | 最小物品/背包模型与手动工具选择，再接开垦/播种/浇水 | AT-03/04；先评审 Q-05/06/07，播种与库存整体提交 |
| 4 | 地面拾取、堆叠、背包满与快捷栏同步 | AT-05；复用同一物品和库存模型，防重复拾取 |
| 5 | UI 输入隔离、重复操作边界、Windows 集成验收 | AT-06/07；逐项保留真实验证与人工手感反馈 |

这些任务沿用 [P0 V1.0](../prototype/P0_V1.0.md)，不含生长、收获、存档和 Steam。
只有操作原型验收后，才评审核心经营循环等后续范围；不在本次承诺开发周期或商业内容数量。

## 7. 评审项与停止点

- [ ] 确认 PR #1 的人工验收结论及记录依据；当前 reviewer/reviewed_at/approval_evidence 均为空。
- [ ] 决定是否采用 Godot 4.7.2 标准版 + GDScript。
- [ ] 决定是否采用 Compatibility，以及初始化窗口/测试/导出建议。
- [ ] 确认 P1-02 仅工程启动与导出验证的范围。
- [ ] 本次文档 PR 的独立人工逐项验收（不由助手代签）。
- [x] 用户单独授权：技术评审通过后合并 PR #2；不延伸至其他 PR 或工程实施。
- [ ] 另行明确授权实施 P1-02；批准方案或合并文档本身均不自动授权创建工程。

本轮技术复核结论：文档范围、GDD/P0 一致性、候选建议与验证方法可接受；授权措辞及助手复核措辞已修正。模板缺失、GPU/驱动与 MCP 未验证、历史验收记录缺口继续显式保留，均不阻塞本次纯文档合并，但须在对应实施门禁处理。
本次停止在：完成文档技术复核、最终 HEAD 检查，并按用户条件授权合并 PR #2 后停止。不创建工程，不执行未来验证命令，不代签人工验收，不启动 P1-02。

## P1-02 原始实施授权补记（2026-10-19）
PR #2 已合并；用户现已确认文档基线并明确批准 Godot 4.7.2 标准版＋GDScript＋Compatibility，授权按第 4 节实施及准备匹配导出模板。上述 P1-01 准备阶段的 proposed/未授权文字作为历史保留，不再代表当前授权状态；当前状态见[开发环境](../development/ENVIRONMENT.md)和[工程验证](../verification/P1-02_ENGINEERING_CHECKS.md)。用户要求完成验证并提交 PR 后停止，暂不合并；不授权后续玩法，不倒填历史验收。

PR #3 技术评审及条件合并的最新授权已在当前环境说明和项目进度中另记；本文件保留此前准备与初始实施阶段的历史快照，不授权合并后的后续开发。
