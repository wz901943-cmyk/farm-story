# DEMO-COLOR-03｜田格、物料与保存语义补充核验

- 日期：2026-10-21；相对本轮起点d58f55631603da80759209d4f885f6bcf7881a38；main保持3e8636a47338fceed4665cc7eb2a61fe4ec1a84a。
- 授权依据：用户明确每块田格独立恢复、库存饲料/配料、鸡身取蛋、货郎夏种、收获概率返种、保存后颜色保留且新存档线稿；容量请求助手建议，不等于接受具体格数。
- 当前只文档与原Draft PR #16更新，不授权编码/引擎/构建/新人工试玩/合并。

## 核验结论和证据

PASS：本轮仅10份既有Markdown同步和本核验新文件；GDD/决定/方案六目标表仍一致，田格/鸡蛋来源/返种/新存档与36格proposed语义齐全。所有仓库Markdown相对链接、冲突标记、git diff --check核对通过。范围外跟踪文件及全部原userdata/既有artifacts摘要和文件集合保持；旧核验不回写，源码/资源/配置/场景/测试/SVG未改。

复现：`python D:/farm/work/demo_color_cells_supply.py prepare`（只在编辑前执行）、`python D:/farm/work/revise_demo_color_cells_supply.py`、`python D:/farm/work/demo_color_cells_supply.py check`。机器结果与逐项SHA位于D:/farm/artifacts/DEMO-COLOR-03-CELLS-SUPPLY-20261021-01/baseline.json、checks.json；本地提交及远端提交收据独立保存于同目录。

容量依据为文档目录盘点：4种子＋4收获物＋3采集物＋2动物产物＋7辅料＋1猪饲料＋6成品菜＋2工具＝29类，一类一格估算，建议36格留7格余量；多堆叠不保证永不满。代码`loop_world.gd`仍configure(...,6)，现有两作物/种子max_stack=99、工具=1。没有新增定义/掉落表或更改旧存档capacity。

保存要求：成功保存后，已恢复田格/区域及全部上色状态重进保持；新存档从线稿起步且不清旧档。沿用仅睡觉正式保存与Day 2未保存回退，不将隔离快照或保存语义说明当成自由/自动保存已实现。结尾写盘时机仍未定。

## 未运行与未决

NOT_RUN：Godot/游戏/逻辑/场景运行、Windows导出、键鼠、新人工试玩、六菜材料实跑、四日时长、容量/返种平衡。本文不能证明每格上色、产蛋/返种或全彩读档已经可玩；实际包仍delivery-v4，当前游戏没有这些新系统。仓库无配置CI，不称CI通过。

36格容量、返种概率/种类/数量/溢出策略、鸡蛋时点/数量、库存初始配给/消耗/价格、精确矩形和墨洇参数、schema/最终保存点及对应实施仍待审。原两日与院落整体认可有效，不代签新玩法体验或逐项/精确包认可。完成本文档与Draft更新后停止，不改main/PR #11、不force-push或合并。
