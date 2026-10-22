# DEMO-COLOR-01｜用户512素材修订核验

日期：2026-10-22（Asia/Shanghai）。基线60af35db735d8936c098ec1e24cb02b0f2251712，活动分支feat/demo-color-01；main和远端PR均未修改。本轮沿用户提出重画后上传替换素材的上下文接入本地并生成可审阅Windows包，不批准合并或代签用户试玩。

## 变更

用户“我这次的画布尺寸是512*512的”附两PNG。两图512×512/RGBA/透明背景，线稿范围(132,167,178,176)，色块(135,170,172,170)，共用中心(221,255)。共用方形取景(130,164,182,182)留抗锯齿余量，显示到原48×48世界像素；原图不裁剪/重绘/改色，附件文件名和字节保持，摘要见[来源](../../resources/demo/color/SOURCES.md)。旧两PNG原字节保留。

color_tiles改用新纹理；field_ink按textureSize读取实际纹理尺寸，替代1024硬编码并更新取景；导出显式列表使用新素材。连续底面土色、3秒Tween、成功收获触发、规则/库存/存档/碰撞/镜头/日期无改动。

## 本轮真实验证

证据：D:/farm/artifacts/DEMO-COLOR-01-ART-REV-20261022-01。使用既有Godot 4.7.2/GDScript/Compatibility，GPU AMD Radeon(TM) 780M，无安装。测试档和运行环境均隔离在本证据目录。

| 范围 | 本轮结果 |
|---|---|
| 原图 | PNG完整解码/512尺寸/RGBA/透明背景/共同取景与原字节SHA-256通过，asset_checks.json |
| 引擎 | import-01通过；实际场景scene-01既有21项通过 |
| 导出 | build-01启动及Windows Debug/Release导出通过 |
| 导出资源 | pack-01两包各14项通过，确认新素材存在并实际实例化36格材质 |
| GPU观察器 | render-01既有5项通过：两格真实收获前/中/后、邻格不误染、相邻已恢复格无纸缝、完成值1；人工查看实际after.png，轮廓完整可辨；属于技术视觉复核 |
| 原生Release | native-release-02两个独立EXE进程/16项通过：正常键鼠种植→睡觉→收获墨洇→再次睡觉至Day 3→关闭→重启保色；重启与终点不写盘，正常退出无运行时错误 |
| 包 | Debug/Release各6文件与两个ZIP，CRC/逐文件摘要及受测EXE/PCK一致性通过 |
| 保护 | baseline.json与final_checks.json记录范围外版本文件、用户档、旧交付摘要/集合对照；旧素材留存 |

## 失败与限制

native-release-01首次真实窗口响应正常，但SetCursorPos被当前权限拒绝，首个菜单点击前失败；证据及failure.json保留。只对同一按PID确认的游戏窗口申请受控键鼠运行权限后，native-release-02新隔离目录重试通过，不覆盖失败。编辑器导入自动生成两个原本未跟踪的故障夹具UID，仅移除这两个新生成旁文件，其余测试不变。

本轮未重跑88项模型、旧14组682项回归或真实进程崩溃边界；业务/存档代码无变更，它们仍是原实现历史证据。未重跑Debug原生键鼠，不把GPU观察器称为Debug独立EXE验证。启动器沿用原件/静态核验，原生测试用相同EXE/PCK与等价D盘隔离环境，不称启动器双击实测。未测性能/精确3秒计时/多设备/长期稳定性或未实现系统；仓库无CI，不称CI通过。

## 交付与停止点

新包D:/farm/artifacts/DEMO-COLOR-01-ART-REV-20261022-01/delivery，启动release/Launch-FarmStory.cmd；默认仍读写原D:/farm/userdata/demo-color-01，测试未触碰该用户目录。原目录、旧包与旧证据保留。所有源码/产物摘要见artifact_manifest.json。

本地修改供审阅，未提交/推送/更新远端PR #19，PR #16/#11不改，不合并。user_playtest=pending，reviewer/reviewed_at/approval_evidence=null，不开始后续系统。
