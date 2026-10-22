# DEMO-COLOR-05｜Day 3早晨保存终点的文档核验

日期：2026-10-22；基线e18ddb03a58e96258785853869dcf78f6ab6b364。授权与用户选段原话见[DEMO-COLOR-05](../decisions/DEMO-COLOR-05_DAY3_SAVE_BOUNDARY.md)。仅同步方案/文档核验/原Draft PR #16，不编码或合并。

执行命令：`python D:/farm/work/check_color_day3_docs_20261022.py check`。真实结果见 `D:/farm/artifacts/DEMO-COLOR-05-DAY3-PREP-20261022-01/document_checks.json`；检查本次14份Markdown范围、范围外版本文件摘要、userdata/旧artifact证据/两版独立小样摘要、相对链接/冲突标记、六目标表未变、用户采纳/技术待审边界及git diff --check。browser-profile/browser-temp/crash-dumps运行缓存明确排除，不把缓存审计称为游戏验证。

源码只读事实：当前loop_world.from_snapshot日期只接受1/2，sleep在day>=2时返回slice_complete，农田过夜export_plots会成长并清水；旧Store/控制器没有添色与Day 3终点链路。本轮仅据此提出新规则按1/2/3校验、Day 2第二次真实换日保存、Day 3只作终点及旧规则默认行为隔离。源码、场景、配置、测试、资源和旧档本轮不改。

## 已采纳与未验证严格区分

已采纳：新切片Day 2收获上色→晚上睡觉保存→Day 3早晨终点→退出重进保留颜色；夏季经营后接，旧两日版本保留。每格成功收获入包后3秒上色、动画不锁操作、仅睡觉保存继续有效。

待审：新世界/Store日期范围、终点模式/提示、具体schema/字段/独立目录、保存原子性/不明确提交恢复、材质/资源适配。技术人工字段仍null，不把边界采纳一起批准所有技术参数。

NOT_RUN：Godot/Shader/Tween、真实Day 2→3睡觉保存与跨进程读取、故障/重试/备份、旧场景回归、Windows Debug/Release新包、性能、Day 3/夏季或完整Demo体验。此前浏览器小样证据与已通过的旧两日/院落证据不回写、不转签。本次没有重跑浏览器或游戏。

本轮结束时保留原Draft PR #16待审，不合并；实际游戏仍delivery-v4/两日六槽，不能向用户称其已可在Day 2睡觉保存颜色。下一步需对应技术审阅和实施授权。
