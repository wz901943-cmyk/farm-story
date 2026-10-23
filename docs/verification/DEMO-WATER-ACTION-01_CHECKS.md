# DEMO-WATER-ACTION-01｜本地实施与技术核验

日期2026-10-23；授权与范围见[决定](../decisions/DEMO-WATER-ACTION-01.md)。基线main ae6147e（PR #22已合并），本轮独立本地分支feat/demo-water-action-01；未发布、未创建PR、未合并。技术检查由本聊天Codex执行，不称独立第三方审核或人工验收。

## 本轮实际执行

| 检查 | 最终结果及证据目录 |
|---|---|
| 引擎导入 | import-02通过；Godot 4.7.2 Compatibility |
| 新浇水实际场景 | checks-03，54项通过：四方向、成功仅提交一次、重复／越界拒绝、出水前水痕保持0、出水后渐显、完整锁定、菜单／焦点暂停恢复、离开清理、独立一格重置且不保存 |
| 既有角色／锄地／农事／模型 | 同轮checks-03：31／48／32／99项通过；农事场景已改为等待浇水动作，仍验证真实睡觉成长、收获、保存到Day3与继续不重播 |
| Windows Debug／Release导出 | build-02各通过；每轮source_binding.json记录受测源码／资源原字节摘要 |
| 两包实际资源加载与行为 | pack-02；Debug、Release各浇水54＋锄地48＋角色31通过；由隔离目录加载PCK并执行外部测试脚本，排除回退读取工程资源 |
| 原生EXE | native-release-03与native-debug-02，各1实际进程、17项通过：预览暂停与方向、窗口输入、锁定／解锁、田格水痕、重复拒绝、重置、不写玩家档、正常退出及无脚本／Shader错误 |
| GPU姿势与实际画面 | render-01的24姿势GPU图已目视检查；最终双EXE预览／一格截图另检查，人物和水壶一体、透明无底板、脚底与游戏尺寸可读；不据此批准动画手感 |

完整本地证据根：D:/farm/artifacts/DEMO-WATER-ACTION-01-20261023-01；最终交付／源码／原图摘要及保护核对见artifact_manifest.json，最终本地提交见local_receipt.json。原生运行只使用本轮D盘隔离存储和日志，不启动正常用户档进行写入。

## 失败与修正留痕

- import-01：追加方法空格与原脚本Tab混用导致解析失败，修正后import-02通过，未把失败导入当交付。
- checks-01：浇水54、角色31、锄地48已通过；旧农事场景仍假定浇水不锁移动，未等动作完成，9项失败。按本版动作时序更新断言和等待，同时保留睡觉／两作物／收获／继续的真实路径；checks-02及最终checks-03全部通过。
- native-release-01：窗口可响应，但沙箱阻止SetCursorPos，未完成点击；同一受控验证经放行后native-release-02通过，没有改用不受控全桌面操作。
- 第一版独立窗口截图发现预览色板与退出按钮重叠，移动本预览色板至底部后重新生成build-02／pack-02及最终双原生验证；build-01／pack-01／native-release-02／native-debug-01仅为修正前证据，不作为最终包。

## 源码、历史保护与限制

开工保存source_before.json；38个旧交付／设计原图／userdata保护目录、466项文件，以protected_before.json为基准核对内容与集合，最终结果以manifest为准。引擎重导入导致旧.import文本换行变化时，分别核对Git规范化内容，不声称原字节都未变；原PNG保持字节。没有修改World、Store、schema或真实用户存档；新动作字段只在显示节点，不入存档。

本轮未配置CI，不称CI通过；没有新增长稳、性能、多设备或人工逐项证据。user_playtest=pending，reviewer/reviewed_at/exact_build/device/duration=null。人物比例、集成水壶和出水方向的自然度仍以用户试玩反馈为准。交付后停止，收获、料理、换装与新地图不在本轮。
