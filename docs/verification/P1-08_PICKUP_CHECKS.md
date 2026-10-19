# P1-08｜地面拾取与堆叠验证

日期：2026-10-19；基线main 114760758774690c260155f4eeff7eaa05ed931a；分支feat/p1-08-pickup。用户授权本项并确认临时规则，见 [任务](../plans/P1-08_PICKUP.md)。证据位于新目录D:/farm/artifacts/P1-08-20261019-01，未覆盖历史输出；最终交付来自build3，前两轮保留。

沿用Godot 4.7.2.stable.official.ed1daf0bf标准版/GDScript/Compatibility与Windows x86_64模板，无新增依赖；复现命令见 [环境](../development/ENVIRONMENT.md) P1-08节。

| 检查 | 实际结果 | 证据 |
|---|---|---|
| 资源导入/主入口 | PASS；退出0，无ERROR/SCRIPT ERROR | logs/import_final_3.log、main_headless_3.log |
| 拾取模型/场景 | PASS：38/25项，失败0 | logs/pickup_model_3.log、pickup_scene_3.log |
| 旧模型/快捷栏/农业模型/农业场景/选格/移动 | PASS：58/49/53/30/38/35项，失败0 | logs/*_regression_3.log |
| Debug/Release导出 | PASS；最终build3分别导出，退出0 | logs/export_debug_3.log、export_release_3.log |
| 两PCK六类契约 | PASS：每包模型58/快捷栏49/农田模型53/农业场景30/拾取模型38/拾取场景25项 | logs/pack3_*_*.log、pack_checks_3.json；同版本编辑器运行包外入口 |
| 包内资源隔离 | PASS：各47个生产资源，全部后端/场景脚本显式依赖完整，无tests/docs/bootstrap | logs/pack3_*_contents.log |
| 独立程序原生键鼠/缩放 | PASS：每种72项，共144项 | window_checks_p108r3.json、*_pickup_trace_p108r3.json |
| 启动/重启/关闭 | PASS：每种三次，共6次退出0；响应/Compatibility，无ERROR/SCRIPT ERROR；第三次重启恢复三堆种子和未选择状态 | logs/*_window_*_p108r3.log；对应JSON与重启截图 |
| 助手图像复核 | PASS：四图；初始地面/未选择；首次库存15；缩放后99/99/99/98且5粒留地/空间不足；重试后四堆99且种子/水同存；提示无裁切、不占地图 | screenshots/debug_initial_1_p108r3.png、debug_pickup_first_p108r3.png、debug_pickup_full_p108r3.png、debug_pickup_retry_p108r3.png |
| 包/保护审计 | PASS：两个ZIP各五文件，54项受测输入/12项交付物哈希关联；532份历史证据和7份TXT不变 | artifact_manifest.json、evidence_audit_*.json |
| 本次用户体验验收 | pending；reviewer=null、reviewed_at=null、approval_evidence=null | 不沿用P1-07总体认可 |
| 新PR合并授权 | pending | 仅本轮待审PR，PR #8授权不延伸 |
| CI/其他硬件/正式性能 | NOT_RUN；未配置/未执行 | 不记作CI PASS |

## 覆盖与证据边界

38项模型检查覆盖配置/数量/位置/定义错误、唯一ID、已拾取ID不复用、地图隔离、最近/等距离稳定顺序、精确96边界/稍超距/欧氏距离、读取副本、防重复、跨槽补堆、数量守恒、空间不足两侧不变、通知前同时提交和重入拒绝、外部库存批处理拒绝与重试。通知批处理不是通用回滚或任意外部写入隔离。

25项实际主场景检查经正常Viewport输入，覆盖E按下/释放/echo/组合键、文本焦点优先、热点提示、按住移动不连续拾取、槽位选择保持、全栏数量同步、395库存时5粒整堆失败、真实播种4格腾空间再拾取至396且土地不变、Canvas变换下世界距离一致和重新创建场景无存档。

独立程序每种72项由既有快捷栏/选格/农业/缩放56项和新增拾取16项组成。真实原生键鼠验证远距拒绝、最近一堆移除/数量图像变化、按住并移动不连拾、下一次按下可拾取、空槽填入、背包满/重复失败留地、鼠标不拾取、缩放后仍拒绝、实际播种腾空间后重试/不复制，以及浇水保留种子。具体15、99/99/99/98、四堆99由截图复核；像素差异不是OCR或精确数量守恒的独立证明，精确数量另由模型/场景测试证明。

各PCK六类契约由同版本编辑器加载生产PCK、运行包外测试，标准独立模板不支持--script入口覆盖，本次未使用该无效方式。独立exe另以实际输入验证生产接入；测试/文档不随包交付。ZIP仅含exe、pck、引擎LICENSE/COPYRIGHT和README五文件。只有build3进入ZIP，初始与build2不交付。

## 失败、修正与保留

首轮原生移动检测在冲刺经过地面包时只识别到65个角色像素，低于100阈值；window_checks_p108.json记FAIL。用保留初始Debug在同位置专门诊断，overlap_diagnostic.json及initial_player_pile_overlap_occlusion.png显示包盖住身体、仅48个身体像素。修正新Pickups节点z_index=-1，地面包在角色下方；随后移动原生检测通过。未修改原角色或农业代码。

第二轮build2的移动/农业56项通过，但拾取中的“鼠标点击不拾取”颜色断言失败。失败截图显示5粒仍留地、库存99/99/99/98、农业提示先开垦；地图绿色/金色高亮叠加改变了地面包颜色。修正原生测量在识色前将鼠标移到页眉，去除高亮颜色干扰；不把该测试断言当作拾取数量丢失，也不改动拾取业务代码。window_checks_p108r2.json、trace和失败截图保留。

另将新增状态提示移入原有140像素页眉，避免占用地图/角色活动区域，最终build3完整重跑适用逻辑/双PCK和双独立窗口验证通过。没有覆盖前两轮exe/pck、日志、截图或失败状态。历史P1-04未确证根因、P1-05旧包/入口失败、P1-06/07首轮错误继续保留，不改写为本次修复。

## 范围与停止点

24项文件变更：13项原文件受控修改、11项新增；其余66项基线文件原字节不变。全部旧生产模型/移动/选格/农业/快捷栏原字节不变，旧农业场景测试仅参数化主入口期待值，其余旧测试不改。完整90文件树、54项受测输入、12项交付物、两个ZIP、所有文档相对链接及最终远端HEAD/范围另由审计/提交收据核对。

[PR #9](https://github.com/wz901943-cmyk/farm-story/pull/9)已提交且未合并，本轮停止。24项变更、90文件树和155个相对链接已核对，最终提交与远端树收据保存在本任务仓库外证据目录。本次用户体验与新PR合并授权pending，不自动合并、不开始HUD后续任务、生长、收获或存档。
