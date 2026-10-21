# DEMO-LOOP-01｜竹床边角睡觉修复核验

日期：2026-10-21（Asia/Shanghai）。用户选中“修正竹床边角的站位判断，避免误提示‘保存未完成’”后明确“修正一下吧”，授权本问题修复/适用验证/修订交付/待审更新，不授权合并或添色等后续系统。分支`fix/bed-corner-sleep`基于3b2c75a，包含此前中文注释dd889fb和用户整体试玩认可留痕；整体认可不重复索取，修订包用户复测不代签。

## 原因与行为变化

旧valid_position用BED_RECT.grow(10)排除床周围位置，形状是方角；实际角色Feet为半径10的圆形。无物理碰撞的床角(872,276)距交互点约80.99，在96范围内，能打开确认却被拒绝，控制器统一显示保存失败。原复现证据留存在`D:/farm/artifacts/SLEEP-PROMPT-20261021-01`，仅证明一种触发路径，不追认用户每次提示均同因。

- [loop_rules.gd](../../scripts/demo/loop_rules.gd)：按脚底中心到床矩形最近点的距离，排除真实圆形重叠区域；原地图范围和交互距离保留。新增半径常量，并用实际场景形状检查防止两者悄悄漂移。
- [loop_world.gd](../../scripts/demo/loop_world.gd)：无效位置独立返回invalid_position，过远返回too_far，仍先检查再结算/保存。
- [loop_controller.gd](../../scripts/demo/loop_controller.gd)：点击时提示挪动/走近；确认后位置改变也复核，显示“暂时无法休息”，而非“保存未完成”。真正写盘失败仍不换日、不丢原世界，日志打印失败原因供排查。
- [bed_sleep_regression_test.gd](../../tests/bed_sleep_regression_test.gd)：新增有实际业务意义的床角、碰撞、快照、鼠标路由与故障回归；不新增游戏玩法。

## 本轮真实验证

证据根目录：`D:/farm/artifacts/BED-SLEEP-FIX-20261021-01`；辅助在D:/farm/work。本机Godot 4.7.2标准版/GDScript/Compatibility，Windows；实际图形日志识别AMD Radeon 780M。全部新输出在D盘隔离目录，未操作真实用户存档。

| 检查 | 实际结果与证据 |
|---|---|
| 资源导入/入口启动 | PASS，run-02/logs/import.log、main_startup.log |
| 新边界回归 | PASS，76项：四角/四边真实脚底无碰撞且在范围内、世界位置同步/快照解码、取消不写盘、确认保存与醒来/读档；真实重叠/越界/非有限坐标拒绝；远处和确认后站位改变区分提示；写盘失败及解除后重试。run-02/logs/bed_regression.log |
| 现有两日逻辑/界面 | PASS，70项模型、28项GUI/故障恢复，run-02/logs/daily_model.log、daily_scene.log |
| 原型回归 | PASS，9组351项，本轮重新运行，见run-02/checks.json；断言有重叠，不当独立实验数量 |
| 提交边界中断/重启 | PASS，首次/已有档×提交前/后，共4场景及对应新进程读取；run-02/checks.json与各crash目录。终止行为不是正常退出验证 |
| Windows Debug/Release导出 | PASS，run-02/debug与release，独立exe/pck；主入口/依赖枚举与实际包headless启动4项PASS，run-02/pack-checks.json |
| 实际Windows图形运行 | PASS，两包各启动/重启，共4次、21项检查，native-02/result.json与checks.json；真实鼠标继续读取原问题角点、取消保持状态、角点确认睡到第2天、两作物各成长一次、旧有效档备份、关闭/重启读档与干净日志 |
| 用户真实存档保护 | PASS，native-02/checks.json中3份真实主档/备份前后SHA-256一致；测试只用fixtures/debug、fixtures/release |
| 用户人工复测 | 未记录；此前两日整体认可有效，本修订包没有自动追加用户签名 |

图形测试起始快照是隔离夹具：第1天站在原问题角点、两作物已种/浇水，通过编辑器生成到测试目录后由独立包正常读入。不增加生产“随时存档”能力，也不把夹具生成冒充玩家种植过程。原两日种植操作另由现有模型/正常GUI回归覆盖。

实际命令：`python D:/farm/work/run_bed_sleep_checks.py run-02`、`python D:/farm/work/check_bed_sleep_packs.py run-02`、同版本编辑器运行`D:/farm/work/prepare_bed_sleep_native.gd`、`python D:/farm/work/check_bed_sleep_native.py`。每次引擎/游戏子进程的APPDATA/LOCALAPPDATA/TEMP/TMP均显式指向D盘；构建、日志和截图不写新C盘项目输出。

## 失败轮次与限制

run-01：新增GUI检查重建菜单后未等待容器布局，点击时提前退出，缺少成功marker，判FAIL；只在测试中补布局等待后run-02通过，未改游戏来迎合测试。native-01：桌面鼠标SetCursorPos权限失败，零项通过并保留日志/失败截图；在获得桌面输入执行权限后native-02重跑通过。两次均不计为游戏验证成功，也不复用失败包。

未做最低硬件、其他Windows版本、性能/约40分钟时长、断电耐久、Steam或CI验证。保留schema 1、两独立槽、睡觉保存时机、两日边界和原有效存档；不改平衡、美术或其他玩法。修订包仍是占位两日切片。

## 交付与停止点

新交付在`D:/farm/artifacts/BED-SLEEP-FIX-20261021-01/delivery`，含Debug/Release本机启动器、exe/pck、说明与引擎许可、各自ZIP；包校验/源码摘要见根目录artifact_manifest.json，旧交付完整保留。使用新目录启动器运行修订版，默认仍读取D:/farm/userdata/demo-loop-01，未删除/迁移/改写用户原存档。

最终静态/交付核验PASS：本轮12项变更（3游戏脚本、1测试及UID、7文档）；48份Markdown的281项相对链接有效，既有文档原文逐行保留；83项受测源码与14项产物/ZIP摘要相符，两ZIP各6文件CRC及内容摘要通过。启动器字节与此前受测D盘启动器完全一致；git diff --check通过。证据见根目录final_checks.json。

本轮整理到原两日实现PR待审，普通合并仍需用户单独授权；远端提交/更新事实以实际回执为准，不预写合并成功。完成修订交付和待审更新后停止，不启动下一系统。
