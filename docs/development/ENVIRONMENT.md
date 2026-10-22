# P1-02｜最小工程环境与执行范围

2026-10-22当前任务：PR #16完整范围收尾，仅审核、受测源码/交付/原图与保护摘要核对、文档及PR标题/说明更新并整理正式待审。PR #19已合到docs/demo-color-01-plan（4098d34），main仍3e8636a；见[收尾评审](../verification/PR16_CLOSEOUT_REVIEW.md)。当前工程入口color_courtyard.tscn、schema 3/demo_farm_feedback_01、D:/farm/userdata/demo-farm-feedback-01、Day 3回看终点。既有Godot 4.7.2/GDScript/Compatibility不变；本轮无安装、游戏/构建重跑、合并或后续开发。下方原schema/入口/pending为各阶段快照。

2026-10-22添色实施收尾：用户“可以，你审阅好就可以开始了”授权受委托技术审阅后开发/验证/Windows试玩包/待审实现PR，见[审阅与范围](../verification/DEMO-COLOR-01_TECHNICAL_REVIEW.md)。本切片已实现分层田格、真实成功收获后3秒墨洇、独立连续动画、schema 2/独立D盘档、Day 2睡觉保存到Day 3早晨终点并读档保色；真实执行与失败轮次见[实现核验](../verification/DEMO-COLOR-01_IMPLEMENTATION_CHECKS.md)。新模型88项、场景21项、旧14组682项、进程边界4项、双包资源各14项、原生EXE四次32项及GPU观察器5项通过；用户试玩pending/null，实现PR不合并。新包D:/farm/artifacts/DEMO-COLOR-01-IMPL-20261022-01/delivery，旧包/旧档/旧认可保留。分支feat/demo-color-01基于未合并文档PR #16头4d32008，暂以该文档分支为实现PR base；main3e8636a、PR #16/#11不合并。不做夏季经营或其他系统。下方旧未授权编码/待审/未实现/仅隔离含色保存是准备阶段快照，按对应范围历史理解；未覆盖的全院/料理/终局方案仍待实施。

2026-10-22最新边界采纳：Day 3早晨作为新添色切片终点，见[DEMO-COLOR-05](../decisions/DEMO-COLOR-05_DAY3_SAVE_BOUNDARY.md)。用户选中“Day 2收获上色→晚上睡觉保存→Day 3醒来→退出重进颜色仍在；夏季经营后续接，旧两日版本保留”的建议，回复“可以，按照你这个来”。据此同步方案与原Draft PR #16；仅睡觉保存/3秒/成功收获触发保持，不开放Day 4或夏季经营。旧“新切片停Day 2/含色仅隔离验证/不加Day 3”被覆盖；实际游戏仍delivery-v4/两日六槽，本轮未编码/运行/构建/合并，technical_review=pending，技术人工字段null。

2026-10-22最新：分层素材与统一3秒已获用户确认，见[DEMO-COLOR-04](../decisions/DEMO-COLOR-04_LAYERED_INK.md)。同画布透明线稿常显、下方无描边色块受遮罩显露；田格/设施/整院均以3秒为可调起点，覆盖旧两整张图和分级时长建议。用户“好，下一步吧”仅授权[Godot接入准备](../plans/DEMO-COLOR-01_GODOT_INTEGRATION.md)、文档核验与原Draft PR #16更新。实际游戏仍delivery-v4/两日六槽，Day 2无下一次睡觉；technical_review=pending，未授权编码/引擎运行/构建/新游戏试玩/合并。原图、小样01/02、旧档及历史证据保持，旧日期冲突快照由本条覆盖。

## 最新：DEMO-LOOP-01两日切片（2026-10-20～21）

用户已审阅方案并明确授权开发；PR #13/#14已单独授权合并，当前main=e786a49，实施分支 `feat/demo-loop-01`。沿用便携Godot 4.7.2.stable.official.ed1daf0bf标准版、GDScript、Compatibility与既有Windows x86_64模板，没有新插件/安装依赖。当前主入口为 `scenes/demo/daily_loop.tscn`，版本 `0.1.0-loop-01`；旧P0场景可复现，正式四日Demo尚未实现。

本轮Windows环境读取为Microsoft Windows NT 10.0.26200.0 / AMD64，独立图形包日志为AMD Radeon 780M / OpenGL 3.3 Compatibility。本机结果不代表最低硬件、其他Windows版本或性能目标。全部本轮存档、输出、脚本、日志、截图和构建在D盘；辅助启动器只为子进程设置APPDATA/LOCALAPPDATA/TEMP/TMP到D盘，不改系统环境。首次沙箱导入访问默认user目录报错的记录保留，后续导入/测试使用D盘过程目录通过；不能由“项目在D盘”推断其他共享工具在C盘完全不占空间。

构建/测试复现与明确边界见 [实现核验](../verification/DEMO-LOOP-01_IMPLEMENTATION_CHECKS.md)，实际快照/本机路径见 [状态与存档](DEMO-LOOP-01_STATE_AND_SAVE.md)。以下旧“当前分支/入口/未授权”均为对应历史任务快照，以本节及项目进度为准。

## 当前本机存储约定与迁移（2026-10-20）

用户明确“以后文档啥的都放在d盘啊，我c盘空间小”。当前活动工程/项目文档统一为 `D:/farm/farm-story`，分支 `docs/demo-v0-1-baseline`；核验辅助 `D:/farm/work`，构建/日志/证据 `D:/farm/artifacts`，过程文档/素材草稿 `D:/farm/设计`。以后按这些位置工作。

迁移前D盘原仓库干净，旧分支 `docs/gdd-color-01-v0-8` 的 `35b430da628eae953685702457b8a0de7efb1f8b` 保留；已切到与C盘最新副本相同的 `e78ad06bb57351f5eef25f04307b52bee6382b80`。99项受版本管理文件在相同提交与Git文本规范化后内容一致；既有D盘文件的换行差异保留，不为迁移重写工程输入。

C盘本轮检出的233个文件（含Git元数据）完整备份到 `D:/farm/review/c-drive-demo-migration-20261020/farm-story-from-c`，逐文件SHA-256/长度匹配后移除原副本；四项本轮核验脚本/收据经哈希核对迁至 `D:/farm/work`。迁移明细 `D:/farm/work/demo-storage-migration-20261020.json`。C盘原有食谱DOCX、spring_recipes等其他任务文件不在本次范围内，保留未动。

首次本地Git传输被沙箱拦截，在获准的外部执行中完成；初次工作区字节比较发现旧D检出的换行差异，随后通过相同提交与干净Git工作区验证语义内容，并另外保留原C副本的完整字节备份。没有游戏导入/构建/运行，不改main或合并PR；本次后续仅同步本机存储文档。

## Demo文档任务初始检出（迁移前快照，2026-10-20）

本次 DEMO-BASELINE-01 在 `C:/Users/19857/Documents/ChatGPT/农场物语/farm-story` 新克隆，基于 main `4678a28d22d22c6517f8bbbced4f46c892203f93` 创建 `docs/demo-v0-1-baseline`。没有改动另一处旧检出，没有安装工具、导入工程、构建或运行游戏。

产品基线只以 [Demo V0.1](../gdd/DEMO_V0.1.md) 为准；现有选型仍为 Godot 4.7.2 标准版/GDScript/Compatibility，未重新核验本机引擎或硬件。当前架构输入与未决项见 [Demo 架构衔接](DEMO_V0.1_ARCHITECTURE.md)，本轮授权见 [文档任务](../plans/DEMO-BASELINE-01_DOCUMENT_UPDATE.md)。

下文路径、分支、原型范围与“当前/本轮”均是历史环境/复现快照，不是本轮实测；旧玩法及路线已被取代，不把旧 PASS 转记为 Demo 测试通过。P1-09/P0 人工验收保持 pending。

## 历史环境、授权与复现快照

- 日期：2026-10-19（Asia/Shanghai）。
- 原始初始化授权原文：“确认现有文档基线作为后续开发依据，批准 Godot 4.7.2 标准版＋GDScript＋Compatibility，授权按 P1-02 范围实施，包含准备匹配的导出模板。完成验证并提交 PR 后停止，暂不合并。”
- 本次基线：main `399263229159c2bb8001bd9640856aa760bf6dc5`，PR #2 已合并。
- 本地真实 Git 工作副本：`D:/farm/farm-story`；分支：`feat/p1-02-bootstrap`。
- 用户对当前文档基线的确认从本次生效；不倒填 PR #1 的历史独立人工验收或合并前授权记录。

## 已批准的技术选型

| 项目 | 本任务选型 | 范围 |
|---|---|---|
| 编辑器 | Godot 4.7.2 stable 标准版（非 .NET） | 完整版本输出须为 4.7.2.stable.official.ed1daf0bf |
| 语言 | GDScript | 本次原生场景无需脚本，因此没有 .gd 文件 |
| 渲染器 | Compatibility / gl_compatibility | 不静默改用其他渲染器；当前机器的运行证据不代表最低硬件验证 |
| 导出 | Windows Desktop / x86_64 | Debug、Release 独立导出；不承诺全部 Windows 版本或其他架构 |
| 窗口 | 初始 1280×720，可调整，canvas_items 缩放 | 初始化临时设置，不冻结商业分辨率/性能指标 |
| 测试方法 | 资源导入、启动入口、独立产物窗口与正常关闭、图像复核 | 无业务逻辑时不凑数编写业务测试；人工最终验收仍由用户完成 |

本次明确批准的版本、语言和渲染器由 ADR-T0-01 记录，覆盖 GDD/T0/P1-01 旧快照中的“候选未冻结”表述；GDD/P0 产品范围及其原文件保持不变。
第三方测试框架、CI、最低硬件、帧率、玩法数值及正式素材仍未冻结。

## 本机工具与模板

为将编辑器配置/缓存与现有安装分开，本任务使用官方标准版的便携副本：

- 编辑器：`D:/farm/.tools/godot-4.7.2/editor/Godot_v4.7.2-stable_win64.exe`
- 命令行入口：同目录 `Godot_v4.7.2-stable_win64_console.exe`
- 同目录空文件 `_sc_` 启用官方 self-contained 模式，编辑器配置与模板位于 `editor_data/`。
- 对应模板安装位置：`editor_data/export_templates/4.7.2.stable/`。本任务只准备 Windows x86_64 必需模板及匹配文件；不启用其他平台。
- 官方包与校验文件放在 `D:/farm/.tools/godot-4.7.2/`，不提交 Git。
- 游戏/编辑器可能访问正常的用户数据目录；本任务不实现游戏存档。便携编辑器模式不保证导出程序使用便携用户数据路径。

来源与校验结果见[验证记录](../verification/P1-02_ENGINEERING_CHECKS.md)。不修改 `D:/godot` 原始可执行文件。
初次沙箱内导入因用户目录权限报错；正常目录权限下重跑通过。不得仅依据退出码 0 将包含 ERROR 的日志判为 PASS。

## 工程内容

- `project.godot`：主场景、窗口与渲染设置。
- `scenes/bootstrap/main.tscn`：Control、VBoxContainer 与三个原生 Label；显示开发代号、“工程启动验证”和当前初始化环境。
- `export_presets.cfg`：Windows Desktop 预设，只导出选中的启动资源；不含本机模板绝对路径或凭据。
- 无角色、移动、网格、工具、农田、背包、时间经济、存档、NPC、战斗或其他业务系统；无正式美术/音频、插件、Steam 或移动端构建。
- 构建结果与证据保存在仓库外 `D:/farm/artifacts/P1-02-20261019-01/`，Debug/Release 分开。

## 复现方法

先使用标准版 4.7.2 编辑器，并安装同版本 Windows x86_64 导出模板；可使用 Godot 默认模板目录或上述便携目录。
以下路径仅为本机实例，可调整到实际克隆位置；保留相同版本、预设名和输出目录结构。

~~~powershell
$FarmGodotExe = 'D:/farm/.tools/godot-4.7.2/editor/Godot_v4.7.2-stable_win64_console.exe'
$FarmRepoPath = 'D:/farm/farm-story'
$FarmOutput = 'D:/farm/artifacts/P1-02-20261019-01'
& $FarmGodotExe --version
& $FarmGodotExe --headless --path $FarmRepoPath --import
& $FarmGodotExe --headless --path $FarmRepoPath --quit-after 120
& $FarmGodotExe --headless --path $FarmRepoPath --export-debug 'Windows Desktop' "$FarmOutput/debug/FarmStory.exe"
& $FarmGodotExe --headless --path $FarmRepoPath --export-release 'Windows Desktop' "$FarmOutput/release/FarmStory.exe"
~~~

输出目录必须预先创建。逐条检查退出码及日志；导出后分别直接运行 Debug/Release 的 exe，检查文字、调整窗口大小、正常关闭并再次启动。
不得将 headless 结果代替实际图形验证；助手图像复核也不代替用户人工验收。

## 本轮技术评审与停止点

2026-10-19 用户另行明确授权：“帮我评审 PR #3，没有阻塞问题就合并，合并后停止，不开始后续开发。”
本轮技术评审 PASS：工程/导出配置符合限定范围，已核对原始运行证据、交付物和受测源文件哈希。当前授权只允许在无阻塞问题时合并 PR #3；合并后停止，不开始移动或其他后续原型任务，不合并其他 PR。
原始“暂不合并”条款保留为历史授权；独立人工体验验收仍未由助手代签。

## P1-03 当前工程与复现（2026-10-19）

本文件前述内容为 P1-02 历史。PR #3 已合并；用户新授权 [P1-03](../plans/P1-03_MOVEMENT_PROTOTYPE.md)，沿用同一已核实编辑器和模板，不新增插件/框架。当前入口 scenes/prototype/movement.tscn，角色和房间脚本位于 scripts/prototype；原 bootstrap 场景保持原样。分支 feat/p1-03-movement，任务基线为 PR #3 合并提交。

用户明确确认本次行走 180、奔跑 300 像素/秒及脚底圆形碰撞半径 10 像素，仅可调试玩值。适用验证命令如下，实际状态/限制见 [P1-03 验证](../verification/P1-03_MOVEMENT_CHECKS.md)。输出使用仓库外新的 P1-03 版本目录，不覆盖 P1-02。

~~~powershell
$FarmGodotExe = 'D:/farm/.tools/godot-4.7.2/editor/Godot_v4.7.2-stable_win64_console.exe'
$FarmRepoPath = 'D:/farm/farm-story'
$FarmOutput = 'D:/farm/artifacts/P1-03-20261019-01'
& $FarmGodotExe --headless --path $FarmRepoPath --import
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/movement_test.gd -- --tick-rate=60
& $FarmGodotExe --headless --path $FarmRepoPath --export-debug 'Windows Desktop' "$FarmOutput/debug/FarmStory.exe"
& $FarmGodotExe --headless --path $FarmRepoPath --export-release 'Windows Desktop' "$FarmOutput/release/FarmStory.exe"
~~~

测试同时将 fixed-fps 与 tick-rate 改为 30、120 可复现另外两组；每次使用独立 log-file，检查日志没有 ERROR/SCRIPT ERROR 且结果标记 PASS，不能只看退出码。正式导出只包含生产场景及递归依赖；测试脚本不随包交付。Windows 运行验证使用独立 exe/pck，而非编辑器运行结果。

本次完成实现、验证与待审 PR 后停止，独立人工体验验收 pending，不合并或开始其他玩法。

## PR #4 本轮试玩确认与条件合并（2026-10-19）

用户在本聊天表示“可以，我试玩过了，下一步是什么”，随后在助手已明确本轮下一步为“记录本次试玩验收，评审 PR #4，无阻塞则合并，合并后停止”后，回复“我试玩后觉得可以，下一步吧”。本轮据此记录 P1-03 的总体试玩认可，并执行 PR #4 技术评审及条件合并；不把用户回复改写为逐项按键验收清单或 P1-04 授权。

上文 P1-03 原始停止点、人工验收 pending 及未获新 PR 合并授权的描述保留为提交阶段快照；当前状态以本节和项目进度/验证记录为准。受测工程输入保持不变，本轮不重跑构建或窗口操作，技术结论依据源码哈希与既有真实验证记录。合并后停止，不启动选格或其他玩法。

## P1-04 当前环境与复现（2026-10-19）

PR #4 已合并；本次沿用同一 Godot 4.7.2 标准版/GDScript/Compatibility 及 Windows x86_64 模板，无新增依赖/插件。分支 feat/p1-04-grid-selection，基线为 PR #4 合并提交。主入口 scenes/prototype/grid_selection.tscn 继承原 movement.tscn；原角色/移动场景/测试保持原样。

~~~powershell
$FarmGodotExe = 'D:/farm/.tools/godot-4.7.2/editor/Godot_v4.7.2-stable_win64_console.exe'
$FarmRepoPath = 'D:/farm/farm-story'
$FarmOutput = 'D:/farm/artifacts/P1-04-20261019-01'
& $FarmGodotExe --headless --path $FarmRepoPath --import
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/grid_selection_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/movement_test.gd -- --tick-rate=60
& $FarmGodotExe --headless --path $FarmRepoPath --export-debug 'Windows Desktop' "$FarmOutput/debug/FarmStory.exe"
& $FarmGodotExe --headless --path $FarmRepoPath --export-release 'Windows Desktop' "$FarmOutput/release/FarmStory.exe"
~~~

逐项使用独立 log-file 并核对结果标记与 ERROR，不能仅看退出码。真实输入通过本地辅助脚本只操作本次 PID 对应窗口；正常焦点权限下执行，按键前核对前台，异常释放模拟输入。窗口截图仅最终成功轮次用于图像复核。输出/日志/截图使用仓库外新 P1-04 版本目录，不覆盖 P1-03 或更早产物。详情见 [验证](../verification/P1-04_GRID_CHECKS.md)。完成待审 PR 后停止，不合并。

## PR #5 本轮试玩认可与收尾授权（2026-10-19）

用户在本聊天表示“可以，我试玩后感觉还行，进行下一步吧”。助手随后明确本轮按上一阶段收尾顺序，仅记录 P1-04 总体试玩认可、评审 PR #5，无阻塞则合并并停止；用户随后回复“继续”。本轮据此仅收尾 PR #5，不扩展为 P1-05、工具/农业/背包或其他 PR 授权；不把总体反馈改写为逐项操作验收。

本轮技术评审 PASS，无未解决的合并阻塞问题。重新运行原有 Debug/Release（没有重建）：各 20 项原生输入/缩放检查通过，共 40 项；各两次启动与正常关闭，4 次退出均 0，日志无 ERROR/SCRIPT ERROR。历史首次窗口断言未在本轮复现，原失败记录及未确证根因仍保留；不把本轮通过当作根因已经定位。资源导入、38/35 项逻辑测试与构建没有在本轮重跑，依据受测源码/产物哈希关联既有证据。

上方 P1-04 的 pending/不合并描述是原始提交阶段快照；最新总体试玩认可和仅本 PR 的收尾确认以本节为准。合并后停止，未启动后续玩法。

## P1-05 当前环境与复现（2026-10-19）

PR #5 已合并；本次 main 基线 c621b541ba532d1522caea0f29f1c0953401d9e4，独立分支 feat/p1-05-item-model。沿用 Godot 4.7.2 标准版/GDScript/Compatibility 和现有 Windows x86_64 模板，无新增框架/插件。主场景仍为 grid_selection.tscn，所有原移动/选格场景脚本和回归测试保持原字节；只更新工程版本与显式导出三份新模型脚本。

~~~powershell
$FarmGodotExe = 'D:/farm/.tools/godot-4.7.2/editor/Godot_v4.7.2-stable_win64_console.exe'
$FarmRepoPath = 'D:/farm/farm-story'
$FarmOutput = 'D:/farm/artifacts/P1-05-20261019-01'
& $FarmGodotExe --headless --path $FarmRepoPath --import
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/item_model_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/grid_selection_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/movement_test.gd -- --tick-rate=60
& $FarmGodotExe --headless --path $FarmRepoPath --export-debug 'Windows Desktop' "$FarmOutput/debug/FarmStory.exe"
& $FarmGodotExe --headless --path $FarmRepoPath --export-release 'Windows Desktop' "$FarmOutput/release/FarmStory.exe"
& $FarmGodotExe --headless --path "$FarmOutput/debug" --main-pack "$FarmOutput/debug/FarmStory.pck" --script "$FarmRepoPath/tests/item_model_test.gd" -- "--fixture=$FarmRepoPath/tests/fixtures/item_definition.tres"
~~~

最后一条用编辑器加载 Debug 包运行包外测试；Release 同理，不称为独立模板模型测试。标准导出模板禁用 --script 覆盖入口；直接向独立 exe 传该参数不能作为通过证据。独立 exe 另行做实际图形窗口输入/缩放与正常关闭检查。

复现须新建输出目录并使用独立 log-file，不覆盖已有证据；首轮导出漏脚本依赖的失败与修复见 [验证](../verification/P1-05_ITEM_MODEL_CHECKS.md)。完成待审 PR 后停止；人工验收和新 PR 合并 pending。

## PR #6 单独合并授权（2026-10-19）

用户在助手明确询问“是否授权合并 PR #6，并在合并后停止”后，本聊天回复“授权合并”。本次仅授权收尾 PR #6；不等同于独立人工体验验收，不扩展为工具界面、农业或其他 PR 授权。

本轮仅收尾合并，受测工程、原有构建/测试/产物和便携工具不变，不重新运行构建或测试。前述待授权描述为历史快照。

## P1-06 当前环境与复现（2026-10-19）

沿用 Godot 4.7.2 标准版/GDScript/Compatibility 与 Windows x86_64 模板，无新增依赖。任务基线 main 050e1479ae97213eeddd87cc8c4fe04337e55c33，分支 feat/p1-06-tool-hotbar；新入口 tool_selection.tscn 继承原选格场景。原移动/选格、数据模型与旧测试保持原字节。

~~~powershell
$FarmGodotExe = 'D:/farm/.tools/godot-4.7.2/editor/Godot_v4.7.2-stable_win64_console.exe'
$FarmRepoPath = 'D:/farm/farm-story'
$FarmOutput = 'D:/farm/artifacts/P1-06-20261019-01'
& $FarmGodotExe --headless --path $FarmRepoPath --import
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/tool_hotbar_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/item_model_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/grid_selection_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/movement_test.gd -- --tick-rate=60
& $FarmGodotExe --headless --path $FarmRepoPath --export-debug 'Windows Desktop' "$FarmOutput/debug/FarmStory.exe"
& $FarmGodotExe --headless --path $FarmRepoPath --export-release 'Windows Desktop' "$FarmOutput/release/FarmStory.exe"
& $FarmGodotExe --headless --path "$FarmOutput/debug" --main-pack "$FarmOutput/debug/FarmStory.pck" --fixed-fps 60 --script "$FarmRepoPath/tests/tool_hotbar_test.gd"
~~~

最后一条为编辑器加载导出包运行外部场景测试，Release 同理；原模型测试的包外 .tres 夹具参数沿用上节。独立 exe 另做真实键鼠和窗口验证，标准模板不使用 --script 覆盖。输出目录须新建、独立 log-file，不覆盖历史证据；真实失败与最终结果见 [P1-06 验证](../verification/P1-06_TOOL_HOTBAR_CHECKS.md)。完成待审 PR 后停止，不合并。

## PR #7 总体试玩认可与条件合并（2026-10-19）

用户在本聊天表示“试玩后感觉还行，下一步吧，审核完就可以合并了”。据此仅记录 P1-06 总体试玩认可，并在技术评审无阻塞时合并 PR #7，合并后停止；不推断逐项按键/缩放操作清单，不追溯补签历史验收，不扩展后续农业或其他 PR。

本轮仅评审并收尾合并，受测工程、原有构建/测试/产物和工具不变；不重新导入、构建或运行测试，按哈希关联既有证据。前述 pending/不合并描述为历史阶段快照。

## P1-07 当前环境与复现（2026-10-19）

基线 main 55c54354c5190ab91498e5d7a868f2dc24f058b2；分支 feat/p1-07-farming。沿用 Godot 4.7.2.stable.official.ed1daf0bf 标准版/GDScript/Compatibility 与 Windows x86_64 模板，无新增依赖。入口 farming.tscn，版本0.0.6-p1-07；原 Inventory 新增通知批处理，hotbar测试允许指定新入口，其余原生产脚本/测试不改。先前范围描述均为各轮历史快照。

~~~powershell
$FarmGodotExe = 'D:/farm/.tools/godot-4.7.2/editor/Godot_v4.7.2-stable_win64_console.exe'
$FarmRepoPath = 'D:/farm/farm-story'
# 以下输出路径为已有证据；复现请改为新目录，并为每次命令另设 --log-file。
$FarmOutput = 'D:/farm/artifacts/P1-07-20261019-01'
& $FarmGodotExe --headless --path $FarmRepoPath --import
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/farm_model_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/farming_scene_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/tool_hotbar_test.gd -- --expected-main=res://scenes/prototype/farming.tscn
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/item_model_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/grid_selection_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/movement_test.gd -- --tick-rate=60
& $FarmGodotExe --headless --path $FarmRepoPath --export-debug 'Windows Desktop' "$FarmOutput/debug/FarmStory.exe"
& $FarmGodotExe --headless --path $FarmRepoPath --export-release 'Windows Desktop' "$FarmOutput/release/FarmStory.exe"
& $FarmGodotExe --headless --path "$FarmOutput/debug" --main-pack "$FarmOutput/debug/FarmStory.pck" --script "$FarmRepoPath/tests/farm_model_test.gd"
& $FarmGodotExe --headless --path "$FarmOutput/debug" --main-pack "$FarmOutput/debug/FarmStory.pck" --script "$FarmRepoPath/tests/farming_scene_test.gd"
~~~

末两条是同版本编辑器加载PCK的包外入口，Release同理；标准独立exe禁用脚本覆盖入口，不把包内契约冒充模板逐项执行。独立构建实际键鼠、缩放与关闭另记，结果及失败见 [P1-07验证](../verification/P1-07_FARMING_CHECKS.md)。保护原证据，完成待审PR后停止，人工验收/新PR合并pending。

## PR #8 总体试玩认可与合并授权（2026-10-19）

用户在本聊天明确表示“试玩后可以，可以合并了”。据此记录 P1-07 总体试玩认可（reviewer=本聊天用户，reviewed_at=2026-10-19，仅日期精度，approval_evidence=该原话），并单独授权合并 PR #8。只记录总体认可，不推断逐项键鼠/缩放验收，不补签历史验收；合并后停止，不开始下一项。

本轮只复核并收尾合并，生产工程/测试/构建/便携工具不改，不重跑引擎导入、构建或运行，按哈希关联已存真实证据。

## P1-08 当前环境与复现（2026-10-19）

基线main 114760758774690c260155f4eeff7eaa05ed931a；分支feat/p1-08-pickup。沿用Godot 4.7.2.stable.official.ed1daf0bf标准版/GDScript/Compatibility与Windows x86_64模板，无新增依赖。新入口pickup.tscn，版本0.0.7-p1-08，导出产品0.0.7.0。旧生产代码不改，旧农业场景测试仅参数化入口期待值。

~~~powershell
$FarmGodotExe = 'D:/farm/.tools/godot-4.7.2/editor/Godot_v4.7.2-stable_win64_console.exe'
$FarmRepoPath = 'D:/farm/farm-story'
# 以下为既有证据位置；复现须换新目录，并为每次命令单独 --log-file。
$FarmOutput = 'D:/farm/artifacts/P1-08-20261019-01/build3'
& $FarmGodotExe --headless --path $FarmRepoPath --import
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/pickup_model_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/pickup_scene_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/farm_model_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/farming_scene_test.gd -- --expected-main=res://scenes/prototype/pickup.tscn
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/tool_hotbar_test.gd -- --expected-main=res://scenes/prototype/pickup.tscn
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/item_model_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/grid_selection_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/movement_test.gd -- --tick-rate=60
& $FarmGodotExe --headless --path $FarmRepoPath --export-debug 'Windows Desktop' "$FarmOutput/debug/FarmStory.exe"
& $FarmGodotExe --headless --path $FarmRepoPath --export-release 'Windows Desktop' "$FarmOutput/release/FarmStory.exe"
& $FarmGodotExe --headless --path "$FarmOutput/debug" --main-pack "$FarmOutput/debug/FarmStory.pck" --script "$FarmRepoPath/tests/pickup_scene_test.gd"
~~~

末条为同版本编辑器加载PCK运行包外测试，Release同理；模型/农业/快捷栏包内测试参数见前节，入口期待改为pickup.tscn。标准独立exe禁用--script覆盖，独立原生输入另外验证。初始debug/release、build2和失败日志保留，最终交付只来自build3；结果见 [P1-08验证](../verification/P1-08_PICKUP_CHECKS.md)。当前只完成待审PR，不自动合并。

## PR #9 总体试玩认可与条件合并（2026-10-19）

用户在本聊天明确表示“试玩后感觉可以，你审核后就合并吧”。据此记录P1-08总体试玩认可（reviewer=本聊天用户，reviewed_at=2026-10-19，仅日期精度，approval_evidence=该原话），并单独授权技术审核无阻塞后合并PR #9。只记录总体认可，不推断逐项键鼠/缩放清单，不追溯补签历史验收；合并后停止，不开始下一项。

本轮只复核并收尾合并，受测生产工程、测试、构建和工具不改，不重新导入、构建或运行；按哈希关联已保存真实证据。

## P1-09 当前环境与复现（2026-10-19）

基线main f7b7867b6cf38b5218da22db918c45fbba06c73d，分支feat/p1-09-hud-integration；沿用Godot 4.7.2.stable.official.ed1daf0bf标准版/GDScript/Compatibility与Windows x86_64模板，无新增依赖。新入口hud.tscn，版本0.0.8-p1-09，导出0.0.8.0。生产脚本全不改，旧pickup_scene_test仅参数化期待入口/实际场景，其余旧测试原字节不改。

~~~powershell
$FarmGodotExe = 'D:/farm/.tools/godot-4.7.2/editor/Godot_v4.7.2-stable_win64_console.exe'
$FarmRepoPath = 'D:/farm/farm-story'
# 以下是已有证据目录；复现请换新目录，为每次命令另设 --log-file。
$FarmOutput = 'D:/farm/artifacts/P1-09-20261019-01'
& $FarmGodotExe --headless --path $FarmRepoPath --import
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/pickup_scene_test.gd -- --expected-main=res://scenes/prototype/hud.tscn --scene=res://scenes/prototype/hud.tscn
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/pickup_scene_test.gd -- --expected-main=res://scenes/prototype/hud.tscn
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/pickup_model_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/farm_model_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/farming_scene_test.gd -- --expected-main=res://scenes/prototype/hud.tscn
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/tool_hotbar_test.gd -- --expected-main=res://scenes/prototype/hud.tscn
& $FarmGodotExe --headless --path $FarmRepoPath --script res://tests/item_model_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/grid_selection_test.gd
& $FarmGodotExe --headless --path $FarmRepoPath --fixed-fps 60 --script res://tests/movement_test.gd -- --tick-rate=60
& $FarmGodotExe --headless --path $FarmRepoPath --export-debug 'Windows Desktop' "$FarmOutput/debug/FarmStory.exe"
& $FarmGodotExe --headless --path $FarmRepoPath --export-release 'Windows Desktop' "$FarmOutput/release/FarmStory.exe"
& $FarmGodotExe --headless --path "$FarmOutput/debug" --main-pack "$FarmOutput/debug/FarmStory.pck" --script "$FarmRepoPath/tests/pickup_scene_test.gd" -- --expected-main=res://scenes/prototype/hud.tscn --scene=res://scenes/prototype/hud.tscn
~~~

末条是同版本编辑器加载PCK运行包外入口，Release同理；标准独立exe不支持--script覆盖，不以该方式虚报通过。独立程序另行验证真实键鼠、缩放与正常关闭。本轮只提交待审PR，人工体验、新PR合并与P0整体人工验收pending；具体状态见 [验证](../verification/P1-09_HUD_INTEGRATION_CHECKS.md)。

## PR #10 技术评审与单独合并授权（2026-10-20）

用户在本聊天明确表示：“好，那你审核完就合并吧”。本轮据此只授权技术审核无阻塞后合并PR #10，合并后停止。该原话没有声明已试玩，不记录P1-09试玩认可，不代签AT-01～AT-07或P0整体验收；相关人工reviewer、reviewed_at、approval_evidence继续为null。

以最终expected_head_sha锁定受审HEAD、普通Merge Commit执行，仅PR #10；合并前后复核main、HEAD/base、文件范围及完整树。不预写合并成功；实际状态见[PR #10](https://github.com/wz901943-cmyk/farm-story/pull/10)，收据位于仓库外D:/farm/artifacts/PR10-review-20261020-01。合并后停止；P0整体人工验收仍pending，不启动乡村添色、生长/收获、WorldState/存档、Steam、CI或其他任务。
