# MAP-TERMS-24｜24节气视觉规划文档核验

日期：2026-10-24（Asia/Shanghai）；[Issue #29](https://github.com/wz901943-cmyk/farm-story/issues/29)；分支 `docs/map-terms-24-issue-29`；[Draft PR #30](https://github.com/wz901943-cmyk/farm-story/pull/30)。
审计main基线：`e0f34c9b71af71b30aaca2a4706f21c566967738`，PR #28已合并。用户选中“第3步补24节气视觉对照表，采用四季基础外观＋节气局部变化”后回复“好，那补一下吧”。本轮仅补规划与待审文档，不制作素材／灰盒／代码，不沿用旧合并授权。

## 内容与批准边界

- [地图计划v1.7第3步](../plans/DEMO-MAP-ART-01_PRODUCTION_PLAN.md#map-terms24)列全24个节气、四季各6项，包含同季节内的枝芽／叶量／草花／荷叶／落叶／冬枝等局部记号及复用方式。
- 用户已同意补表和复用方法；每项新外观与组合仍proposed。当前Demo只先春分／夏至，其余22项及秋冬素材后续任务审阅；本表不是物候日期／气候规律说明，不冻结新历法或自然日期。
- 固定17色、同画布线稿／色块、中性遮挡底和程序恢复遮罩保持。未上色时也用轮廓与疏密表现差别；天气／时段、真实业务和添色记录独立，不新增强制雨雪、奖励、作物或schema。
- 第3步规划和样板，第4～6步春分分批，第7步夏至变体，第8步独立效果，第9步当前春夏验证／未来相邻节气差分；开发下一项仍是独立第2步灰盒任务准备，未跳步。

## 修改范围与追踪

8项Markdown：制作计划、PROJECT_PROGRESS、README、路线图、决策登记、未决登记、GDD阅读索引、本核验。前7项基于main修改，新增本核验；AGENTS、GDD两正文、所有ADR、源代码／配置／资源、V4图像／SVG／坐标、原活动工程／用户档／旧交付保持。

五份状态入口同步到本Issue与同一审计基线；GOV-01已合并及已有整体认可保留。本次逐节气候选与文档审阅／合并pending分开记录；原历史折叠块不修改，制作计划既有流程与规则仅作版本／追踪修订。补表和入口变更有逐项替换清单，逆向核对可以还原7份基线原文。

链路：Issue #29 → `docs/map-terms-24-issue-29` → [Draft PR #30](https://github.com/wz901943-cmyk/farm-story/pull/30) → 本核验 → 文档人工审阅pending → 单独合并授权pending。reviewer／reviewed_at／approval_evidence=null；提交后停止，不合并或自行关闭Issue，不处理其他PR／Issue。

## 实际检查

本次辅助脚本和证据在 `D:/farm/work/terms24_*.py`、`D:/farm/artifacts/MAP-TERMS-24-20261024-01`。最终文件／Git对象／远端blob与HEAD由该目录 `publication_receipt.json` 绑定，不在提交正文循环写自身SHA。

| 检查 | 实际命令／方式 | 结果 |
|---|---|---|
| 节气表与边界 | `python D:/farm/work/terms24_check_20261024.py final`，全表逐行与语义审阅 | PASS：24项唯一／顺序／四季各6，Demo两项与后续22项、proposed／天气独立／添色与阶段约定已核对 |
| Markdown／状态／内部链接 | 同脚本，遍历全部版本Markdown相对路径与锚点，检查新表列数／标题／围栏／五入口一致 | PASS：954项相对路径、35项Markdown锚点，五入口一致 |
| Git diff／范围／历史 | 同脚本，范围外对象比较、替换清单逆向还原、`git diff --check`及实际diff阅读 | PASS：8项文件范围、351项范围外基线Git对象、原历史块保持，7份原文可逆向还原 |
| 保护集合与文件摘要 | 编辑前后活动工程、设计源、用户档及旧交付文件SHA-256／集合比较 | PASS：935项文件、19个旧交付目录，分支／HEAD／status／main引用保持 |
| 远端交付 | Draft PR创建后核对Issue／branch／PR base／head／文件与blob，复读main和其他PR | PASS：初次发布8项远端blob与本地Git对象匹配；最终HEAD另由发布收据绑定 |
| 引擎／游戏／逻辑测试／Windows构建 | NOT_RUN | 纯文档不适用，未制作样板或素材，旧游戏测试不说成本次重跑；无CI不称CI通过 |
| 用户文档／外观／游戏体验 | NOT_RUN | 文档人工审阅pending，未获本PR合并授权，不代签样板外观或玩法体验 |

本轮检查与内容整理时将两条新增登记行并入原表，并把白露的基础枝叶差异和第9步“目标”措辞写清；没有由此改游戏规则。文档初轮检查PASS；编辑前后的真实结果与后续最终HEAD绑定均留本机收据。

已知限制：Actions工作流0；main接口protected=false，保护详情／rulesets／有效规则读取403，详情UNVERIFIED。本次不配置这些。表内植物／外观／条件需后续参考与小样取舍，不将补全24行标成24套素材已完成；现行春分／夏至与正式游戏Day3回看边界保持。
