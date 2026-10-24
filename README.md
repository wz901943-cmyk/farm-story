# 农场物语 · Farm Story

## 当前入口（2026-10-24）

[查看新庭院二维布局 v2](docs/plans/maps/DEMO-MAP-REDESIGN-03/README.md) · [项目当前进度](PROJECT_PROGRESS.md#gov-current) · [GDD](docs/gdd/README.md) · [路线](docs/plans/DEMO_V0.1_ROADMAP.md#gov-roadmap)

当前是 [DEMO-MAP-REDESIGN-03 / Issue #33](https://github.com/wz901943-cmyk/farm-story/issues/33) 的设计发布。用户已撤回 V4 布局认可，并确认本版用于 GitHub 待审交付；V4 原件与历史保留，不继续作为坐标、河道、道路、菜畦、点数或尺寸约束。

本版仅图纸与文档；精确空间参数和新图灰盒仍未定，用户本次“合并吧”已单独授权技术复核无阻塞后普通合并[PR #34](https://github.com/wz901943-cmyk/farm-story/pull/34)，实际结果见PR；合并后停止。当前可玩功能仍是两春作农事、田地添色、角色／工具与睡觉存读档，Day3仅回看。详细状态与停止点统一见进度页；旧入口完整保留如下。

<details>
<summary>此前入口与完整历史（V4认可已被撤回，旧“当前／下一步”不作为本轮依据）</summary>

## 当前入口

先看[项目当前进度](PROJECT_PROGRESS.md#gov-current)、[GDD索引](docs/gdd/README.md)和[制作路线](docs/plans/DEMO_V0.1_ROADMAP.md#gov-roadmap)。执行任务前读[AGENTS](AGENTS.md)，设计状态查[决策登记](docs/registers/DECISION_REGISTER.md#gov-decisions)，待决项查[未决登记](docs/registers/OPEN_QUESTIONS.md#gov-questions)。

本次文档审计基线：2026-10-24，main `e0f34c9b71af71b30aaca2a4706f21c566967738`（PR #28已合并）；后续变化须重新读取GitHub，本摘要不作为持续监控。

- 当前阶段：V4布局已认可、地图计划v1.6已合并；本次v1.7补24节气视觉对照与复用方法，合并状态见PR #30。灰盒、恢复分区图、样板与正式素材尚未实施。
- 当前任务：[MAP-TERMS-24 / Issue #29](https://github.com/wz901943-cmyk/farm-story/issues/29)，分支 `docs/map-terms-24-issue-29`；用户本次明确“好，合并吧”，单独授权复核无阻塞后普通合并[PR #30](https://github.com/wz901943-cmyk/farm-story/pull/30)，合并后停止。表内逐项外观仍proposed，独立样板／游戏体验仍未验收；实际合并状态以PR为准。
- 开放 PR：历史遗留[#11](https://github.com/wz901943-cmyk/farm-story/pull/11)仍open/unmerged，不处理；本次[#30](https://github.com/wz901943-cmyk/farm-story/pull/30)状态见链接。[#16](https://github.com/wz901943-cmyk/farm-story/pull/16)、[#26](https://github.com/wz901943-cmyk/farm-story/pull/26)、[#28](https://github.com/wz901943-cmyk/farm-story/pull/28)均closed/merged，不沿用其合并授权。
- 当前阻塞：本次PR #30已取得独立合并授权；灰盒实施仍需独立任务与具体授权，逐项外观／样板审阅仍pending。Actions工作流0；main接口 `protected=false`，保护详情／rulesets／有效规则403，详情UNVERIFIED，不称CI通过。
- 下一项独立任务建议：明确地图第2步灰盒实走任务及新种植点与现有工具接口衔接方案；本次不实施、不自动授权。

当前状态统一入口：[项目当前进度](PROJECT_PROGRESS.md#gov-current)。设计、实现、测试、人工认可及合并是不同状态；GOV-01已获整体认可并合并；本次只授权补充节气视觉规划，不补签逐项样板／游戏体验或下一阶段实施。

本页与路线／登记仅保留入口摘要；详细当前状态以进度页为统一入口。本轮节气视觉补充及限制见[文档核验](docs/verification/MAP-TERMS-24_CHECKS.md)，具体候选见[第3步24节气表](docs/plans/DEMO-MAP-ART-01_PRODUCTION_PLAN.md#map-terms24)。游戏设计目标与当前试玩功能须分开阅读；下方完整旧正文仅供追溯。

<details>
<summary>GOV-01 之前的完整历史快照（旧“当前／下一步”不作为执行入口）</summary>


## 当前地图计划：执行细节已补齐（2026-10-24）

[制作计划v1.6](docs/plans/DEMO-MAP-ART-01_PRODUCTION_PLAN.md)已整合局部瓦片、高低层次、分层添色流程，并增加种植点／工具衔接检查、素材交付模板、春夏×未恢复／部分恢复／全部恢复六种状态对照，以及首批素材运行记录。

V4布局已获用户整体认可并由[PR #25](https://github.com/wz901943-cmyk/farm-story/pull/25)合并；当前下一项是明确第2步灰盒任务。买卖统一通过货郎。制作计划见[PR #26](https://github.com/wz901943-cmyk/farm-story/pull/26)。用户已单独授权审核后普通合并本PR，实际状态以PR为准，合并后停止；灰盒与素材尚未开始，具体尺寸和参数在对应阶段确定。以下旧正文按记录当时状态理解。

<details>
<summary>历史进度与制作过程（原文保留）</summary>

## 添色地图制作补充：先验证两层素材与恢复遮罩（2026-10-24）

[制作计划](docs/plans/DEMO-MAP-ART-01_PRODUCTION_PLAN.md)明确：第2步灰盒预留恢复范围；第3步按“整院风格草图→添色分区图→小场景线稿／色块→恢复遮罩小样→确认规范”推进，再于第4～6步逐批制作地表、设施和植物。

线稿始终显示，下面的色块由程序控制恢复遮罩逐渐显露，通常无需手绘第三张图。第7步检查换季保留恢复进度，第8／9步检查效果、整院补全和正式接入后的保存读取。流程已补入[Draft PR #26](https://github.com/wz901943-cmyk/farm-story/pull/26)，本次只更新文档，尚未开始灰盒或样板制作。

## 高低层次补充：低台基与下沉水面（2026-10-24）

[制作计划](docs/plans/DEMO-MAP-ART-01_PRODUCTION_PLAN.md)增加轻微高低落差：主屋／檐下略高，院子、菜园和生活主路大体同层，荷塘与河面较低，桥／码头画出厚度及支撑。通过顶部、侧面、台阶、遮挡与少量接触阴影表达，继续使用简笔平涂17色。

第2步先验证高低区域和上下通路，第3步做“台基＋台阶＋人物”分层样板，第4／5步制作岸坎和台基设施。方向已按用户要求补入[PR #26](https://github.com/wz901943-cmyk/farm-story/pull/26)，当前只是文档更新，未改布局图或开始实施。

## 地图制作补充：连续地表、局部瓦片与独立物件（2026-10-24）

[制作计划](docs/plans/DEMO-MAP-ART-01_PRODUCTION_PLAN.md)已补充：自然草土与不规则水岸优先用连续底图／大覆盖块，石板路和重复墙段局部用瓦片，房屋、树、设施和可操作物件独立组织。

V4布局已由[PR #25](https://github.com/wz901943-cmyk/farm-story/pull/25)合并并获整体认可。下一步仍是灰盒实走：第2步可用临时占位验证，第3步确定瓦片尺寸、接缝及线稿／色块样板，第4步制作并铺设正式地表；第5步补重复墙段，第7步做季节变体。本次只同步文档为待审PR，灰盒和正式素材尚未开始。

## 2026-10-24最新确认：V4布局整体认可与PR #25合并授权

用户本聊天明确“布局可以了，合并吧”。据此记录V4庭院布局整体审阅approved_by_user（reviewer=本聊天用户，日期精度），并单独授权审核无阻塞后仅普通合并[PR #25](https://github.com/wz901943-cmyk/farm-story/pull/25)，合并后停止。具体合并状态以该PR为准，不预写成功。

本次认可针对布局结构，不补签Godot实走、碰撞、工具命中、镜头、精确尺寸／容量或操作手感；1920×1280、21个种植位置及灶台北移48参考像素仍可在后续灰盒中校准。图像、SVG与候选布局数据保持原样。第2步灰盒、正式素材与游戏地图接入尚未开始，需下一项任务授权。

下方“整体布局待审／未授权合并／发布后停止”是此次明确反馈前的历史快照；不再重复索取本次布局整体认可或PR #25合并授权。已有可玩功能、Day3回看终点及玩家档保持；本轮仅文档复核，不运行引擎、游戏或构建。


## 当前地图进度：V4布局草案（2026-10-24）

[查看布局图与说明](docs/plans/maps/DEMO-MAP-ART-01-LAYOUT-V4/README.md) · [制作计划](docs/plans/DEMO-MAP-ART-01_PRODUCTION_PLAN.md)

第1步布局已交付：两处生活菜园、树下待客区、荷塘、装饰角落与桥头岸路。买卖统一通过货郎，独立收购箱取消；灶台向北微调。尺寸及种植点仍是候选，本轮仅同步文档与预览图，尚未进入灰盒或接入实际游戏。

下方较早“尚未画布局／第1步未开始”等表述按对应历史时点理解。当前可玩功能与存档保持；本分支不合并、不代签布局或新操作手感。


## 地图制作计划（2026-10-24）

新的[江南庭院地图制作计划](docs/plans/DEMO-MAP-ART-01_PRODUCTION_PLAN.md)采用固定布局、分层素材与季节替换：先布局／灰盒实走，再完成春分院落、夏至变体和环境验证。当前仅同步计划与索引，旧庭院试放搁置；菜园按用户认可的生活化概念设计，采用沿墙错落菜畦与灶旁小菜地，不受6×6或36格限制；具体菜畦和种植点在第1步确定。

本计划的文档审阅与合并状态见[PR #24](https://github.com/wz901943-cmyk/farm-story/pull/24)。用户已单独授权合并该文档PR，地图制作仍按后续独立任务推进。已可玩功能的最新合并为[PR #23](https://github.com/wz901943-cmyk/farm-story/pull/23)，浇水／九宫格手感仍待试玩。下方旧“本分支／未合并”描述保留为对应历史状态。


本分支同步四方向浇水与九宫格工具交互；人物平涂与完整四方向锄地已由PR #22合并main。本轮发布／条件合并授权、范围和实际核验见[同步记录](docs/verification/DEMO-TOOLS-01_GITHUB_SYNC.md)，实际合并状态以该分支PR为准。下方旧待审／未发布文字保留为对应历史状态。

以江南临河院落为舞台的Godot乡村生活Demo，采用线稿逐步恢复色彩的表现。当前处于可玩Demo制作阶段。

## 本分支待审：简笔平涂人物与完整四方向锄地

本分支已完成统一17色的站立／行走和四方向锄地；成功锄地后站定播放完整动作，结束才可移动／切工具／继续农事，农田操作距离统一为一格48像素。菜单／失焦暂停后可继续，触地衔接原3秒墨洇；150／250移动、碰撞、schema3和只睡觉保存保持。

用户已认可本轮整体体验，并授权推送、建立待审版本与审查；**尚未授权合并，main尚未纳入本分支修订。** 审查及当前范围见[发布审查](docs/verification/DEMO-HOE-01_GITHUB_REVIEW.md)、[试玩认可](docs/verification/DEMO-HOE-ACCEPT-01.md)和[进度总览](PROJECT_PROGRESS.md)。本次审查重跑锄地48／角色31／农事场景32／模型99通过，构建与原生程序证据按各自受测版本沿用，不称CI通过。

最新本机试玩包为`D:/farm/artifacts/DEMO-HOE-LOCK-01-20261023-01/delivery`：正常院落运行`release/Launch-FarmStory.cmd`，四方向预览／隔离一格体验运行`Launch-HoePreview.cmd`。包和个人存档不上传；下一项先完成本分支评审，后续浇水动作等另定范围。

## 已合并main的原基线（以下为本分支修订前快照）

**基础农事闭环、田地添色反馈及默认女主角移动已进入main，完整四日Demo仍在制作。** 最新功能合并为 [PR #20](https://github.com/wz901943-cmyk/farm-story/pull/20)。

| 已经可以玩 | 还在制作 |
|---|---|
| 在占位院落中移动、选工具、种韭菜／胡萝卜、浇水、睡觉换日、收获及读档 | 人物挥工具动作、新整齐布局与完整场景美术、第一人称料理、招待／交易／夏季内容、换装 |
| 田地线稿／色块、锄地墨洇、作物状态与水痕渐显 | 灶台及全院恢复、完整Demo收尾 |
| 女主角四方向站立／走路，斜向侧身，行走150／Shift奔跑250 | 当前第3天早晨仅回看；尚未开放第3天继续经营 |

当前女主角移动和速度的整体试玩体验已获用户认可；逐项人工清单与精确构建／设备信息未补签。详细范围、验证、当前存档与下一步见 **[项目进度总览](PROJECT_PROGRESS.md)**。

## 试玩入口

- Godot 4.7.2标准版打开 `project.godot`，F5运行、F8停止；当前主场景为 `scenes/demo/color_courtyard.tscn`。
- WASD移动、Shift奔跑；1锄头、2水壶、3韭菜种子、4胡萝卜种子，左键在近处操作田格，E拾取。
- 走近院内竹床点击并确认睡觉。仅睡觉保存，退出不会自动保存；A/B槽可继续原进度。
- 最新独立包位于本机 `D:/farm/artifacts/DEMO-CHARACTER-SPEED-02-20261023-01/delivery`，优先运行 `release/Launch-FarmStory.cmd`。GitHub保留源码、素材与说明，未上传试玩EXE／PCK／ZIP或个人存档。

## 设计与记录

- [Demo V0.1权威设计](docs/gdd/DEMO_V0.1.md)：包含后续产品目标，不能把全部设计当成当前已交付功能。
- [女主角整体试玩认可](docs/verification/DEMO-CHARACTER-ACCEPT-01.md)／[150与250速度核验](docs/verification/DEMO-CHARACTER-SPEED-02_CHECKS.md)。
- [素材来源与替换约定](resources/demo/character/README.md)／[执行约定](AGENTS.md)。
- 下一项建议先做正面锄地动作小样，目前尚未开始。

---

<details>
<summary>历史README与阶段说明（原文保留，不代表当前入口或进度）</summary>


## 当前可试玩与待审状态（2026-10-22）

本分支已接入锄地3秒墨洇、六种主体农事状态素材和0.5秒水痕渐显；仅睡觉保存到Day 3早晨，读档保留农田/库存/颜色。当前入口为scenes/demo/color_courtyard.tscn，两春作/六槽；第三天只回看，料理、招待、夏季经营和全院恢复尚未实现。

最新Windows包：D:/farm/artifacts/DEMO-WATER-FADE-01-20261022-01/delivery，优先release/Launch-FarmStory.cmd；A/B档在D:/farm/userdata/demo-farm-feedback-01，schema 3，不自动迁移旧档。用户已整体认可当前体验，精确包/设备/时长/逐项清单未签。

[PR #19](https://github.com/wz901943-cmyk/farm-story/pull/19)已合入本分支4098d34；[PR #16](https://github.com/wz901943-cmyk/farm-story/pull/16)现包含方案与实现，正在正式待审整理，尚未进入main（3e8636a）。[本轮收尾评审](docs/verification/PR16_CLOSEOUT_REVIEW.md)区分本轮核对和既有游戏证据；本轮不重跑游戏/构建，不合并或开发下一系统。以下逐日补记保留为历史；较早入口、包、规则和pending状态按原时点理解。

2026-10-22添色实施收尾：用户“可以，你审阅好就可以开始了”授权受委托技术审阅后开发/验证/Windows试玩包/待审实现PR，见[审阅与范围](docs/verification/DEMO-COLOR-01_TECHNICAL_REVIEW.md)。本切片已实现分层田格、真实成功收获后3秒墨洇、独立连续动画、schema 2/独立D盘档、Day 2睡觉保存到Day 3早晨终点并读档保色；真实执行与失败轮次见[实现核验](docs/verification/DEMO-COLOR-01_IMPLEMENTATION_CHECKS.md)。新模型88项、场景21项、旧14组682项、进程边界4项、双包资源各14项、原生EXE四次32项及GPU观察器5项通过；用户试玩pending/null，实现PR不合并。新包D:/farm/artifacts/DEMO-COLOR-01-IMPL-20261022-01/delivery，旧包/旧档/旧认可保留。分支feat/demo-color-01基于未合并文档PR #16头4d32008，暂以该文档分支为实现PR base；main3e8636a、PR #16/#11不合并。不做夏季经营或其他系统。下方旧未授权编码/待审/未实现/仅隔离含色保存是准备阶段快照，按对应范围历史理解；未覆盖的全院/料理/终局方案仍待实施。

2026-10-22最新边界采纳：Day 3早晨作为新添色切片终点，见[DEMO-COLOR-05](docs/decisions/DEMO-COLOR-05_DAY3_SAVE_BOUNDARY.md)。用户选中“Day 2收获上色→晚上睡觉保存→Day 3醒来→退出重进颜色仍在；夏季经营后续接，旧两日版本保留”的建议，回复“可以，按照你这个来”。据此同步方案与原Draft PR #16；仅睡觉保存/3秒/成功收获触发保持，不开放Day 4或夏季经营。旧“新切片停Day 2/含色仅隔离验证/不加Day 3”被覆盖；实际游戏仍delivery-v4/两日六槽，本轮未编码/运行/构建/合并，technical_review=pending，技术人工字段null。

2026-10-22最新：分层素材与统一3秒已获用户确认，见[DEMO-COLOR-04](docs/decisions/DEMO-COLOR-04_LAYERED_INK.md)。同画布透明线稿常显、下方无描边色块受遮罩显露；田格/设施/整院均以3秒为可调起点，覆盖旧两整张图和分级时长建议。用户“好，下一步吧”仅授权[Godot接入准备](docs/plans/DEMO-COLOR-01_GODOT_INTEGRATION.md)、文档核验与原Draft PR #16更新。实际游戏仍delivery-v4/两日六槽，Day 2无下一次睡觉；technical_review=pending，未授权编码/引擎运行/构建/新游戏试玩/合并。原图、小样01/02、旧档及历史证据保持，旧日期冲突快照由本条覆盖。

2026-10-22最新采纳：用户对上一轮收尾/中断处理/现有数值草案/第五天观察项建议回复“可以，按你的这个来”。[DEMO-DESIGN-REVIEW-01](docs/decisions/DEMO-DESIGN-REVIEW-01.md)记录approved_by_user：全彩后自由欣赏→睡觉保存→字幕、读档回彩院；料理暂停、退出保留材料、未上菜可取消、已上桌吃完回应结算再睡；36格/叠99/25%返种及既有配给/用量/产出间隔/价格表采纳为可调Demo起点。第五天仍未齐只列完整试玩观察项，兜底不算已解决。具体视觉/手势/UI/原子提交/schema等仍分项待审，不把其他proposed一起批准；仅文档/核验与原Draft PR #16更新，不编码/运行/构建/新试玩/合并。此前数值/收尾待采纳是旧日期状态，实际游戏仍delivery-v4/两日六槽；main和旧档/证据保持。

2026-10-21最新补充：四天正常主线＋未完成时一次Day 5夏至补做、全图含院外一起恢复、料理/招待按已建议方向细化，均获用户明确确认。见[补做/物料方案](docs/plans/DEMO-COLOR-03_DETAIL_PROPOSAL.md)与[料理/招待流程](docs/plans/DEMO-COOK-HOST-01_DETAIL_PROPOSAL.md)；精确交互/参数/末日字幕仍分项proposed。旧“硬限四天/未齐也不进第五天/院外是否纳入待定”被本轮覆盖，六目标/收获才上色/仅睡觉保存/点击牲畜每次领1/三调料常驻灶台不占包保持。只设计/核验和原Draft PR #16更新，不编码/运行/构建/试玩/合并；main3e8636a、delivery-v4和旧档/证据保留，PR #11不改。

2026-10-21最新调味规则：用户明确将“基础调味料”替换为酱油、醋、盐三种，用量不限，并要求“统一用酱油这个名字”。凉拌藕片用醋；夏至面用酱油和醋；番茄炒蛋用盐。以上调味目录/配方/不限用量/名称方向approved_by_user，reviewer=本聊天用户，日期2026-10-21（日期精度）；不以本次确认批准其他建议数值或编码。 见[现行配方与建议](docs/plans/DEMO-COLOR-03_DETAIL_PROPOSAL.md)。原“基础调味料4份/每菜扣1/七种辅料采购”被替代；常驻灶台上的料理台、不占背包格亦已由用户明确确认；不单独买卖的入口处理仍建议，其余36格/产出/价格/末日流程继续待审。本轮只文档/核验和原Draft PR #16更新，不改游戏/旧档/旧交付，不运行/构建/合并。

2026-10-21本轮：用户确认田格成功收获才上色、局部/全院均仅睡觉保存；最新确认点击鸡/猪，每次领取1个鸡蛋/猪肉。新[经营与末日细化建议](docs/plans/DEMO-COLOR-03_DETAIL_PROPOSAL.md)供用户审阅：36格/堆叠、配给/六菜用量、产出时点/25%同种返种、最小价格表/供给及第四天睡觉不进第五天/字幕/读档流程，均proposed，reviewer/reviewed_at/approval_evidence=null，不倒填采纳。只更新设计/核验及原Draft PR #16，不编码/运行/构建/新试玩/合并；main3e8636a、delivery-v4、旧档/证据保持，PR #11不改。旧第一锄/播种永久添色由本轮收获触发覆盖，已确认方向不重复询问。

## 最新添色设计：双稿显露与六项目标（2026-10-21）

[DEMO-COLOR-03](docs/decisions/DEMO-COLOR-03.md)已确认：程序固定矩形从线稿显露原彩稿，存档级首次触发局部墨洇，外缘渐变衔接；六项目标全部完成后庭院剩余部分整体显露，喂鸡可选，先欣赏再字幕。相邻已上色区域无白缝，最终呈完整彩稿。[方案V4](docs/plans/DEMO-COLOR-01_IMPLEMENTATION_PLAN.md)的技术参数仍待审，本轮只文档/原Draft PR更新，未实现或合并，delivery-v4仍最新。

2026-10-21事件清单增补：用户确认农事局部＋首次收获＋首次做菜＋三次已定绽放的优先组合；荠菜/喂猪/莲藕小变化为后续候选。[方案V3.1](docs/plans/DEMO-COLOR-01_IMPLEMENTATION_PLAN.md)列明首次粒度、覆盖/墨洇、成功提交/中断和保存待细化项。本轮只更新文档和原Draft PR #16，无新玩法/包或合并。

## 最新设计：生活事件带动院落绽放（2026-10-21）

用户已确认[DEMO-COLOR-02](docs/decisions/DEMO-COLOR-02.md)：农事局部墨洇、首次莲子恢复荷塘、首次成功招待恢复树下、Day 4完成收尾小聚后院落整体绽放/黑白对照/字幕；Demo取消25/75数值门槛，村子/稻田/茶园只留远景。[方案V3](docs/plans/DEMO-COLOR-01_IMPLEMENTATION_PLAN.md)的具体参数/版本仍待审；本轮仅文档与原Draft PR #16更新，未编码/重打包/合并，最新可试玩仍delivery-v4。旧V2/V2.1计分表按历史理解。

2026-10-21视觉修订：用户指定颜色从真实动作落点向四周缓慢洇开，像墨入纸，不整块瞬切；已纳入[方案V2.1](docs/plans/DEMO-COLOR-01_IMPLEMENTATION_PLAN.md)及GDD，替代立即显色建议。具体参数仍待审，本轮仅文档/原Draft PR #16更新，无新实现/包/合并；旧V2记录按历史理解。

## 当前进展：院落已合并，添色方案V2待审（2026-10-21）

PR #18已普通合并main3e8636a，地图整体认可有效；最新游戏仍为下方delivery-v4。当前只对齐[菜地添色方案V2](docs/plans/DEMO-COLOR-01_IMPLEMENTATION_PLAN.md)并更新原Draft PR #16：当前院落6×6/36格、局部显色/首次活动去重、真实春菜淡彩前置与睡觉存储保护。具体贡献/表现/schema 2和新目录均待审，未编码/运行/重打包/合并。见[文档核验](docs/verification/DEMO-COLOR-01_MAP_ALIGNMENT_CHECKS.md)及[进度](PROJECT_PROGRESS.md)。下方旧未合并/待试玩/当前任务描述为历史快照，不重复索取已完成认可或合并批准。

## 当前可试玩：院落占位地图（2026-10-21）

最新空间修订：院子向南加深两格，屋前及田南侧各留两格通道；扩大树下小聚区并摆放临时桌椅/村民，桌东侧留出上菜口，花盆贴边。见[修订核验](docs/verification/DEMO-MAP-01_SPACE_REVISION.md)。

当前入口为scenes/demo/courtyard_graybox.tscn：1728×960可调院落、6×6菜地、两处门洞、院内荷塘、景观桥/可站码头及固定HUD跟随镜头，接回原韭菜/胡萝卜两日闭环。货郎/村民/灶台/猪鸡/荠菜与荷塘功能只占位，金币/体力仍“—”；夏作/六菜/招待/交易/添色尚未实现。

本机交付D:/farm/artifacts/DEMO-MAP-01-IMPL-20261021-01/delivery-v4，优先release/Launch-FarmStory.cmd；存档独立于旧两日包，默认D:/farm/userdata/demo-map-01。只在睡觉保存，Day 2未保存收获重启回到早晨。接口/隔离见[状态与输入](docs/development/DEMO-MAP-01_STATE_AND_INPUT.md)，真实验证/失败/限制见[实施核验](docs/verification/DEMO-MAP-01_IMPLEMENTATION_CHECKS.md)。新版地图已获用户“可以，我试玩后感觉不错”的整体试玩认可，见[认可记录](docs/verification/DEMO-MAP-01_OVERALL_CONFIRMATION.md)；逐项人工字段不补签。PR #18仍待技术评审/单独合并授权，未合并。以下文档准备/旧入口/开发起点为对应历史快照。

2026-10-21经营补充：[DEMO-HOST-01](docs/decisions/DEMO-HOST-01.md)确认院落招待赚饭钱、物料/动物饲料再投入及每日院门口货郎统一买卖窗口。普通小聚不再仅限Day 4；参数、可选升级具体规格和牲畜购买准入仍待审，本轮只有设计文档，游戏未改。

2026-10-21夏季内容：[新增决定](docs/decisions/DEMO-SUMMER-01.md)已确认黄瓜/番茄在夏至种植、有效浇水过一夜成熟/每格1份/收后重种；夏至面用面条、黄瓜、鸡蛋、库存补给豆芽和基础调味料，另增番茄炒蛋。当前设计共四作物/六菜，鸡蛋供应、各材料用量/补给与容量仍待审；本轮只更新文档与原Draft PR #17，实际游戏仍为两日春作。

2026-10-21布局V2：按用户参考图修订[原地图方案与占位图](docs/plans/DEMO-MAP-01_LAYOUT_PLAN.md)，原Draft PR #17继续待审。主屋居后、左侧树下小聚/竹床、右侧菜地/生活设施、院内荷塘、左上鸡圈预留，外河加小桥/码头；候选加深至1728×864约2.28屏。具体参数/鸡玩法仍待审，未改游戏或试玩；以下旧1.90屏/尺寸为V1快照。

## 当前状态补记（2026-10-21）

两日闭环及竹床修复已随PR #15合并main90dc87d，原整体试玩认可有效。当前仅准备[小院落占位布局方案](docs/plans/DEMO-MAP-01_LAYOUT_PLAN.md)/[布局图](docs/plans/DEMO-MAP-01_LAYOUT.svg)/[文档核验](docs/verification/DEMO-MAP-01_DOCUMENT_CHECKS.md)，约1～2屏与短动线为方向，具体1728×720/6×6等仍proposed，尚未修改游戏或进行实走。地图原型先于添色实施；[PR #16添色方案](https://github.com/wz901943-cmyk/farm-story/pull/16)仍Draft待审，本地图文档不依赖它、不合并。最新门禁见[进度](PROJECT_PROGRESS.md)，以下工程/试玩/待合并文字为历史快照。

以江南临河院落为舞台的 Godot Windows PC 乡村生活 Demo。通过种田、养猪、采集和做菜招待村民赚饭钱，再购买种子与补给，让黑白线稿逐渐恢复色彩；春分到夏至，共四游戏日，目标约 40 分钟。

> **当前唯一产品基线：[Demo V0.1](docs/gdd/DEMO_V0.1.md)。** 用户已明确“旧的不要了，以新的为准”；旧深度生活/奇幻战斗/大村多地图等方案已被取代，不是默认后续计划。历史文件与提交仅供追溯，见 [替代决定](docs/decisions/DEMO-BASELINE-01.md)。

## Demo 范围

- 同一张紧凑连续院落地图：房屋、院内竹床或躺椅休息点、春分韭菜/胡萝卜、夏至黄瓜/番茄共用菜地、一个猪圈、院内荷塘、烹饪区、出售点；荠菜就近采集。
- 4 日：春分两日、夏至两日；在院内休息点睡觉推进日期并保存，无需进屋。竹床/躺椅二选一，造型与位置待定。养猪做基础喂食/成长，猪肉可收集时显示提醒，走近点击猪即可收集，猪保留；不杀猪、不需要屠户。
- 共六菜：春饼、荠菜鲜肉馄饨、凉拌藕片、银耳莲子羹、夏至面、番茄炒蛋；缺少的非核心原料由初始库存或商贩提供，不强制一天一道。
- 做菜进入固定第一人称料理台，面前是菜板、食材与工具，用鼠标拖放、切配、组合和搅拌；六菜复用简化动作，操作宽容，无倒计时、评分或复杂火候。后续先做一道菜的小样验证手感。
- 乡村添色：首次锄地让本格3秒墨洇，后续播种/浇水/成熟/收获继续彩色状态反馈；首次做菜、招待和莲子采集分别恢复相应区域，六项目标全部完成后整张地图含院外一起恢复。不使用积分门槛；仅睡觉保存、读档不重播。当前只实现农事与CY-G01记录，其他事件/全院结尾仍后续。
- 院内日常招待：村民当季需求/材料/饭钱预览、自选接待、上菜后吃饭评价结算；无催单/差评/做不出扣钱。收入用于种子、调味料、必要食材补给和动物饲料，首餐材料须保障，直接出售保留补充收入。
- 货郎每日固定在院门口，走近点击打开简单买卖窗口；购买行图标/名称/价格/购买按钮，卖出和收购箱复用样式与结算。推车或挑担造型、价格/份数/货单另审；不新增集市地图。
- 灶台一次可选升级方向，基础灶台仍能制作六菜；牲畜购买待招待循环验证后细化。基础交互/背包、作物生长收获、采集、料理/招待/交易、简单养猪、任务/对话/日历、存读档、基础 UI/音频。

不做全 24 节气、大村多地图、额外作物/动物/食谱、完整丝绸生产、复杂钓鱼/人际关系、繁殖/疾病或全量色域；其他旧玩法同样不自动回到计划。

## 历史两日工程和授权快照

PR #12、#13、#14已按用户对应授权合并，当前开发起点main `e786a49c32950b95f37161b177bd1deb1687a09a`。用户已认可原P0基础操作，并明确“我审阅过了，确认进入开发”；本次独立分支 `feat/demo-loop-01` 实现首个两日闭环，**尚未实现完整四日Demo**。

当前入口 `scenes/demo/daily_loop.tscn`：选择A/B存档新游戏，第一天开垦并种韭菜/胡萝卜、浇水，走近院内占位竹床确认睡觉并保存，第二天成熟、左键收获入包；满包保留作物。仅睡觉保存，第二天收获后退出再继续会回到当天早晨。Day 2再休息显示本阶段结束，不进入夏至。原P0场景与测试种子保留用于历史复现。

具体规则见 [已确认方案](docs/plans/DEMO-LOOP-01_IMPLEMENTATION_PLAN.md)，实际接口/版本/保存见 [状态与存档说明](docs/development/DEMO-LOOP-01_STATE_AND_SAVE.md)，检查与试玩说明见 [实现核验](docs/verification/DEMO-LOOP-01_IMPLEMENTATION_CHECKS.md)。本轮实现待审PR不自动合并，新切片人工试玩仍pending；未开始添色/猪/料理/四日整合。PR #11旧提案不合并。

沿用现有 Godot 4.7.2 标准版＋GDScript＋Compatibility。发行方向的相容决定见 [PLAT-01](docs/decisions/PLAT-01.md)；当前 Windows 本地 Demo 不要求 Steam 集成。

## 当前文档入口

- [Demo V0.1：权威设计、六菜与四日流程、未来验收](docs/gdd/DEMO_V0.1.md)
- [DEMO-BASELINE-01：替代与保留清单](docs/decisions/DEMO-BASELINE-01.md)
- [当前项目进度与停止点](PROJECT_PROGRESS.md)
- [一天经营闭环已确认方案](docs/plans/DEMO-LOOP-01_IMPLEMENTATION_PLAN.md) / [实现与验证](docs/verification/DEMO-LOOP-01_IMPLEMENTATION_CHECKS.md) / [原方案文档核验](docs/verification/DEMO-LOOP-01_DOCUMENT_CHECKS.md)
- [制作顺序：未授权实施的里程碑建议](docs/plans/DEMO_V0.1_ROADMAP.md)
- [架构衔接与待评审参数](docs/development/DEMO_V0.1_ARCHITECTURE.md)
- [本次文档任务](docs/plans/DEMO-BASELINE-01_DOCUMENT_UPDATE.md) / [真实核验](docs/verification/DEMO-BASELINE-01_DOCUMENT_CHECKS.md)
- [决策登记](docs/registers/DECISION_REGISTER.md) / [未决问题](docs/registers/OPEN_QUESTIONS.md)
- [执行约定](AGENTS.md) / [适用 ADR](docs/decisions/) / [素材许可](docs/assets/ASSET_LICENSE_REGISTER.md)

## 历史材料入口

[GDD V0.7.1（已取代）](docs/gdd/GDD_V0.7.1.md)、[P0 V1.0（历史操作原型）](docs/prototype/P0_V1.0.md)、[旧工程准备方案](docs/plans/P1-01_ENGINEERING_PREPARATION.md)、[历史环境与复现](docs/development/ENVIRONMENT.md)、[P1-09 验证/P0映射](docs/verification/P1-09_HUD_INTEGRATION_CHECKS.md) 保留历史事实，不能作为新 Demo 的当前产品范围或测试结论。

下文只说明现有历史原型如何操作；没有生长、收获、存档或新 Demo 体验。所有历史“当前/本轮/合并前”文字按对应时间理解，最新状态以上文和 PROJECT_PROGRESS 为准。

## 试玩移动原型

Godot 4.7.2 标准版导入 project.godot 后运行主场景。WASD 移动，按住 Shift 奔跑；青绿色角色与黄色障碍、房间边界碰撞。原型暂用行走 180、奔跑 300 像素/秒，脚底圆形碰撞半径 10 像素。构建包解压后保持 exe/pck 同目录，通过 FarmStory.exe 启动；游戏中没有存档。

## P1-04 历史试玩方法

主入口已改为选格原型，沿用 WASD/Shift。绿色框表示近距可选、红框表示超距、灰框表示障碍占用；左键确认后显示金色边框及坐标。48×48 像素格、脚底到格中心距离 ≤96 像素为本次可调试玩设置。超距需自行靠近，鼠标确认不执行农业操作。构建包解压后保持 exe/pck 同目录，运行 FarmStory.exe。

## P1-06 历史试玩方法

启动时未选中；数字键 1–6 或左键点击底部槽位切换，金框为当前槽位，左侧显示当前物品及数量。初始锄头/水壶各 1、测试种子 10，其余空；六槽与上限仅本次可调试玩值。WASD/Shift 与近距左键确认目标继续有效。当前选择不执行工具或农业，不扣除物品。

## P1-07 历史试玩方法

Godot 导入后运行 farming.tscn 主入口，或解压本次 Windows 包并保持 exe/pck 同目录，运行 FarmStory.exe。WASD/Shift 移动；启动未选择工具，数字键1选锄头后左键近处非障碍格开垦，3选测试种子播种，2选水壶浇水，也可点击底部槽位。

每格成功播种扣1粒，重复/非法操作不扣；允许先浇后种。棕色沟纹是耕地，黄色小粒是种子，深色加蓝点是湿润，三者可同时存在。每次左键按下操作一次，按住不连发。六槽与初始种子10、48像素格/96像素距离等仅临时试玩值。不扣体力/水量，无生长/收获/存档，重启恢复初始内容。

- [P1-06 快捷栏任务](docs/plans/P1-06_TOOL_HOTBAR.md) / [验证](docs/verification/P1-06_TOOL_HOTBAR_CHECKS.md)
- [P1-07 农业任务](docs/plans/P1-07_FARMING.md) / [验证](docs/verification/P1-07_FARMING_CHECKS.md)

## P1-08 历史试玩方法

运行新pickup.tscn主入口，或解压本次Windows包，保持exe/pck同目录后运行FarmStory.exe。移动、手动选工具、近距左键农业继续有效；靠近紫色种子包，按E拾取最近的一整堆，按住不连发。顶部显示目标数量/距离与成功或空间不足反馈，底部直接显示共享库存。

本次三堆为5、380、5粒测试种子。初始未先播种时，按此顺序拾取前两堆后，种子共395（99/99/99/98），余1空位无法整堆装入最后5粒，物品会留地；播种4格腾出空间后再按E可成功拾取，四堆均99。380仅为跨槽/背包满测试量。鼠标仍用于农业，地面包不碰撞，不做丢弃、拖放、生长/收获或存档，重启恢复初始内容。

- [P1-08 拾取任务](docs/plans/P1-08_PICKUP.md) / [验证](docs/verification/P1-08_PICKUP_CHECKS.md)

## P1-09 当前试玩方法

运行hud.tscn主入口，或解压本次Windows包并保持exe/pck同目录，运行FarmStory.exe。WASD移动、Shift奔跑，数字键1–6/点击切槽；1锄头开垦、3种子播种、2水壶浇水，左键近距使用；E拾取附近最近整堆。绿色/红色/灰色表示近距可选/超距/障碍，农业与拾取各有一行状态反馈。

右上日期、金币、体力的“—”表示尚未启用，不代表可花费资源或时间进度。底部显示当前库存与选中槽位；三堆5/380/5粒及背包满重试步骤沿用上一节。没有新增操作规则、生长、收获或存档，重启恢复原始测试内容。

- [P1-09 HUD任务](docs/plans/P1-09_HUD_INTEGRATION.md) / [验证及P0 AT-01～AT-07映射](docs/verification/P1-09_HUD_INTEGRATION_CHECKS.md)

## PR #10 技术评审与单独合并授权（2026-10-20）

用户在本聊天明确表示：“好，那你审核完就合并吧”。本轮据此只授权技术审核无阻塞后合并PR #10，合并后停止。该原话没有声明已试玩，不记录P1-09试玩认可，不代签AT-01～AT-07或P0整体验收；相关人工reviewer、reviewed_at、approval_evidence继续为null。

以最终expected_head_sha锁定受审HEAD、普通Merge Commit执行，仅PR #10；合并前后复核main、HEAD/base、文件范围及完整树。不预写合并成功；实际状态见[PR #10](https://github.com/wz901943-cmyk/farm-story/pull/10)，收据位于仓库外D:/farm/artifacts/PR10-review-20261020-01。合并后停止；P0整体人工验收仍pending，不启动乡村添色、生长/收获、WorldState/存档、Steam、CI或其他任务。


## 附：原PR #16方案准备快照（V1，历史留存）

以下仅保留原文档分支的准备记录，旧几何/目录假设、四菜目录及当时“当前”状态均按历史理解；当前以本文件顶部和V2为准。

## 当前状态补记（2026-10-21）

PR #15已普通合并至main `90dc87d`，两日种植/收获/竹床睡觉存读档及边角修复已合入，原两日整体试玩认可有效。当前独立文档分支`docs/demo-color-01-plan`仅准备[菜地局部添色最小方案](docs/plans/DEMO-COLOR-01_IMPLEMENTATION_PLAN.md)和[文档核验](docs/verification/DEMO-COLOR-01_DOCUMENT_CHECKS.md)，待审建议尚未获编码或合并授权；不改游戏或已有存档。自然两日暂不触发需春日料理的淡彩阶段，完整四日Demo仍未交付。最新门禁见[项目进度](PROJECT_PROGRESS.md)；下方此前“待审/未合并/试玩pending”的工程状态为历史快照，不重复索取原认可或PR #15合并授权。


</details>

</details>

</details>

</details>
