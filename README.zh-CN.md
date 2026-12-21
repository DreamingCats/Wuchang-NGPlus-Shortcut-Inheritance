# 明末 · NG+ 捷径继承

[English](README.md) · [技术报告](docs/TECHNICAL_REPORT_zh-CN.md) · [验收计划](docs/transition.md#zh-cn) · [MITNC-1.0 (MIT + NO CLAUDE)](LICENSE)

独立 Lua 模组，不依赖四世轮回。**仅在一周目进入二周目时继承第一章的指定门和钥匙。提前通行可能改变剧情触发顺序，请保留切换前的结局存档。**

- 只延续白名单内有 `used` 记录的普通门、单向捷径和带锁门。其他门沿用新周目默认状态。
- 保留切换时仍持有的目标钥匙。持有钥匙不会自动开门，开门记录也不会补发钥匙。
- 谜题门、首领雾门、其他机关与剧情进度沿用原版规则。

**0.2.2-test 接入一周目到二周目的自动继承，实机验收中。** 使用独立测试槽并保留结局备份。只在见证已通关的 1→2 切换、原版重建和清理物品后，等待同一世界的 TradeComponent.NGPUpdate 返回，在原主档执行器上合并，不监听全局保存。普通读档不补发。仅处理有 used 记录的目标门及当前持有的五种目标钥匙。无法据此区分剧情自动开门。字幕保持关闭。看日志区分 armed、captured、native reset complete、item cleanup complete、trade reset complete 和 executor verified，最后仍要确认落盘和通行。

在本仓库根目录用 Lua 5.3 以上版本或 Fengari 运行 `lua tests/transition.lua`。测试数据全部为模拟数据。

[切换会话](NGPlusShortcutInheritance/Scripts/shortcut_session.lua) · [第一章继承规则](NGPlusShortcutInheritance/Scripts/shortcut_chapter1.lua) · [模拟测试](tests/transition.lua)

## 简体中文提示原型

[文本模块](NGPlusShortcutInheritance/Scripts/shortcut_text.lua)在一周目启用继承功能时给「新的挑战」追加说明。二周目只有同一存档确认继承并打开普元寺目标门后，才替换对应字幕。原配音保持不变。

`lua tests/text.lua` 运行模拟回调测试。当前入口仅提供 `installTextHooks(getState)`，不会自行注册。实际状态读取与游戏内显示待验证。

## F10 只读查询

一周目也可查询。命令本身只读。首次神龛前可按存档地图或已加载门识别第一章。

模组入口由 UE4SS 加载后，在游戏控制台输入以下命令。已在一周目确认四条命令写入日志。新版屏幕提示仍待实机确认。

| 命令 | 输出 |
| --- | --- |
| `ngplus_shortcut_status` | 周目、章节、第一章门使用记录与实时可读数量 |
| `ngplus_shortcut_status pyuan` | 普元寺三扇门的逐门状态，含已知关联钥匙编号 |
| `ngplus_shortcut_status all` | 第一章白名单中全部 23 扇门的逐门状态 |
| `ngplus_shortcut_status help` | 所有可用的区域参数 |

区域参数不区分大小写。回车后收起控制台查看屏幕提示。普通查询请求显示 15 秒，全章详情 25 秒，下一次查询复用同一条消息。游戏版本可能不显示调试消息。完整结果始终写入 `UE4SS.log`，搜索 `[NG+ Shortcuts]`。最后一行的 `screen=` 和 `console=` 分别记录屏幕和控制台调用情况，调用成功也可能没有可见文字。

命令仅读取当前游戏状态，按需查询，不轮询、不重载、不触发继承。

- 章节优先取当前世界名。无法识别时使用存档的重生章节并注明来源。其他章节暂不列门。
- 保存列为进程中存档执行器的 `statu_use`，实时列为已加载对象的 `Used`。`used` 和 `unused` 表示使用标记，不保证实际通行。
- 无记录表示返回空字符串。`?` 表示无法读取、未加载或状态未识别。关联钥匙编号不表示已持有。

[命令实现](NGPlusShortcutInheritance/Scripts/shortcut_console.lua) · [共享门目录](NGPlusShortcutInheritance/Scripts/shortcut_catalog.lua) · [模拟测试](tests/console.lua)

在仓库根目录运行 `lua tests/console.lua`。
