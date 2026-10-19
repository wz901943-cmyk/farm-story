# P1-07｜农业原型验证

日期：2026-10-19；基线 main 55c54354c5190ab91498e5d7a868f2dc24f058b2；分支 feat/p1-07-farming。用户已授权本项并另行确认临时规则，见 [任务](../plans/P1-07_FARMING.md)。证据位于仓库外新目录 D:/farm/artifacts/P1-07-20261019-01，未覆盖历史输出。

环境沿用 Godot 4.7.2.stable.official.ed1daf0bf 标准版/GDScript/Compatibility 与 Windows x86_64 模板，无新增依赖。命令见 [环境](../development/ENVIRONMENT.md) 的 P1-07 节及仓库外运行收据。

| 检查 | 实际结果 | 证据 |
|---|---|---|
| 资源导入/主入口 | PASS；退出0，无 ERROR/SCRIPT ERROR | logs/import_1.log、main_headless.log |
| 农田与库存模型 | PASS：53项，失败0 | logs/farm_model_test_2.log |
| 实际农业场景输入 | PASS：30项，失败0 | logs/farming_scene_test_1.log |
| 原模型/快捷栏/选格/移动回归 | PASS：58 / 49 / 38 / 35项，失败0 | logs/*_regression.log |
| Debug/Release导出 | PASS；分别独立导出，退出0 | logs/export_debug.log、export_release.log |
| 两PCK契约 | PASS：每包模型58、快捷栏49、农田模型53、农业场景30项 | logs/pack_*_*.log、pack_checks.json；运行器是同版本编辑器，不是模板逐项执行 |
| PCK资源隔离 | PASS：各41个生产资源，含农田模型/适配器/绘制/场景及库存依赖，无tests/docs/bootstrap | pack_*_contents.log |
| 独立程序实际键鼠/缩放 | PASS：各56项，共112项，所有断言通过 | window_checks_p107.json、*_farm_trace_p107.json |
| 窗口与重启 | PASS：两构建各两次，共4次正常关闭退出0；均响应、Compatibility，无ERROR/SCRIPT ERROR；重启未选中且无旧地块 | logs/*_window_*_p107.log；对应JSON |
| 助手图像复核 | PASS：三图，中文/提示无裁切，初始未选中；播种后种子9且槽位与摘要一致；缩放后种子6、湿润/种子共同显示 | screenshots/debug_initial_1_p107.png、release_farm_planted_p107.png、release_farm_resized_p107.png |
| 产物/保护审计 | PASS：两个ZIP各5文件、12项产物、45项受测输入哈希；423份历史证据/产物与7份TXT不变 | artifact_manifest.json、evidence_audit_*.json |
| 本次用户体验验收 | pending；reviewer=null，reviewed_at=null，approval_evidence=null | 用户仅确认规则，未试玩本次结果；不沿用P1-06认可 |
| 新PR合并授权 | pending | PR #7 授权不延伸到本次 |
| CI/其他硬件/正式性能 | NOT_RUN；未配置/未执行 | 不算CI PASS |

## 业务覆盖与证据边界

53项模型检查覆盖库存通知批处理（未配置/未配对/嵌套拒绝、合并通知、失败无事件）、地图注册校验/隔离/变换、输入快照不可变、边界/障碍/距离/非法坐标、无工具/空槽/不支持物品、重复拒绝、数量守恒、先浇后种/后浇保留组合属性、外部库存批处理中拒绝、耗尽无自动换槽。播种的库存与土地观察者均读取到已完成的数量和土地，通知期间农田重入被拒绝。批处理只暂缓通知，不提供通用回滚。

30项实际场景检查通过正常Viewport输入路由，覆盖手动选择、右键无动作、成功单次扣种、释放/重复失败不再扣、按住不连发、湿润保留、无效目标、空槽、GUI位于合法土地上时按钮/背景点击均不操作土地、Canvas变换后坐标正确、耗尽显示、等待不生长/干燥和重建无存档。

独立程序每种56项由既有快捷栏18项、移动/选格18项、新农业15项、既有缩放4项及缩放后真实浇水1项组成。原生输入验证播种显示黄色种粒且数量图像变化、重复失败数量不变、先浇后种、按住并移到第二格不会连发、下一次按下可操作、非法点击不变、锄头不抹去种子/水。原生数量变化用槽位图像差异判断，具体10→9及最终6由截图复核，精确扣1规则另由模型/场景测试证明；不虚报OCR或模板逐项契约执行。

各PCK的58+49+53+30项由同版本编辑器加载导出包，通过包外测试脚本运行；标准独立模板禁用--script入口覆盖，本次未重复无效方式。独立程序另经实际输入证明生产模型与界面接入。测试、夹具、文档不进入交付包，ZIP含exe/pck、Godot LICENSE/COPYRIGHT和README五文件。

## 首轮失败与修正

首轮 farm_model_test_1.log 在第71行调用时传入无类型空数组，Godot动态方法调用不能把Array自动转换为Array[Vector2i]，报SCRIPT ERROR并未输出完整检查结果；已终止该进程。测试改为显式类型化的空/越界障碍数组后，farm_model_test_2.log 完整53项PASS、退出0。生产代码不因该测试错误改动，首轮日志保留，不计为通过。

P1-04历史首次窗口断言的未确证根因、P1-05漏依赖旧包/日志及无效入口尝试、P1-06首轮InputMap误字符均按历史证据保留，不改写为本次定位或修复。

## 范围与停止点

27项文件变更：14项既有文件受控修改、13项新增；基线其余52项保持原字节。旧移动/选格/快捷栏生产场景脚本不变，原Inventory仅通知批处理，旧hotbar测试仅入口期待参数化，其余旧测试原字节。45项受测输入和12项交付物由哈希关联当前源码，两个ZIP完整且payload与受测构建一致，全部相对文档链接及最终远端提交/树另由evidence_audit和提交收据核对。

[PR #8](https://github.com/wz901943-cmyk/farm-story/pull/8) 已提交且未合并，本轮停止。27项变更、79文件树和136个相对链接已核对；最终提交/远端树收据保存在本任务仓库外证据目录。不自动合并，不开始生长、收获、拾取或存档。本次体验验收和新PR合并授权保持pending。
