# P1-05｜物品与库存数据模型验证

日期：2026-10-19；基线 main `c621b541ba532d1522caea0f29f1c0953401d9e4`；分支 `feat/p1-05-item-model`。

用户在下一项明确后授权“开始下一步吧”。范围见 [任务](../plans/P1-05_ITEM_MODEL.md)，复现命令见 [环境](../development/ENVIRONMENT.md)。沿用 Godot 4.7.2.stable.official.ed1daf0bf 标准版/GDScript/Compatibility 及现有 Windows x86_64 模板，无新增依赖。证据与交付包存放仓库外新目录 `D:/farm/artifacts/P1-05-20261019-01`，不覆盖历史记录。

| 检查 | 证据与方式 | 实际结果 |
|---|---|---|
| 资源导入/主入口 | logs/import_1.log、main_headless.log；正常权限下 headless --import 和 --quit-after 60 | PASS；无 ERROR/SCRIPT ERROR，退出 0 |
| 模型业务契约 | logs/model_1.log；--script res://tests/item_model_test.gd | PASS：58 项，失败 0；其中 1 项聚合检查含 250 次固定种子操作，不虚增为 250 项测试 |
| 原选格/移动回归 | logs/grid_regression.log、movement_regression.log；原测试未改，60 物理帧测试条件 | PASS：38 项选格、35 项移动，失败 0；不冻结正式帧率 |
| 独立 Windows Debug/Release 导出 | logs/export_debug_2.log、export_release_2.log | PASS；依赖清单修正后的最终导出，均退出 0 |
| 包中模型 | logs/model_pack_debug_2.log、model_pack_release_2.log；同版本编辑器 --main-pack 加载各 PCK，包外测试与夹具 | PASS：每包各 58 项；生产模型来自编译脚本。不是标准独立模板的模型执行证据 |
| PCK 隔离 | logs/pack_debug.log、pack_release.log；pack_contents.json | PASS：各 21 个生产资源，三份模型脚本和 remap 均入包，无 tests/docs/bootstrap |
| 原生输入与缩放 | window_checks_p105.json；Debug/Release 各 20 项真实鼠标/键盘检查 | PASS：共 40 项；缩放后确认预期格子，保留原选格行为 |
| 独立程序启动/关闭 | 每种各两次；logs/*_window_*_p105.log | PASS：4 次正常关闭均退出 0，Compatibility，无 ERROR/SCRIPT ERROR |
| 助手图像复核 | debug_near_p105、release_selected_p105、release_resized_selection_p105 三图 | PASS：近距/确认框、中文状态和缩放可辨；不替代用户验收 |
| 包与受测输入 | artifact_manifest.json；ZIP 内容/哈希核对 | PASS：12 项交付物、24 项受测输入关联；每 ZIP 五个文件，payload 与受测程序一致 |
| 用户独立验收 | 本次无用户反馈，不沿用 P1-04 认可 | pending；reviewer=null，reviewed_at=null，approval_evidence=null |
| CI/其他主机/正式性能 | 未配置/未执行 | NOT_RUN |

本任务是数据层增量，没有新增操作界面或可玩农业。原型容量/堆叠上限均无默认值，测试值不冻结正式参数。库存整笔提交不等于土地与库存跨模块事务已经实现。

58 项契约覆盖 `.tres` 加载、定义字段/稳定 ID/工具动作校验、重复或无效定义整批拒绝且可重试、Resource 与返回视图隔离、初始化门禁、负索引/非法数量/未知 ID、跨槽堆叠和精确容量、空间或数量不足的整笔回滚、完整状态通知、显式选择和耗尽后保持索引、不自动换工具、独立实例/容量、最大有符号整数、连续操作数量守恒/槽位上限/失败不变。

## 实际失败与修复

1. 标准导出 Debug exe 的外部 `--script` 入口未执行测试，60 秒后超时；仅有启动日志，不记 PASS。模板禁用脚本/路径覆盖入口，故改用同版本编辑器加载 PCK；独立 exe 另做窗口回归。Release 未尝试该无效入口。原脚本和 model_debug.log 保留。
2. 首次 PCK 模型检查明确报缺 item_definition.gd / item_catalog.gd。导出清单当时仅列 inventory.gd，不能依赖它自动收集 preload 脚本。改为显式列入三份脚本，再次导出和双包检查通过。初次两份 exe/pck 保存在 attempts/export_1/debug、release，旧导出日志、model_pack_debug.log 和记录原包哈希的 initial_failures.json 保留。模型源代码没有为此修改。

既有 P1-04 首次原生断言根因仍未确证，本轮没有再现，旧失败/成功记录保留，不宣称根因已解决。

## 范围与保护

基线快照包含 43 个原文件、228 份旧证据/产物及 7 份原始 TXT。审计 PASS：32 个不在允许修改清单的基线文件、全部 228 份旧证据/产物及 7 份 TXT 保持原字节；原移动/选格场景脚本与旧测试不变。24 项受测输入、12 项新产物和两 ZIP 的内容/哈希一致，22 项变更均在范围内、101 个文档相对链接有效。结果另存 evidence_audit_*.json，最终 HEAD/远端树在提交后再核对；检查计划不作通过证据。

## 停止点

适用技术验证完成，[PR #6](https://github.com/wz901943-cmyk/farm-story/pull/6) 已提交待审、未合并，本轮在此停止；人工验收 pending，不自动合并，不开始工具界面、农业或拾取。数据模型完成不等同于可玩的背包或工具系统完成。

## PR #6 技术评审（2026-10-19）

用户在待审 PR 提交后回复“下一步吧”。本轮完成代码/测试/导出配置及决策一致性审查，技术结论 PASS，未发现本任务范围内的合并阻塞问题。人工验收和 PR #6 单独合并授权仍 pending，不把技术结论或该条消息写成人工批准。

- 稳定 ID 与显示名分离；配置先整体验证再发布；定义与返回槽位采用独立纯值快照，防止外部修改影响运行规则。
- 增减在校验通过后一次提交；不足时不改变已有数量、不发变更通知；工具按显式选中槽位实时读取。空槽保留索引是当前已文档化的槽位语义，不代表未来快捷栏绑定规则已冻结。
- 三份模型脚本已显式入包；主场景未调用新模型，容量与堆叠上限没有生产默认值。没有越过 UI、农业、跨模块土地/库存事务或存档边界。
- 重新核对完整远端/本地 54 文件树、22 项变更、24 项受测输入、12 项产物、两份 ZIP、228 份旧证据/产物、7 份 TXT 和 101 个相对链接，均通过；32 个范围外基线文件不变。
- 原始 58 项模型、每 PCK 58 项、38/35 项回归、40 项原生输入和 4 次关闭证据与当前受测源码/包哈希匹配。本轮没有重新导入、运行这些测试或构建；原失败日志与旧包保留。

限制继续保留：PCK 模型检查由同版本编辑器执行，独立模板中的模型执行尚未验证；待后续真正接入玩家/UI 后，应在独立程序验证模型驱动的实际操作。当前数据层任务可评审，不将保留的选格窗口回归当作新模型的实际玩法验收。CI 未配置，不记作 CI PASS。

独立评审快照和审计另存仓库外 PR6-review-20261019 目录，原实施证据不覆盖。当前 PR #6 保持 open / unmerged，未启动下一项玩法。

## PR #6 单独合并授权（2026-10-19）

用户在助手明确询问“是否授权合并 PR #6，并在合并后停止”后，本聊天回复“授权合并”。本次仅授权收尾 PR #6；不等同于独立人工体验验收，不扩展为工具界面、农业或其他 PR 授权。

技术结论仍为 PASS；本轮仅更新授权文档，受测源码、测试、构建及产物不变。按哈希关联既有 58 项模型、各 PCK 58 项、38/35 项回归、40 项原生输入及 4 次窗口关闭证据；本轮不重跑运行测试或构建。PCK 模型由编辑器验证、独立模板模型执行尚未验证的限制及原失败记录继续保留。

旧的合并 pending / open-unmerged 描述是前轮快照；本次以 expected_head_sha 锁定提交，用普通 Merge Commit，仅合并 PR #6。合并前后核对远端 main、HEAD/base、文件范围和完整树，实际状态见 PR 页面；不预写合并成功。独立合并审计另存仓库外 PR6-merge-20261019 目录，原实施与评审证据不覆盖。
