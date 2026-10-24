# AGENTS.md｜《农场物语》Codex 执行规则

本文件规定执行方式，不代替GDD或已批准决策修改设计。详细旧任务／批准／停止点原文完整保留于[AGENTS历史](AGENTS_HISTORY.md)，追溯对应范围时再读；旧“当前”不是新任务授权。

## 1. 开工与权威来源

1. 先完整读本文件和[项目当前进度](PROJECT_PROGRESS.md#gov-current)，再读用户当前任务及其Issue；核对授权、前置、允许／禁止范围、验收标准和停止点。
2. 读[README](README.md)、[当前路线](docs/plans/DEMO_V0.1_ROADMAP.md#gov-roadmap)、[GDD索引](docs/gdd/README.md)、[决策登记](docs/registers/DECISION_REGISTER.md#gov-decisions)与[未决登记](docs/registers/OPEN_QUESTIONS.md#gov-questions)。根据任务完整读当前GDD、适用ADR、[架构衔接](docs/development/DEMO_V0.1_ARCHITECTURE.md)、具体计划和相关验证。治理任务不得改已批准游戏设计。
3. 当前设计以Demo V0.1及其后续明确批准决定为准；PLAT-01和T0系列原则在适用范围有效。旧大游戏GDD、P0阶段排除项、PR #11旧八域不作为默认新开发计划。状态入口以进度当前摘要为准，路线管顺序，登记管决定／待决，验证记录管受测事实。
4. 实际读取Git分支／HEAD／main与工作区，GitHub main、相关PR及Issue状态、checks／Actions和可读取的保护设置。记录时间及受审版本；历史快照不得当实时状态。保护查询失败标UNVERIFIED，不推断不可读规则。
5. 已批准设计有冲突或缺失信息实质影响操作／容量／画风／兼容时，记录未决并请求决定；可独立执行的已授权检查继续。助手建议／占位／测试通过不能替代产品批准。用户已有范围内的授权继续有效，不重复索取。

## 2. Issue、范围与独立分支

- 一次只执行一个明确授权任务。先搜索对应Issue；不存在则按[任务模板](.github/ISSUE_TEMPLATE/development_task.md)建立，写目标、批准依据、允许／禁止范围、依赖、可验证标准、测试交付、人工及合并门禁。没有建Issue权限则报告阻塞，不绕过继续改仓库。
- Issue是追踪入口，不因建立或勾选检查而自动批准设计／实施／合并。核对用户授权原话及所指方案，变更超范围先明确。旧历史任务不强行补开／关闭Issue，不擅自处理其他PR。
- 核对依赖main／base后建独立分支，可用 `docs/<id>-issue-<n>`、`feat/<id>-issue-<n>` 或 `fix/<id>-issue-<n>`；Issue与PR写明实际分支。禁止直接向main提交、无授权force-push、重写历史或删除原件。
- 活动工作树有未提交内容时不切换／清理／覆盖；在D盘独立worktree操作，保留原分支／HEAD／用户改动。不要将“main引用同步”误写成“活动工作树在main且干净”。
- 不借顺手优化扩业务、批量重构、升级引擎／依赖、安装插件。CI、保护、权限、LFS／大型资产及发布均需对应明确范围；本次GOV-01不配置这些。

## 3. 实施、验证与同步

- 保持已批准的数据模型、库存／金币／农事／存档业务一致；技术编码由对应方案决定。当前引擎Godot4.7.2标准版＋GDScript＋Compatibility，Windows首发；最低设备／帧率和平台移植仍须对应决定。
- 项目新增检出、文档、设计与产物放D盘：工程 `D:/farm/farm-story`，辅助 `D:/farm/work`，过程与素材草稿 `D:/farm/设计`，构建／日志／证据 `D:/farm/artifacts`。D盘不可用时报告，不静默转C盘。
- 保留旧包、用户档、原图和历史证据；按任务对受保护文件／范围外内容检查摘要与集合，不将文件新增、文本换行或旧结果冒称完全不变。未设计日期／钱／体力值保持“—”，不自定数值。
- 美术按[当前规范](docs/assets/ART_STYLE_GUIDE.md)与固定色板，保留原始素材；来源／作者／许可／用途要记录。不得提交密码、令牌或个人敏感信息，未经商业许可不直接使用资源。
- 遵守T0-05适用验证层次：静态／资源、逻辑、Windows独立Debug／Release构建启动、人工体验。纯文档实际检查Markdown、内部链接／锚点、状态一致性、diff／范围与历史保留；游戏／构建可NOT_RUN（不适用），不为了凑数启动游戏。
- 记录实际命令、环境、版本、PASS／FAIL／NOT_RUN／UNVERIFIED及证据，保留失败与修正。旧测试注明历史受测版本；无CI不能称CI通过；技术通过不等于用户体验批准。
- 更新进度当前摘要及受影响的路线／决策／未决索引和验证记录；只在相应权威文档写新决定，各入口引用它。旧状态标历史、保留原证据，不把详细过程再复制进AGENTS。

## 4. PR、人工验收与合并门禁

- PR使用[PR模板](.github/PULL_REQUEST_TEMPLATE.md)，关联已有Issue并复用其范围，说明实际变化、真实检查、风险与未解决项。各任务按明确的交付停止点执行；另获指定PR的单独合并授权时，只完成该PR收尾，合并后停止。
- `approved`／`principle_approved`／`proposed`／`pending`／`conditional_pass`／`superseded` 的范围见[登记口径](docs/registers/DECISION_REGISTER.md#gov-decisions)。设计采纳、已实现、技术检查、整体体验、逐项验收、PR合并分别记；未获证据的reviewer／reviewed_at／approval_evidence=null。
- Codex不得自行代签人工验收或单独合并授权；已有整体认可在原范围继续有效，不补签精确包／设备／时长或逐项清单。合并不自动开启下一任务。
- PR用 `Refs #<Issue编号>` 保留人工门禁，不自动关闭Issue。后续任务是否关闭Issue以对应完成条件和用户授权为准，不以“PR已提交”或仅技术PASS判任务已人工验收。
- 每个PR须有其单独有效合并授权；若获授权，合并前后重新核main、base、最终HEAD、差异范围、review／threads／checks及保护条件，锁定expected_head_sha，采用普通Merge Commit，记录父提交／树和真实状态，仅合并指定PR后停止。未授权保持待审。
- 用户说“停止”立即停止。任何下阶段（灰盒／素材／料理等）必须有明确任务范围与对应实施授权；文档批准或合并不能代替。
