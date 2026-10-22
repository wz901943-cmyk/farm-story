# DEMO-COLOR-04｜分层素材与3秒Godot接入准备的文档核验

日期：2026-10-22；基线79affcc74b4ab8c46324a67e3e5b74af3b871f06；仅文档任务。授权依据与产品采纳见[DEMO-COLOR-04](../decisions/DEMO-COLOR-04_LAYERED_INK.md)，具体待审接口见[Godot接入准备](../plans/DEMO-COLOR-01_GODOT_INTEGRATION.md)。

## 本轮核验范围

执行 `python D:/farm/work/check_layered_ink_docs_20261022.py check`，真实结果保存在 `D:/farm/artifacts/DEMO-COLOR-04-PREP-20261022-01/document_checks.json`。该结果检查本轮15份Markdown范围、范围外版本文件摘要、38份用户档、旧artifacts证据及两份独立小样、Markdown相对链接/冲突标记、六目标表未变、采纳与未授权边界及git diff --check。浏览器profile/temp/crash-dumps运行缓存不纳入冻结证据摘要比较，排除项在结果中列明；不把缓存核验扩大成所有C/D盘文件审计。

源码只读核对：旧世界apply_farm会直接改当前模型；Farm._harvest先入包再清作物并返回成功；视图先画旧彩色；MapVisual还负责创建碰撞；共享世界发布/重绑与固定schema 1 Store无颜色通路。这些是接入建议的事实依据，不是已经修复或引擎测试通过。现有main、源码/场景/资源/测试/工程配置/布局SVG本轮不改。

原始素材仍在D盘设计目录，未纳入工程资源；两张1024×1024 RGBA PNG的SHA见[决定](../decisions/DEMO-COLOR-04_LAYERED_INK.md)。1024画布留白、上方浅色杂点、48世界像素缩放及相邻圆角田格拼接是明确的适配审阅项，不能把浏览器单图叠合称为完整无缝地图交付。

## 既有证据与本轮未执行项

此前小样01浏览器15项、3秒小样02浏览器16项已执行检查的记录分别保留在D:/farm/artifacts/DEMO-COLOR-SAMPLE-20261022-01和02。小样02的18,690个不透明描边像素前后变化为0；这是此前Canvas2D证据，本轮未重跑，不是Godot或游戏证明。用户3秒选择记为可调产品起点，精确曲线/前沿/噪点/素材适配未由助手自行批准。

NOT_RUN：Godot运行/ShaderMaterial/Tween、业务/场景/输入回归、真实或隔离含色存读档、故障/进程中断、Windows Debug/Release构建启动、完整院落/设施/终局动画及性能、新游戏人工试玩、CI。官方[ShaderMaterial](https://docs.godotengine.org/en/4.7/classes/class_shadermaterial.html)与[Tween](https://docs.godotengine.org/en/4.7/classes/class_tween.html)只用于查证API约束，不算本机引擎验证。

Day 2收获后无下一次睡觉的限制保留。未来隔离快照能验证稳定颜色序列化，却不能证明当前玩家已具备收获后保存入口；不新增Day 3、同日保存、手动或退出自动保存。

## 停止点

只更新原Draft PR #16，保持Draft/open/unmerged；不修改PR #11。technical_review=pending、技术人工字段null，未取得本切片编码或PR合并授权。实际游戏仍delivery-v4/两日六槽，既有整体认可不转签本切片。
