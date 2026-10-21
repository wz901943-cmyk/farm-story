# DEMO-LOOP-01｜实际状态与睡觉保存

2026-10-21修复补记：两日整体试玩已获用户认可，见 [确认记录](../verification/DEMO-LOOP-01_OVERALL_CONFIRMATION.md)。竹床位置检查已改为半径10的圆形脚底到床矩形最近点的距离判断，和实际碰撞形状相容；世界操作对无效位置返回invalid_position，对超距离返回too_far，控制器在点击/确认两处复核并显示站位提示，不再将这两种拒绝显示为保存故障。真正的写盘失败仍保留原save_error与不换日语义，并在运行日志打印失败原因。格式/schema、96像素距离、两日边界与正式保存时机不变；修订包未代签用户复测，详见 [修复核验](../verification/DEMO-LOOP-01_BED_SLEEP_FIX.md)。

依据：[用户确认的两日方案](../plans/DEMO-LOOP-01_IMPLEMENTATION_PLAN.md)。这是当前切片接口说明，不是其他Demo系统已实现的声明。新玩法人工试玩待用户确认，详见 [核验记录](../verification/DEMO-LOOP-01_IMPLEMENTATION_CHECKS.md)。

## 组件与入口

| 文件/组件 | 当前职责 |
|---|---|
| scenes/demo/daily_loop.tscn | 新主场景，复用P0占位移动/网格/手动六槽；禁用原障碍块，新增院内竹床碰撞体与操作提示 |
| scripts/demo/loop_rules.gd | 两作物定义、初始各2种子、地图courtyard、8×5格/48像素、96像素范围、起点与安全醒来位置；均切片可调值 |
| scripts/demo/loop_world.gd | 统一日期/模型/位置、完整值快照、严格解码、业务重入保护、候选睡觉结算和持久提交后发布 |
| scripts/demo/loop_store.gd | A/B两槽、schema/checksum验证、暂存读回、安全替换、1份有效备份、显式恢复/损坏证据与提交不明确时核验 |
| scripts/demo/loop_controller.gd | 存档菜单、新游戏覆盖确认、睡觉/退出确认、日期与提示、模型/UI重绑、故障阻止继续及重新读取 |
| scripts/demo/loop_tiles.gd | 原生占位作物成熟标记；不是乡村添色系统 |
| Inventory / FarmModel / PickupModel | 复用原数据与操作校验；新增export/restore值接口，FarmModel可选configure_growth，不配置时原P0地块形状/行为保留 |

Demo只注册chives_seed/carrot_seed及chives/carrot，工具继续用原稳定ID；历史prototype_seed不进入当前运行目录和初始库存。初始地面没有额外物料堆，E拾取逻辑和剩余物/已用ID持久语义保留，并用隔离夹具验证；没有新增采集系统。

## 玩法与输入边界

两种作物均在“有种子＋该晚已浇水”的一次结算后成熟；未浇水不成长/不死亡，先浇后种保留水分，先成长后清水。成熟格近距左键优先收获1份，无需新收获工具；失败保留整株，成功清作物/成长、保留耕地及原水分，两种作物都需再种。原工具选择不自动改变。

点击竹床先检查距离，弹窗确认后才结算。弹窗暂停移动与业务输入并阻止穿透，取消不改变世界；关闭时释放旧移动输入，按住不会连发。只开放Day 1→Day 2，第二天休息显示本阶段结束而不进入第三天。时间不随现实分钟自动推进，金币/体力仍未启用。

## schema 1实际内容

外层为JSON字典：schema=1、slot=a/b、32字符commit标识、world和checksum。checksum是将world中的整数型浮点归一后按稳定键序序列化计算的SHA-256，以兼容Godot JSON读回数字的浮点形式；它用于一致性校验，不提供防作弊或身份认证。

world包含rules=demo_loop_01、slot、day（仅1/2）、map_id=courtyard、player坐标数组、inventory（capacity/有序slots/item_id/quantity/selected）、plots（cell/tilled/seed_id/watered/growth）、ground（剩余items及used_ids）。静态物品Resource、场景节点和UI数量不作为存档内容。

解码先创建隔离候选：校验版本、规则、槽、地图、日期/成长关系、可行走位置、严格数量/容量/堆叠/选择索引、作物类型/重复格子、地面ID/坐标及已用ID。全部通过才替换世界，读取不结算成长、不发初始种子、不重刷地面物。单档最多1MiB，超限/无法读取会阻止覆盖和继续，避免半加载。

## 文件、提交与恢复

默认本机存档在 `D:/farm/userdata/demo-loop-01`：每槽主档slot_a.json/slot_b.json，上次有效备份slot_a.bak.json/slot_b.bak.json；另有各自暂存文件。启动参数 `-- --save-root=D:/farm/...` 仅用于明确的本机测试/启动目录覆写，仍限制在D:/farm下，无C盘回退。对外可移植目录和后续schema迁移另审。

睡觉复制当前完整世界，在候选内推进日期/作物/水分/醒来位置；写临时文件、flush/关闭/读回、校验候选后，保留并核验旧有效主档为备份，再同目录rename替换主档。主档commit匹配才发布新内存/日期。失败前当前世界保持不变；返回结果不明确则锁住业务并核验同一次commit，不盲目再次结算。UI重绑失败会暂停操作、提示读取已提交快照，取消退出后仍回到恢复提示。

读取主档有效时不读暂存文件；主档损坏/丢失且备份有效时只提供显式“恢复备份”。恢复成功才进入世界，损坏主档先以.corrupt-提交ID.json保留原字节；备份同样损坏时阻止继续，不新建空世界覆盖原件。主档token核对能拒绝明显过期写入，当前不支持多进程同时写同槽。

首次新游戏不立即写正式档，首次成功睡觉才保存Day 2早晨；已有槽新游戏需确认，且只在首次成功睡觉时替换。退出/返回菜单不保存当前行动，继续会回到最近一次睡觉后的早晨。第二天收获后重启出现成熟作物、背包未保留那次收获，是恢复原快照，不能把未保存行动当成已持久化。

实际同目录替换与进程中断已按核验记录测试；官方接口行为参考 [DirAccess.rename](https://docs.godotengine.org/en/stable/classes/class_diraccess.html#class-diraccess-method-rename)与 [FileAccess](https://docs.godotengine.org/en/stable/classes/class_fileaccess.html)。这些API和本机测试不等于断电/fsync耐久承诺，也不覆盖坏盘、跨文件系统或所有权限环境。
