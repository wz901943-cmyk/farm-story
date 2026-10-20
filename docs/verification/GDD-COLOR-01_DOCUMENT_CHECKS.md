# GDD-COLOR-01｜乡村添色文档核验

日期：2026-10-20。基线main `4678a28d22d22c6517f8bbbced4f46c892203f93`；范围见[任务](../plans/GDD-COLOR-01_DESIGN_UPDATE.md)。仓库外证据目录为 `D:/farm/artifacts/GDD-COLOR-01-20261020-01`。

## 已执行的内容核对

- 已确认方向：八大色域；线稿/淡彩/浓彩；色彩值与对应里程碑共同转换；奖励/视觉/存档一致防重复；自家院落与稻田最小测试田完整链路，均已录入[GDD V0.8](../gdd/GDD_V0.8.md)。
- 未取得完整收益/状态表；名称、阈值、贡献、收益、标识、存档字段登记Q-19～Q-22待核对，不发明数字，不误记成用户未决定。
- 现有农业/养殖/NPC/战斗等玩法保留；P0仍不含存档，P0人工验收pending。未来切片验收项是目标，不是实测结果或实施授权。
- PR #10的合并事实已由GitHub API读取；本次只提交独立文档PR，不沿用其合并授权。

## 自动文档与保护核验

实际初检命令：`python D:/farm/artifacts/GDD-COLOR-01-20261020-01/validate_docs.py initial`，结果PASS；提交前以同一脚本的`precommit`阶段复核，收据另存，未覆盖初检。

| 检查 | 状态 | 证据与边界 |
|---|---|---|
| 8项文件范围/全文档改动 | PASS | doc_checks_initial.json；5项修改、3项新增，全部为Markdown |
| GDD V0.7.1/P0及范围外88项基线文件 | PASS | 原字节SHA-256匹配；新增GDD第2～15节玩法与历史版本相同 |
| 7份原始TXT | PASS | 原字节SHA-256匹配 |
| Markdown相对链接及新增锚点 | PASS | 初检194个相对链接、2个新增跨文件锚点有效 |
| 差异格式检查 | PASS | git diff --check；CRLF归一化提示不是错误，不影响旧版原字节保护 |
| 自动化游戏逻辑测试 | NOT_RUN | 纯文档，无受测代码改动 |
| Windows Debug/Release构建与启动 | NOT_RUN | 纯文档，无工程或资源改动 |
| 人工游戏体验 | NOT_RUN | 本轮未启动游戏，不代表P0验收 |
| 本版文本人工验收/新PR合并 | pending / pending | reviewer=null，reviewed_at=null，approval_evidence=null |

检查输出和提交/远端收据保存到上述仓库外目录，不覆盖历史证据。PR提交成功后记录实际编号和HEAD，不预写提交或合并成功。

## 实际提交与停止点

[PR #11](https://github.com/wz901943-cmyk/farm-story/pull/11)已提交，open/unmerged。初始提交0242685dd254fb419dff7a41d1d65e3d865b175c；随后仅补进度与本节的实际PR链接。最终HEAD、远端main/base、8项文件范围与96文件树对应关系由仓库外提交收据记录。完成待审PR后停止，不执行合并，不将文本方向入文当作人工体验或功能完成。
