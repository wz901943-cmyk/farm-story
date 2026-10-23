# 四方向浇水一体素材来源

2026-10-23，按用户“水壶和人物放同一图层，不要分开”的要求，通过内置imagegen生成四张六姿势RGBA PNG，人物、水壶、短水滴共用一个取景。参考为现已选用的正面锄地平涂v2及四方向平涂行走v1；没有替换这些旧图。仅固定默认服装，无独立水壶素材或换装层。

每张1536×1024；AI原PNG按原字节复制，未离线改色或裁图。poses.json／water_frames.gd为运行时取景与脚底锚点；water_action_visual.gd只执行一次一体纹理绘制并复用固定17色材质。原PNG有抗锯齿与近似色，不宣称原图逐像素命中色板。

| 方向 | 原字节文件 | SHA-256 |
|---|---|---|
| down | 女主角-正面浇水一体-v1.png | `62ef933709d4ebbe678cee3cb0af6bf28d999c5d2f2a6c69a41ea91ca37e0f21` |
| left | 女主角-向左浇水一体-v1.png | `ac12eece86d1e9960ffab086dbe56e08e3e45661dd8dce22f168458adc43f6c4` |
| right | 女主角-向右浇水一体-v1.png | `0ae7482998f5f2a26a794dea0566bf6274e7537a00737487946329009d7b5566` |
| up | 女主角-背面浇水一体-v1.png | `6f0c524b00edb5b531a22b145578f3e290c8cee51a4aa91bb56d0242594a4329` |

完整实际提示词见[prompts.json](prompts.json)，生成方式为built-in image_gen，非CLI。D盘原候选、提示词和透明统计在D:/farm/设计/女主角四方向浇水-20261023-01；内置工具默认C盘缓存按工具机制保留，本项目正式资源及过程文件均已落D盘。未把原图选择或技术检查当用户完整手感认可。

范围：[DEMO-WATER-ACTION-01](../../../docs/decisions/DEMO-WATER-ACTION-01.md)；[本轮核验](../../../docs/verification/DEMO-WATER-ACTION-01_CHECKS.md)。后续可由用户手绘替换，不能据AI来源推断额外授权或独占版权。
