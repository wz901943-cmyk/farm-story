# P1-09｜HUD与P0完整操作验证

## 当前补记：基础操作整体认可（2026-10-20）

用户针对“移动、工具切换、开垦/播种/浇水、拾取和背包是否整体认可”的选段明确回复“我认可这个，下一步是什么”。据此记录P1-09/P0现有基础操作整体认可：reviewer=本聊天用户，reviewed_at=2026-10-20（日期精度），approval_evidence=该回复及选段，详见 [P0-ACCEPT-01](P0-ACCEPT-01_OVERALL_CONFIRMATION.md)。不从此推导逐项键鼠/缩放/设备结论或新Demo已完成；AT-01～07人工列维持未逐项确认，游戏测试/构建本轮未重跑。

下文为P1-09实施、技术复核及原人工pending快照，历史正文保留；PR #10及PR #12均已实际合并，当前整体认可已由上述新回复确认。旧pending不再否定这项整体认可，也不重复要求同一确认。

## 历史技术验证与证据边界

日期：2026-10-19；基线main f7b7867b6cf38b5218da22db918c45fbba06c73d；分支feat/p1-09-hud-integration。用户“开始下一项吧”授权本轮，见 [任务](../plans/P1-09_HUD_INTEGRATION.md)。证据为仓库外D:/farm/artifacts/P1-09-20261019-01新目录，未覆盖历史输出。

沿用Godot 4.7.2.stable.official.ed1daf0bf标准版/GDScript/Compatibility与Windows x86_64模板，无新增依赖。命令见 [环境](../development/ENVIRONMENT.md) P1-09节。以下均为本轮实际执行；原阶段认可不替代当前用户体验。

| 检查 | 实际结果 | 证据 |
|---|---|---|
| 导入/主入口 | PASS；退出0，无ERROR/SCRIPT ERROR | logs/import_final.log、main_headless.log |
| 旧业务回归 | PASS：物品58/快捷栏49/农业模型53/农业场景30/拾取模型38/拾取场景25/选格38/移动35项，失败0 | logs/*_regression.log、pickup_model.log、pickup_scene.log |
| 新HUD实际流程 | PASS：复用同一25项规则在hud.tscn执行，失败0；不是新增25项规则 | logs/hud_flow.log，参数--scene/--expected-main；正常Viewport输入 |
| 双构建导出 | PASS；Debug/Release分别导出，退出0 | logs/export_debug.log、export_release.log |
| 双PCK契约 | PASS：各原物品58/快捷栏49/农业模型53/农业场景30/拾取模型38/拾取场景25，以及实际HUD同一25项流程 | logs/pack_*_*.log、pack_checks.json；同版本编辑器运行包外入口 |
| PCK隔离/依赖 | PASS：每包49个生产资源，含新HUD继承场景及全部后端，无tests/docs/bootstrap | logs/pack_*_contents.log |
| 独立程序键鼠/缩放 | PASS：每种72项，共144项 | window_checks_p109.json；从新HUD主入口实际操作 |
| 启动/重启/关闭 | PASS：每种三次共6次退出0，窗口响应/Compatibility，无ERROR/SCRIPT ERROR；重启未选择、三堆恢复 | logs/*_window_*_p109.log及对应JSON |
| 助手图像复核 | PASS：四图；中文/四行提示无裁切，140像素页眉不遮挡地图；角落操作前后均为“—”；播种9/背包满99/99/99/98/重试四堆99与组合土地显示一致 | screenshots/debug_initial_1_p109.png、debug_farm_planted_p109.png、debug_pickup_full_p109.png、debug_pickup_retry_p109.png |
| 产物/保护审计 | PASS：双ZIP各5文件、55项受测输入、12项交付物匹配；776份历史证据及7份TXT不变 | artifact_manifest.json、evidence_audit_*.json |
| 本轮用户体验 | pending；reviewer=null、reviewed_at=null、approval_evidence=null | 不沿用P1-08总体认可 |
| 本PR合并/P0整体人工验收 | pending / pending | 两者不由技术通过自动批准 |
| CI/其他硬件/正式性能 | NOT_RUN；未配置/未执行 | 不计CI PASS |

## P0 AT-01～AT-07证据映射

| P0验收项 | 本轮技术证据与具体边界 | 本轮人工确认 |
|---|---|---|
| AT-01 移动/奔跑/对角/碰撞 | PASS：35项引擎物理检查运行原继承基场景、60物理帧率；独立新HUD入口另以真实WASD/Shift检查移动。本轮不宣称所有碰撞契约都在独立模板逐项重跑，30/120帧历史结果不计当前执行 | pending |
| AT-02 目标格/越界/超距 | PASS：38项旧选格测试及新HUD独立程序绿/红/灰框、非法点击不变、靠近/退后/缩放检查 | pending |
| AT-03 手动工具与近距使用 | PASS：49项快捷栏场景输入、实际HUD25项流程、独立1–6/鼠标切槽和工具使用；空槽/耗尽不自动切换 | pending |
| AT-04 开垦/播种扣种/浇水保留属性 | PASS：农田模型53/场景30项，独立农业点击和按住不连发；新HUD真实流程含播种腾空间，独立窗口含先浇后种/浇水保留种子 | pending |
| AT-05 拾取/堆叠/满/重复/同步 | PASS：拾取模型38/场景25项、新HUD复用25项、每种独立程序16项拾取流程；395库存拒绝5粒，播种4格后重试至396 | pending |
| AT-06 UI隔离/重复无复制 | PASS：原快捷栏/农业测试用UI覆盖合法地图目标检查按钮/空白隔离，文本输入优先；新HUD同一25项和原生重复/按住/释放检查。新增静态Label在原页眉内消费鼠标，不添加输入业务 | pending |
| AT-07 Windows显示/交互及四层证据 | 技术层PASS：当前Debug/Release实际窗口、144项键鼠/缩放、6次关闭、四图助手复核与占位显示；用户体验这一层仍pending。正式兼容硬件/性能和CI未做 | pending |

本表整理P0已实现范围的技术证据，不是P0最终验收决定。历史P1-03/04/06/07/08的用户总体认可各自保留，不能自动升级为这七项或P0整体人工签署。

## 证据边界与保留

本轮没有新增玩法、数值、业务状态或生产脚本。旧pickup_scene_test只参数化期待入口及实际实例化场景，原25项断言规则保留；在旧拾取场景和新HUD执行同一流程分别记录，不按50个独立规则计数。物品/农业/拾取模型与其他测试原字节不变。

各PCK契约由同版本编辑器加载生产PCK、包外测试入口执行，测试/文档不随包交付；标准模板禁用--script覆盖，本轮未使用该无效方式。独立exe从真实主入口另做键鼠和窗口验证。精确库存/土地守恒由模型/场景断言支持，原生数量图像变化和截图不冒充OCR或全部模板契约证明。

本轮实际运行未观察到失败；历史P1-04未确证根因、P1-05旧包/入口、P1-06/07首轮错误、P1-08层级遮挡/颜色测量失败按776份基线证据保护，不改写为本轮修复。原始TXT和GDD/P0不变。没有新字体/素材/依赖，沿用程序样式和引擎字体，ZIP仅exe/pck、引擎LICENSE/COPYRIGHT与README五文件。

## 范围与停止点

15项文件变更：12项既有文件受控修改、3项新增；其余78项基线文件原字节不变，完整树93文件。55项受测输入、12项交付物与两个ZIP由哈希关联当前源码，所有相对文档链接及最终远端HEAD/文件树另由审计和提交收据核对。

[PR #10](https://github.com/wz901943-cmyk/farm-story/pull/10)已提交且未合并，本轮停止。15项变更、93文件树和173个相对链接核对通过，最终HEAD/远端树收据保存在本任务仓库外证据目录。本次体验、新PR合并和P0整体人工验收均pending。不启动P0后的经营循环、生长/收获/存档或其他开发。

## PR #10 技术评审与单独合并授权（2026-10-20）

用户在本聊天明确表示：“好，那你审核完就合并吧”。本轮据此只授权技术审核无阻塞后合并PR #10，合并后停止。该原话没有声明已试玩，不记录P1-09试玩认可，不代签AT-01～AT-07或P0整体验收；相关人工reviewer、reviewed_at、approval_evidence继续为null。

技术评审PASS，未发现本任务范围内的技术合并阻塞。复核15项变更、55项受测输入、12项交付物、两个ZIP、78项范围外基线文件、776份历史证据及7份原始TXT；哈希和文档相对链接检查通过。本轮重新运行物品58/快捷栏49/农田模型53/农业场景30/拾取模型38/旧拾取场景25/选格38/移动35项，均PASS、退出0；另在实际hud.tscn复用同一25项流程通过，不计为新增独立规则。

本轮未重新导入、导出Windows构建或执行原生窗口键鼠测试；历史双PCK契约、144项原生输入及6次正常关闭按产物哈希关联2026-10-19证据，另复核初始与拾取重试两张历史截图。CI未配置，远端checks/statuses为0项，不记作CI PASS。原失败记录和限制保持。

以最终expected_head_sha锁定受审HEAD、普通Merge Commit执行，仅PR #10；合并前后复核main、HEAD/base、文件范围及完整树。不预写合并成功；实际状态见[PR #10](https://github.com/wz901943-cmyk/farm-story/pull/10)，收据位于仓库外D:/farm/artifacts/PR10-review-20261020-01。合并后停止；P0整体人工验收仍pending，不启动乡村添色、生长/收获、WorldState/存档、Steam、CI或其他任务。
