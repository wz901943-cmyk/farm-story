# DEMO-COLOR-01｜方案准备的真实文档核验

- 日期：2026-10-21（Asia/Shanghai）；范围：方案与同步文档，不是添色实现验证。
- 基线：main `90dc87d9f9b8ba7ae1b661dfa8c4cda91bf1c6c3`；文档分支`docs/demo-color-01-plan`。
- 授权：用户在“先形成可审阅方案、确认后再开发”的范围说明后回复“好，你开始吧”。仅文档、核验及Draft PR；具体参数/方案审阅pending，未授权编码或合并。
- 交付文档：[最小实施方案](../plans/DEMO-COLOR-01_IMPLEMENTATION_PLAN.md)；当前门禁见[进度](../../PROJECT_PROGRESS.md)。

## 1. 只读事实与限制

本轮通过GitHub连接器读取远端main，核对SHA为90dc87d；此前已核对PR #15为closed/merged，merge_commit为该SHA。本地起点相同且干净。PR #15收据、原用户整体认可和竹床修复证据均保留；不把合并前文档中的旧pending当成新的人工阻塞，也不将既有技术PASS写成本轮游戏重跑。

只读源码检查：LoopWorld的capture/from_snapshot/_publish当前无添色字段；LoopStore写/读schema固定1；LoopTiles继承旧已着色农田绘制；Day 2没有下一次睡觉保存。这些事实用于约束待审方案，不构成新添色功能已经可用的证据。

网络首轮：普通沙箱中的`git ls-remote origin refs/heads/main`因MSYS credential-manager子进程权限失败，未取得远端引用。改用已连接GitHub的fetch_commit(main)核对成功，无代码或凭据修改；未输出令牌。提交/推送/PR状态以后续实际回执为准。

## 2. 文档检查

核验辅助：`D:/farm/work/prepare_demo_color_01.py`、`D:/farm/work/check_demo_color_01_docs.py`。

证据目录：`D:/farm/artifacts/DEMO-COLOR-01-PLAN-20261021-01`。baseline.json记录变更前133项版本文件、21项userdata文件、两份旧交付各14项、PR #15收据目录2项文件的SHA-256。保护检查只枚举文件与计算摘要，不解析玩家存档正文，不创建或写入运行存档。

实际执行`python D:/farm/work/check_demo_color_01_docs.py`通过：10份Markdown变更（8份补记＋本方案/本核验2份新文件）；8份原文正文完整保留；125项范围外版本文件与上述21＋14＋14＋2项存档/交付/收据均保持原SHA-256；全仓50份Markdown中的307项相对链接有效；git diff --check退出0。六类建议活动ID唯一，贡献表合计24。明细为document_checks.json；贡献表求和是文档算术核对，不是已实现游戏测试。

文档初次范围/链接/保护审计通过，没有通过修改玩法或测试来绕过核验；后续文案修订后复跑相同文档审计以绑定最终提交。Draft PR/提交绑定单独记入submission.json，不以本文件预写PR已创建或已合并。

## 3. 当前未执行项

| 项目 | 本轮结果 | 原因 |
|---|---|---|
| 添色代码/场景/资源/测试/配置 | 未修改 | 当前只授权方案准备 |
| 游戏逻辑/界面测试、引擎导入/运行 | NOT_RUN | 不在文档任务范围；第6节验收是未来计划 |
| Windows Debug/Release构建与新包 | NOT_RUN | 无添色实现，不重导出既有游戏 |
| 新添色人工试玩 | NOT_RUN / pending | 未交付新玩法；reviewer/reviewed_at/approval_evidence为null |
| 最低硬件/四日时长/Steam/CI | NOT_RUN | 未进入相应任务；不称CI通过 |
| schema 2/新目录/迁移 | 尚未实施 | 仅待审建议，旧schema 1与原目录仍实际生效 |
| 本次文档PR合并 | 未授权、未执行 | Draft PR后停止 |

## 4. 评审发现及处理

1. GDD淡彩需春日料理，当前没有料理。方案保留该前置，自然两日最高建议24分；阶段判定隔离测试不宣称真实升阶体验，不以假按钮补内容。
2. Day 2收获无法通过现有正式睡觉路径持久保存。方案明确同背包一起回退；隔离含收获快照往返不冒充玩家保存，未增Day 3或自由保存。
3. 当前schema 1/规则ID/捕获恢复路径都不含添色。方案提出新schema和独立目录待审，未把JSON加字段误称为兼容；旧文件和原交付保护。
4. 旧农田绘制已有颜色。方案明确灰白基底需覆盖实际世界绘制，UI可读性独立；没有生成素材或声称占位已达到最终江南院落美术。

停止点：完成文档检查与Draft PR后待用户审阅，不自动合并或进入添色实施。具体参数不因本次任务执行授权而转为approved。
