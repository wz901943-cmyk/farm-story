# GOV-01｜审计与验证记录

## 2026-10-24本次审阅认可与独立合并授权

用户本聊天明确：“我审阅过了，可以合并”。据此记录GOV-01管理文档整体审阅approved_by_user，reviewer=本聊天用户、reviewed_at=2026-10-24（仅日期精度）、approval_evidence=该原话及所指PR #28。另授权技术复核无阻塞后仅以普通Merge Commit合并PR #28，合并后停止。实际状态见[PR #28](https://github.com/wz901943-cmyk/farm-story/pull/28)，不预写成功。

本轮仅在原13项管理文件范围内同步上述真实授权及会过期的入口文案；13项之外345项基线Git对象、两份GDD正文、全部游戏代码／资源／玩家档和原活动工作树保持。Markdown、相对链接／锚点、状态一致性、历史与范围检查按本次最终HEAD复核，结果及合并前后SHA／父提交／树绑定见本机 `D:/farm/artifacts/PR28-review-merge-20261024-01/merge_receipt.json`；引擎／游戏／逻辑／构建均NOT_RUN，未配置CI不称CI通过。

下文是GOV-01初次Draft交付时的完整核验快照，原pending／Draft／未授权合并只表示当时状态，由本次明确反馈覆盖；旧收据不改写。该认可仅针对管理文档整体，不补签游戏体验／逐项清单，不关闭Issue #27，不开始灰盒或其他系统。


任务：[Issue #27](https://github.com/wz901943-cmyk/farm-story/issues/27)；分支 `docs/gov-01-issue-27`；PR：[Draft PR #28](https://github.com/wz901943-cmyk/farm-story/pull/28)。
基线main：`115dcf75d1bf16b855145252b63e993cd2cb87bf`，2026-10-24。游戏／引擎／逻辑／Windows构建 NOT_RUN（本次纯管理整改）。

## 审计发现与处理

| 发现 | 本次处理与证据 |
|---|---|
| 路线图仍写PR #16待授权／main3e8636a／下一步料理；多个登记还停在旧添色准备 | 真实读取GitHub后校准五份状态入口，统一main115dcf75、#16/#26 merged、#11 open，以及地图计划第2步任务准备。以[进度当前摘要](../../PROJECT_PROGRESS.md#gov-current)为统一入口 |
| 登记将已采纳的容量／25%返种／数值／收尾／3秒起点仍列建议，混入已替代分值／收购箱 | [决策登记](../registers/DECISION_REGISTER.md#gov-decisions)与[未决登记](../registers/OPEN_QUESTIONS.md#gov-questions)分别写明已定方向、可调起点、实际实现、真正待决和superseded；不改GDD或ADR |
| AGENTS反复累积“当前”任务、合并授权与过程日志，执行规则不易定位 | 333行旧全文原字节保存为根目录[AGENTS_HISTORY](../../AGENTS_HISTORY.md)，保留相对链接落点；新[AGENTS](../../AGENTS.md)38行，按读取→Issue／分支→真实验证／同步→PR／人工／合并组织 |
| 没有普通Issue及开发任务模板；PR模板混合技术清单与用户批准 | 创建[Issue #27](https://github.com/wz901943-cmyk/farm-story/issues/27)后才改仓库；新增[任务模板](../../.github/ISSUE_TEMPLATE/development_task.md)，对齐[PR模板](../../.github/PULL_REQUEST_TEMPLATE.md)，使用Refs和独立人工门禁；[旧PR模板](../../.github/PR_TEMPLATE_PRE_GOV01.md)全文保留，仅去除原第23行末尾空格，原blob仍保存在基线Git历史及本机证据 |
| 无专门GDD导航；本机活动分支与main不同，存在未提交试放 | 新增[GDD阅读索引](../gdd/README.md)，不改GDD正文；在独立worktree操作并保护原活动工程，不能称其在main或干净 |
| 春饼方案只在本机历史分支，不在当前main | 读取本机提交b8ecb65c原方案及批准记录，仅登记已有三步方向与未发布边界；原计划不夹带进入本PR。复核命令见下文 |
| 没有工作流，保护详情受套餐403限制 | 真实远端读数及失败保存于[远端快照](GOV-01_REMOTE_SNAPSHOT.json)；明确工作流0、protected=false与详情UNVERIFIED，不配置、不声称CI或强制门禁通过 |

## 开工阅读与实际来源

修改前已完整读取基线AGENTS与PROJECT_PROGRESS（历史完整保留）；随后读取README、[有效路线](../plans/DEMO_V0.1_ROADMAP.md)、GDD目录／当前GDD、PLAT-01与ADR-T0-01～06、DEMO-BASELINE-01、[决策登记](../registers/DECISION_REGISTER.md)、[未决登记](../registers/OPEN_QUESTIONS.md)、PR模板和相关验证。

状态判断交叉核对以下原始记录：

- [PR16收尾评审](PR16_CLOSEOUT_REVIEW.md)、[工具发布核验](DEMO-TOOLS-01_GITHUB_SYNC.md)、[旧进度整理核验](PROGRESS-OVERVIEW-01_CHECKS.md)，这些历史结果不说成本轮重跑。
- [数值与中断采纳](../decisions/DEMO-DESIGN-REVIEW-01.md)、[添色六目标](../decisions/DEMO-COLOR-03.md)、[分层3秒](../decisions/DEMO-COLOR-04_LAYERED_INK.md)、[农事反馈](../decisions/DEMO-FARM-FEEDBACK-01.md)、[美术规范](../assets/ART_STYLE_GUIDE.md)。
- [地图制作v1.6](../plans/DEMO-MAP-ART-01_PRODUCTION_PLAN.md)与[V4参考](../plans/maps/DEMO-MAP-ART-01-LAYOUT-V4/README.md)，保持Git对象不变，不将参考尺寸与候选点位升格精确验收。
- main源码只读核对：`scripts/demo/color_world.gd`第45行六槽、第68行1～3日边界，`color_store.gd`的schema3，`color_courtyard.tscn`现有6×6占位田与六快捷入口；不是游戏运行证据。
- 本机 `git show b8ecb65cf9aedbd04c02a446984d2a3e0a373fb6:docs/plans/DEMO-COOK-01_SPRING_PANCAKE_PLAN.md` 及同提交的 `docs/decisions/DEMO-COOK-01.md`；现行main不存在该两文件，不制造相对链接或远端交付声称。

### GitHub真实状态

API读取main ref、branch、全量分页Issues及开放PR、workflows、main checks／runs、保护／ruleset／有效规则；特别单独读取PR #11／#16／#26信息。开工时普通Issues=0、开放PR仅#11；Issue #27创建于2026-10-24T05:46:22Z，先于本次仓库编辑。交付复核时开放PR为#11与本次Draft #28，普通Issue仅#27且open。远端状态为时间点快照，查询时间和SHA见JSON，不作为持续监控。

| 对象 | 真实状态 | 关键SHA |
|---|---|---|
| main | 当前审计基线 | 115dcf75d1bf16b855145252b63e993cd2cb87bf |
| PR #11 | open、非Draft、未合并，旧八域已失去设计权威；本次不改 | head35b430da628eae953685702457b8a0de7efb1f8b |
| PR #16 | closed／merged，不再是文档待审PR | merge49b4814e7240c338dfd33e04f2b4e97951a6e55d |
| PR #26 | closed／merged，地图制作流程已进入main | merge115dcf75d1bf16b855145252b63e993cd2cb87bf |
| Actions／保护 | 工作流0；branch protected=false；保护详情／rulesets／有效规则均403、详情UNVERIFIED | 未更改仓库设置；不是CI PASS |

## 修改范围与历史保留

共13项管理文档／模板：AGENTS及原文归档；README、PROJECT_PROGRESS、路线图、决策／未决登记；Issue模板、PR模板及旧模板归档；GDD索引；本核验与远端JSON快照。五份状态文档保留原标题及完整原正文，在明确的历史details块中；已有嵌套历史块也不删。

GDD两正文、全部ADR／游戏代码／资源／配置／玩家档／V4图像与SVG及坐标、制作计划v1.6均不修改。基线352项版本文件，增加6项管理文件后共358项；13项差异之外345项基线Git对象保持。活动工程仍 `feat/demo-garden-placement-01`、HEAD `aac37ca136ea4dd9b88e667e31fdad0239888149`，原未提交文件集合及字节保持；本次worktree为 `D:/farm/review/GOV-01-ISSUE-27-20261024-01`。

## 实际检查

环境：Windows PowerShell、Python标准库、Git；辅助与收据均在D盘。以下检查针对本分支实际文件，不将未来游戏规格表当结果。最终提交HEAD／树与受检文件摘要绑定由仓库外 `D:/farm/artifacts/GOV-01-20261024-01/publication_receipt.json` 记录，避免在提交内容中循环写自身SHA。

| 检查 | 实际命令／方式 | 结果与覆盖 |
|---|---|---|
| 文档／模板格式 | `python D:/farm/work/gov01_check_20261024.py final` | PASS；新增正文标题空行、表列数、代码围栏、details、空白及Issue YAML键／七项字段、PR门禁字段；历史原文保持，不用格式化重写它 |
| 相对链接／锚点 | 同一脚本遍历全部358项中的Markdown，含历史归档 | PASS；942项有效相对路径、23项Markdown锚点；外部URL不冒称逐页内容校验，关键GitHub状态另用API核实 |
| 五入口状态一致性 | 同脚本＋Codex逐项技术审阅（不代替用户批准） | PASS；五当前块的main、阶段、Issue／分支／PR、开放／合并、阻塞／下一项及pending门禁，与远端证据／计划交叉核对；设计数值与实际六槽分开 |
| Git范围／历史 | 同脚本，`git diff --check 115dcf75d1bf16b855145252b63e993cd2cb87bf`、完整diff审阅 | PASS；13项范围、345项范围外Git对象与工作树差异检查、AGENTS原字节归档、旧PR模板仅去行尾空格及5份完整历史正文验证 |
| 活动工程／用户档／设计源／旧包 | 本次编辑前后执行保护快照，逐文件SHA-256及集合比较 | PASS；935项文件、19个旧交付目录，原分支／HEAD／status／main引用保持 |
| GitHub交付 | 推送后只读比对PR base／head／Draft／文件列表及每项远端blob，复读main与其他PR | PASS（已核首个发布提交；最终HEAD另绑定收据）；结果由发布收据绑定，不预写合并／人工通过 |
| 游戏／引擎／逻辑测试／Windows Debug和Release构建启动 | NOT_RUN | 纯管理整改，不适用；未运行游戏、不创建玩家档、不称旧测试本轮通过 |
| 人工文档审阅／游戏体验 | NOT_RUN | GOV-01人工验收pending；reviewer=null、reviewed_at=null、approval_evidence=null；合并授权pending |

首轮文档检查真实FAIL：4个新自定义锚点后缺标题前空行，补齐后复查PASS。随后暂存文件检查真实FAIL：旧PR模板原第23行自带行尾空格，新增原样归档会触发git diff --check；仅删除归档中这一个空格，模板文字与规则不变，原字节另存本机证据并保留基线Git对象。初轮、暂存失败及修正收据均保留。整理时另修正ADR链接文件名，并发现春饼方案不在main，改为标明本机证据；没有借此导入玩法方案。

## 要求逐项对应与追踪

| 用户要求 | 交付证据／边界 |
|---|---|
| 先审计与真实状态，核PR11／16／26 | 上述阅读清单、Git／API命令与JSON快照、受保护工作区基线；没有沿用旧“PR16待合并” |
| 修改前有Issue入口 | Issue27创建时间与范围／验收／测试／禁止项；编辑前已建立分支及保护快照 |
| 五份状态一致、设计／待定／历史分明 | 五份当前摘要与历史details、两个登记的状态分拆；当前入口固定为PROJECT_PROGRESS，不改批准设计 |
| 精简AGENTS不丢规则／历史 | 新规范4段执行流程、旧333行原字节归档；D盘、范围保护、来源许可、真实测试、人工／合并与停止点保留 |
| 轻量Issue与PR模板一致 | 七项任务模板＋PR引用Issue，仅补实际变化／证据；人工／合并pending分开，没有Projects或仓库设置变更 |
| 独立分支、真实检查、同步与PR | Issue27 → docs/gov-01-issue-27 → [Draft PR #28](https://github.com/wz901943-cmyk/farm-story/pull/28) → 本核验／发布收据 → 人工验收pending → 单独合并授权pending |
| 严格限制与提交后停止 | 仅13项管理文件，main不变、活动原改动不动、其他PR不动；不运行游戏、不开始灰盒、不代签、不合并、不自行关闭Issue |

## 仍存在的缺口与下一项

文档约定没有平台强制执行：Actions未配置，main保护详情因403无法读取。本次不变更套餐／保护／权限／CI，后续可单独提仓库门禁可用性与最小CI评估任务。历史逐项人工、精确包／设备／时长等缺证字段继续未知；已有整体认可仍有效。

GDD正文、ADR和详细验证中的历史叙述保持原样，入口指引按日期／后续决定解释；本机春饼准备稿仍未发布。未来执行必须重新读取当前GitHub事实，不能把本日期快照永久当现状。

下一项独立任务建议：先明确地图制作第2步灰盒实走任务与新种植点／既有工具衔接方案，取得具体范围与实施授权后再执行。本轮提交一个Draft PR后停止；不实施该建议。
