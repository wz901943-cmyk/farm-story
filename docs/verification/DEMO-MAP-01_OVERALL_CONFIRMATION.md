# DEMO-MAP-01｜院落地图整体试玩认可

日期：2026-10-21（Asia/Shanghai，仅日期精度）。本记录依据本聊天实际回复，不替代逐项测试或PR合并授权。

## 用户原话与范围

在院子加深、两格通道、小聚区/桌椅/临时村民修订，以及delivery-v4试玩交付之后，用户回复：

> 可以，我试玩后感觉不错

据此记录新版占位院落地图的整体试玩体验为approved_by_user。该认可来自本次回复，不沿用旧两日闭环认可。delivery-v4是前序交付上下文，用户没有明确提供所运行文件的摘要、Debug/Release种类、设备、时长或逐项操作，不补填这些字段。

| 字段 | 当前值 |
|---|---|
| acceptance_scope | DEMO-MAP-01新版占位院落地图的整体试玩体验 |
| overall_acceptance | approved_by_user |
| reviewer | 本聊天用户 |
| reviewed_at | 2026-10-21，仅日期精度 |
| approval_evidence | 用户“可以，我试玩后感觉不错”及此前院落空间修订/试玩交付上下文 |
| delivery_context | delivery-v4；前序交付上下文，不是用户确认的精确构建摘要 |
| exact_played_build_sha256 / flavor / device / duration | null，用户未明确提供 |
| individual_checklist_signoff | null，不代签门洞/码头/镜头/异常分支等逐项人工检查 |
| known_unreproduced_harvest_screen_check | 原一次收获画面检查失败仍保留，根因未确定，后续同包复查通过；本回复不等于问题关闭或用户豁免 |
| PR_merge_authorization | 未授予，PR #18继续待审 |
| next_system_implementation_authorization | 未授予 |

## 当前状态与下一步

地图整体体验认可已满足，不再重复索取同范围整体认可。尺寸仍可后续调整，不把试玩认可解释为所有坐标永久冻结。当前仅记录认可并同步待审PR，不修改地图/玩法/资源/配置/测试，不运行游戏或重打包。

下一步为PR #18技术评审及取得单独合并授权。地图收尾后，建议按[制作路线](../plans/DEMO_V0.1_ROADMAP.md)单独对齐添色方案与当前6×6/新几何；不自动修改/合并PR #16，不恢复PR #11，不开始添色、料理、招待或经营编码。

本轮仅校验文档范围/链接、当前96项受测源码与14项交付摘要、旧用户档/空间修订证据未变。此前模型/场景/Windows测试是历史证据，本轮未重跑；结果见D:/farm/artifacts/DEMO-MAP-01-ACCEPT-20261021-01/checks.json。
