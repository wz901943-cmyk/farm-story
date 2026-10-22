# DEMO-COLOR-01｜新版院落方案对齐核验（V2）

- 日期：2026-10-21（Asia/Shanghai）；只核验文档，不是添色实现或游戏测试。
- main基线：`3e8636a47338fceed4665cc7eb2a61fe4ec1a84a`；原Draft PR #16头`4eafb5c665b63c555bddf29ac2df87a3ef4f43ad`。
- 用户原话“好，开始吧”所指仅为[方案V2](../plans/DEMO-COLOR-01_IMPLEMENTATION_PLAN.md)对齐当前院落/6×6菜地及同步文档、核验、原待审PR更新。方案具体参数、实施、人工试玩及合并不因此获批。

## 1. 只读事实与历史

通过GitHub连接器读取PR #18：closed/merged、merge_commit=3e8636a；fetch_commit(main)返回相同SHA。PR #16仍open/Draft、原head=4eafb5c；实际用户整体认可与D:/farm/artifacts/PR18-merge-20261021-01/merge_receipt.json一致。旧两日/地图整体认可不重复询问，不补签逐项/精确包/设备/时长，原一次未复现收获画面检查失败不关闭。

普通沙箱首次git fetch因MSYS凭据子进程权限失败，未获取引用；随后经自动审批允许的沙箱外只读fetch成功，不输出凭据、不改认证配置。后续Git提交/推送和PR结果另写submission.json，本文不预写成功。

原文档分支通过普通merge纳入当前main，不rebase/force-push、不修改main。8份同位置文档补记产生文本冲突：以main完整正文为基础，原PR新增段落单独标注V1历史留存，顶部写当前授权和实际状态；不删地图/夏作/招待最新设计。V1方案在4eafb5c及原DEMO-COLOR-01_DOCUMENT_CHECKS.md/旧证据目录保持可追溯，本核验单独建档。

## 2. 本版修订与源码依据

| 发现 | 文档处理 |
|---|---|
| V1基于旧8×5/40格 | 当前6×6/36格、原点(816,336)、格48、院落1728×960；新增四角/越界、相机变换后显色验证要求 |
| 院落不只农田已有颜色 | 列出MapVisual、LoopTiles父绘制、角色/地面物品，灰白基底与HUD/目标反馈分开；不生成正式素材 |
| MapVisual同时创建实体，镜头/存储硬编码MapRules | 保留唯一几何/碰撞/站位与镜头输入；不能只改ID或替换绘制就算适配 |
| 当前地图保存不再是demo_loop_01 | 新版本建议同时保护demo_map_01和demo_loop_01主档及备份；LoopStore schema 1和CourtyardStore目录/异规则检查需显式扩展 |
| 原GDD淡彩需真实春菜 | 六类贡献仍proposed、合计24，自然两日lineart；隔离判定不冒充玩家做菜/升阶 |
| Day 2无下一次睡觉保存 | 产物/收获颜色/首次记录/里程碑一起回退，含收获快照夹具与玩家路径证据分开；不加Day 3/自由保存 |

上述为源码只读比对和未来要求，不表示执行了这些游戏检查。

## 3. 文档保护与检查

辅助脚本均在D:/farm/work：prepare_demo_color_alignment.py、revise_demo_color_alignment.py、check_demo_color_alignment.py。证据在D:/farm/artifacts/DEMO-COLOR-01-ALIGN-20261021-01。

变更前baseline.json保存159项main跟踪文件、38项userdata与2447项既有artifacts文件的SHA-256；不解析玩家档正文。检查范围包括全部既有证据/包/收据，排除本轮新证据目录；既有证据不覆盖。

实际执行`python D:/farm/work/check_demo_color_alignment.py preliminary`通过：相对当前main仅12份Markdown变更（9份同步原文、V2方案、保留原核验及新增本核验）；9份main正文和8份原PR补记完整保留；原核验正文未改。150项范围外跟踪文件、38项userdata和2447项既有artifacts文件均保持原SHA-256，目录文件集合也未变；全仓62份Markdown的431项相对链接有效，无冲突标记，git diff --check退出0。

源码常量比对及文档算术通过：1728×960、(816,336)、6×6、48像素与实际规则一致；四角格中心为(840,360)/(1080,360)/(840,600)/(1080,600)，共36格；6个活动ID唯一、建议分值合计24。这些是静态/算术核对，不是实际镜头、边界点击或农事测试。最终文案定稿后执行同一检查的final轮次，将最终12份文档摘要绑定到document_checks_final.json；不把初轮摘要冒充后续文本的摘要。

checkout/merge产生7项工作树换行表示差异（export_presets.cfg及6份Godot UID）。辅助只用main提交字节/LF↔CRLF候选与变更前SHA匹配后恢复，保留受测字节；清单working_byte_restorations.json。未改变这些文件的Git内容或游戏语义，不计作实现修改。

本轮有一次apply_patch尝试在同一补丁中删除并新增同一路径，被工具拒绝且未写入；改由D盘辅助脚本替换方案正文。没有通过改玩法/测试来绕过文档核验。

## 4. 未执行项与停止点

| 项目 | 本轮状态 |
|---|---|
| 游戏代码/场景/资源/配置/测试、布局SVG | 未改动，与main语义和变更前工作字节一致 |
| 引擎导入/运行、逻辑/场景游戏检查 | NOT_RUN；仅授权文档 |
| Windows Debug/Release导出/新包/原生输入 | NOT_RUN；delivery-v4仍最新，无新添色包 |
| 新方案人工审阅/添色体验 | pending / NOT_RUN；reviewer/reviewed_at/approval_evidence均null |
| schema 2/新规则/新运行目录/迁移 | 尚未实施，仅待审建议 |
| 四日/最低硬件/Steam/CI | NOT_RUN；仓库无配置CI，不称CI通过 |
| 本次PR合并/后续编码 | 未授权、未执行 |

完成文档核验与原Draft PR #16更新后停止，等待用户审阅具体方案。PR #11及其他PR不修改、不合并；不重跑旧游戏/构建或代签任何体验。
