# DEMO-CHARACTER-FLAT-01｜美术统一核验

2026-10-23。范围与用户原话见[决定](../decisions/DEMO-CHARACTER-FLAT-01.md)。仅本地实施，未上传GitHub、建立PR或合并。

| 执行项 | 结果与限制 |
|---|---|
| import-01 | Godot 4.7.2 Compatibility资源／脚本导入通过 |
| checks-01 | 真实角色场景31项、正面锄地29项、农事场景32项通过，D盘隔离数据 |
| build-01 | Windows Debug／Release导出通过 |
| pack-01 | 实际两个PCK分别通过锄地29项与角色31项，测试脚本外置 |
| render-01 | 实际GPU渲染20个站立／行走相位与3个锄地姿势，目视检查方向、正面相反迈步、比例和平涂 |
| native-release-02／native-debug-01 | 两个EXE各1进程／17项通过：正常入口、四方向及两个斜向移动、松键站立、固定发色／肤色／围裙色、无自动保存、正常退出、无运行或Shader错误 |
| native-hoe-release-01 | Release另1进程／12项通过：暂停慢放、一格真实锄地、触地／田格变化、移动取消、返回预览、不写玩家档 |
| 原件／范围／交付 | 19个保护目录、328项文件核对摘要及集合；最终源图、文件范围、构建／源码／交付绑定见artifact_manifest.json |

证据根D:/farm/artifacts/DEMO-CHARACTER-FLAT-01-20261023-01；导入／场景／构建轮次各存source_binding.json。最终manifest绑定各轮受测源码和交付摘要，不把同目录的不同失败轮次混称通过。原图及完整提示词在D:/farm/设计/女主角平涂行走-20261023-01。

## 失败与限制

- 新四方向整图正面重复同侧领先，未使用其正面行；另生成正确动作条。旧候选和提示词保留。
- native-release-01启动成功，但SetCursorPos被系统拒绝，未声称键鼠通过；保留失败收据。受控权限放行同一脚本后native-release-02通过。
- Godot MCP未连接编辑器；本轮实际使用已批准版本的Godot命令行和Windows EXE，不冒称编辑器F5或MCP验证。
- 本轮未重跑模型94项、旧14组回归、旧档兼容、崩溃／多设备／性能／长稳测试；农事模型与正式存档源码未改，未写正式玩家档。未配置CI。
- 新画风与完整动画仍待用户试玩，reviewer=null，不用旧走路整体认可代签新素材。
