# DEMO-MAP-01｜占位院落实施与技术核验

2026-10-21最新修订为院子加深/两格通道/扩大小聚区，最新包delivery-v4，见[空间修订核验](DEMO-MAP-01_SPACE_REVISION.md)与space-revision/manifest.json。下文初版测试与EOF绑定仅对应原包，不计作本次重新执行。


2026-10-21追加田地动线修订已完成针对性核验，最新试玩包为delivery-v3；见[修订核验](DEMO-MAP-01_LANE_REVISION.md)与lane-revision/manifest.json。下文build-02/delivery-v2/源码绑定及失败记录保留为初版历史，不表示修订包重跑了所有历史检查。


- 日期：2026-10-21（Asia/Shanghai）；基线main863bf543157ee003ff26b31f8f791dc839f291cb，分支feat/demo-map-01。
- 用户在已说明地图/碰撞镜头/原两日闭环/Windows包与待审PR范围后明确“进行下一步吧”。按[当前布局](../plans/DEMO-MAP-01_LAYOUT_PLAN.md)作为可调实现起点，不倒填永久参数冻结或逐项人工审阅。PR #17已单独授权合并，本实现PR未获合并批准。
- 全部新产物在D:/farm/artifacts/DEMO-MAP-01-IMPL-20261021-01；辅助在D:/farm/work，同轮helpers目录保留来源。实际接口见[状态与输入](../development/DEMO-MAP-01_STATE_AND_INPUT.md)。

## 最终范围

新院落主场景及统一几何/碰撞、受HUD遮罩的跟随镜头和屏幕指针变换，接回原韭菜/胡萝卜两日农事、床确认睡觉/保存/读取。使用独立规则demo_map_01及D盘独立目录，保护旧规则档；保留原场景和默认规则行为。所有经营/采集/动物设施仅占位，不做夏作、料理/招待/交易、添色或完整四日。设计SVG和旧文档证据/旧交付/原用户档保护。

## 真实执行

| 层次 | 实际结果与证据 |
|---|---|
| 导入/资源 | import-02 PASS；build-02主入口启动与Debug/Release导出PASS；新脚本使用Godot生成的稳定uid。docs/.gdignore排除设计资源 |
| 新地图模型 | model-05：89项PASS，含规则/几何、农田边界、成长/收获、读档站位、异规则主档/备份拒绝覆盖、损坏档显式恢复/原件保留及写盘/不明确结果；日志无ERROR/SCRIPT ERROR |
| 实际场景路由 | scene-03：58项PASS，包含185个边界采样的物理/恢复一致性、13处接近点的角色连续物理行走、门洞/码头/栏杆、镜头边缘及1280×720/960×540/1600×900的真实Viewport鼠标选格、床角/弹窗/故障/读取与设施只占位 |
| 原行为回归 | regression-01：原两日70项模型＋28项界面、竹床76项、原九组351项均PASS。共用控制器/世界默认参数仍旧规则，不把重叠断言当独立玩法实验 |
| 包内容与原生启动 | build-02/pack-final-checks.json：Debug/Release原生模板无观察器主入口启动、同版本引擎枚举实际PCK均PASS；包含新旧场景及所需脚本/资源，排除docs/tests/外部观察器 |
| PCK图形与路线 | native-06：最终build-02两次真实窗口、8项PASS，相同版本GUI引擎加载实际PCK与外部只读观察器，实测正常步行/码头/水域；不混称为未修改EXE运行 |
| 独立EXE图形 | exe-native-02：最终build-02无脚本/观察器的Debug/Release独立EXE各3次、共6次真实窗口/正常关闭，30项PASS；含真实键鼠播种/床角取消确认/收获/960×540缩放/重启回早晨/坏档显式备份恢复与损坏原件保留。只看屏幕像素和实际隔离存档，不注入或遥置游戏状态 |
| 交付/保护/文档 | delivery-v2两目录/两ZIP共14项交付摘要/ZIP一致性PASS；95项源码字节一致，场景末尾空行规范有单独源码/重导出等价核验；两个D盘启动器独立运行PASS。125项范围外版本文件及12个旧档/交付/历史证据目录原文件不变；56份Markdown中362个相对链接有效，完整Demo GDD正文保留，git diff --check通过。详见artifact_manifest_v3.json、launcher-checks/result.json与document_checks.json |

场景远端参考折线角色连续物理行走为776个60Hz物理步、12.933模拟秒；不把模拟秒写成真实墙钟时间。最终build-02真实PCK窗口正常步行墙钟测得Debug13.594秒/Release13.360秒，含各段暂停和纠偏，均低于约20秒参考。旧build-01测得13.407/13.532秒另保留。路线为方案已列折线，不是最短路径证明，实测是在本机AMD Radeon 780M/Compatibility环境，不推广为最低硬件性能结论。

## 失败轮次与修正

1. model-01两项角落测试失败：辅助用非法select_slot(-1)尝试清选择，实际保留旧工具；改为两个独立新世界检验初始未选择与工具使用，未改业务规则绕过。
2. scene-01一项HUD布置前提失败：床投影y=120仍在世界区；改用合法站位使投影确实在Header下，并增加消息保持断言，验证_input阶段拒绝UI下的床命中。
3. build-01第一次包枚举辅助脚本缺少main_ok显式bool类型而解析失败；修正辅助后pack-02四项通过，未改导出内容来隐藏依赖缺失。
4. native-01未能激活自身窗口；native-02导出模板不执行外部--script，未得到观察数据；native-03未取得console包装器PID的窗口。改用GUI引擎加载实际PCK和只读观察器，native-04四次图形运行28项通过；独立EXE另做exe-native-01四次、24项检查，不把观察器结果冒充原生EXE。
5. 扩展坏档恢复检查后model-04虽然89项业务断言均通过，但JSON.parse_string对坏JSON打印ERROR，整轮仍判FAIL；改为JSON实例显式检查parse返回值，model-05与scene-03通过且日志干净。build-01/delivery只保留作修正前对照，最终使用重新导出的build-02及delivery-v2，不覆盖旧产物。
6. native-05在床角到达辅助中停止：视觉/观察轮询允许的y偏差使目标落在实体角附近，且小位移制动阈值大于完成阈值，辅助无法走到目标。修正辅助短按死区、使用留有余量的近角路径；不改真实碰撞放行。最终独立EXE六次完整操作通过，native-06仅补测最终包远端路线/码头；精确圆角站位仍由场景测试与原76项床回归覆盖，不把该辅助失败改记通过。
7. 提交时对新增场景的暂存检查发现末尾额外空行，之前未跟踪文件未被工作区diff检查涵盖；清理仅该尾部空行并补充提交。scene_eof_normalization.json记录前后SHA与等价条件，build-03实际主入口/Debug/Release重导出通过；与build-02的PCK逐文件比对仅courtyard编译场景字节不同，场景所有节点/属性相同，其他资源完全一致。delivery-v2保留实际完成六次EXE验证的build-02原字节；artifact_manifest_v3保留规范前摘要和绑定依据，不把build-03称为重跑过原生操作。

全部失败日志保留，不删失败轮次或将故障轮次称作通过；旧测试包不作为最终用户交付。

## 用户体验与未执行

MAP-AT-01～09由对应技术证据覆盖，不替代用户手感/布局验收；MAP-AT-10仍pending。新地图人工reviewer/reviewed_at/approval_evidence均null，旧两日认可不转记为本地图通过。

最低硬件/多Windows版本/性能长期稳定性、全四日约40分钟、夏作/料理/招待/货郎交易/养殖采集/添色/正式音画/Steam/CI均NOT_RUN或未实现；仓库未配置CI，不称CI通过。本地图不新增真实时钟或日内倒计时。

交付可试玩包与待审实现PR后停止；本轮不合并，不启动PR #16添色或其他系统，也不修改旧PR #11。最终提交/远端PR状态见实际submission.json；本文件不是合并收据。
