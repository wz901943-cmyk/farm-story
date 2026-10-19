# P1-03｜角色移动与碰撞验证

日期：2026-10-19（Asia/Shanghai）。基线：PR #3 已合并，main `5cd674f77009412b643de6ebe56799c56fa6aa57`；任务分支 `feat/p1-03-movement`。

用户已授权 [P1-03](../plans/P1-03_MOVEMENT_PROTOTYPE.md)，并另行确认行走 180、奔跑 300 像素/秒及脚底圆形碰撞半径 10 像素，仅作可调试玩参数。独立人工体验验收与 PR 合并授权均 pending。

## 真实验证结果

沿用 P1-02 已核实的 Godot 4.7.2 标准版、匹配 Windows x86_64 模板、Compatibility 与同一 Windows 主机。本次实际重跑下列检查；没有拿 P1-02 历史测试替代本次测试。命令入口和复现方法见 [环境说明](../development/ENVIRONMENT.md)。

| 层次/检查 | 实际方法 | 结果 |
|---|---|---|
| 资源解析/导入 | --headless --path 项目 --import；正常权限下重跑 | PASS：退出 0，import_verified.log 无 ERROR/SCRIPT ERROR |
| 自动化移动/碰撞 | --headless --fixed-fps 30/60/120 --script res://tests/movement_test.gd -- --tick-rate=相同值 | PASS：同一生产角色与场景，每组 35 项，3 组共 105 次检查，失败 0 |
| Windows Debug 导出 | --headless --export-debug 'Windows Desktop' 独立输出.exe | PASS：退出 0，export_debug.log 无 ERROR |
| Windows Release 导出 | 同上，--export-release | PASS：退出 0，export_release.log 无 ERROR |
| Windows 独立窗口 | 直接启动两种 exe/pck，各两次；发送系统正常关闭消息 | PASS：4 次启动及关闭，退出均 0，日志无 ERROR/SCRIPT ERROR |
| 原生键盘与焦点 | 各构建首轮使用 SendInput 扫描码，按键前核对 PID 对应游戏为前台窗口；从截图测占位角色位置 | PASS：每种 13 项，共 26 项；包括 WASD、Shift、对角、松键、障碍、边界、最小化后恢复无残留移动 |
| 窗口缩放 | 两种构建从 1280×720 客户区缩放至 978×564 | PASS：尺寸变化、响应正常 |
| 助手图像复核 | 两种构建的 initial/resized/collision 六张客户区截图 | PASS：角色与障碍可见、中文字完整、缩放无内容裁切；不替代用户体验验收 |
| 导出资源边界 | 在空资源目录挂载各自 pck，递归枚举包内资源 | PASS：各 11 项资源，无 tests、docs 或历史 bootstrap 场景 |
| ZIP 交付完整性 | zipfile.testzip，并对 ZIP 内每项内容与对应文件逐一 SHA256 比较 | PASS：2 个包，每包 5 文件，全部匹配 |
| 源码/产物/范围与文档 | 本地 audit_evidence.py，检查实际源文件/交付物 SHA256、Git blob、相对链接与 git diff --check | PASS：10 项受测输入、12 项交付物、12 项旧交付物、7 份原始 TXT 均匹配；23 项变更在范围内，相对链接无断链，具体计数见本地审计 JSON |
| 用户独立人工手感验收 | 尚未由用户实际确认 | pending；reviewer=null，reviewed_at=null，approval_evidence=null |
| CI、其他主机/正式最低硬件与性能 | 未配置/未执行 | NOT_RUN |

自动化覆盖：四方向及四对角的行走/奔跑位移、对向键抵消、Shift 单按不移动、松键停止、松 Shift 恢复行走、失焦释放输入、奔跑撞四边边界及大障碍四面、沿墙滑动。位移误差容差 0.5 像素；碰撞位置容差 0.4 像素，并以半径 9.7 的探针逐帧检查没有实际穿入障碍（忽略接触边距）。这些是本次回归断言，不是正式手感或性能验收阈值。

Windows 截图测量包含渲染取整和系统调度差异，采用较宽位置范围，不能用它替代自动化精确位移检查。真实行走约 0.5 秒得到 Debug 90 像素、Release 93 像素；奔跑约 0.5 秒分别 150/155 像素。两种程序持续向障碍按键均保持 x=610，向左奔跑在边界停于 x=58；松键和恢复焦点后稳定。

## 本地交付与证据

独立目录：`D:/farm/artifacts/P1-03-20261019-01/`。二进制、截图和原始日志只在本地，不上传 Git。

- Debug/Release：各自目录内 FarmStory.exe、FarmStory.pck、Godot_LICENSE.txt、Godot_COPYRIGHT.txt、README.txt。
- ZIP：FarmStory-P1-03-Windows-debug.zip（34,401,687 字节）；FarmStory-P1-03-Windows-release.zip（38,049,734 字节）。
- artifact_manifest.json：12 项交付物及 10 项受测工程/脚本/测试输入的 SHA256；文档更新不改变这些受测输入。
- logs/：资源导入、三组逻辑测试、导出、4 次窗口运行与 2 次 pck 枚举日志。
- window_checks.json：真实进程、键盘检查位置、窗口响应、尺寸、渲染器与退出码。
- screenshots/：两种程序的初始、障碍处和缩放客户区截图。
- 本地辅助脚本：verify_windows.py、package_artifacts.py、inspect_pack.gd、audit_evidence.py；它们不是游戏插件，不进入交付包。

原始 TXT、GDD/P0、历史 bootstrap 场景、P1-02 的包/日志/manifest 不改写；最终审计核对原始 TXT 和旧交付物的既有哈希。正式发布兼容性、正式美术和完整 P0 原型仍未验收。

## 失败与修正记录

- 首次 Git fetch 在沙箱内无法启动凭据助手；正常权限下重试成功，没有更换身份或重写远端。
- 初次资源导入同时出现 user:// 权限 ERROR 和错误的 Input.release_pressed_events API 解析错误，因此判 FAIL，虽进程退出 0 也不记通过。控制器已改为本引擎支持的逐项 Input.action_release；正常权限下重新导入无错误。原 import.log 保留。
- 初版 Windows 辅助脚本用 PostMessage 模拟键盘，Shift 释放后下一次 W 仍呈奔跑位移，判 FAIL。该方法不能可靠模拟系统修饰键状态；改用真实 SendInput 扫描码、每次按下前核对游戏前台窗口、异常释放模拟按键后，W 恢复正常行走且全部检查通过。游戏代码与构建未为此修改。失败 JSON/日志/截图以 postmessage_failure 名称保留。
- Godot MCP 实测未连接，未安装插件以迁就工具；改用已核实的命令行与原生窗口验证。

## 停止点

本任务仅完成移动与碰撞、适用验证和待审 PR。人工手感验收 pending，PR 不自动合并；网格、交互距离、工具、农业、背包等留待后续独立任务。
