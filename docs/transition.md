# Chapter 1 transition test plan

[简体中文](#zh-cn) · [Project overview](../README.md)

Use a separate test slot with a pre-transition backup. Compare against an unmodified transition from the same starting point. See the [technical report](TECHNICAL_REPORT_zh-CN.md) for current results and outstanding checks.

| Starting condition | Expected result after entering the second playthrough |
| --- | --- |
| Owned key | Keep the original quantity without duplicating inventory entries. |
| Previously acquired key absent from inventory | Restore one only with verified acquisition history for this slot and cycle. |
| No acquisition evidence | Do not grant a key, even if the door is open. |
| Owned key and unopened door | Keep the key and leave the door at its default. |
| Open ordinary door, one-way shortcut or keyed door | Retain passage. Verify both collision and appearance after reloading the area. |
| No saved use record | Leave the new playthrough’s default state untouched. |
| Puzzle door or boss fog gate | Match the unmodified game, including puzzle and encounter triggers. |
| Other progression | Leave quests, NPCs, enemies, bosses and checkpoints to the game. |
| Reload or repeat a transition callback | Do not duplicate items or carry data between slots. |

Apply only explicitly selected records. Keep the game’s new inventory entries and unrelated level state intact. Test quitting and reloading before reporting persistence.

<a id="zh-cn"></a>

## 第一章周目切换测试计划

[返回中文首页](../README.zh-CN.md)

以下为回归测试用例，已验证范围见[技术报告](TECHNICAL_REPORT_zh-CN.md)。使用独立测试槽，保留切换前备份。以同一份进度分别运行原版和模组，比较一周目进入二周目后的结果。

| 起始条件 | 预期结果 |
| --- | --- |
| 已持有钥匙 | 数量保持一致，背包条目不重复 |
| 曾获得但已不在背包 | 仅在同一存档和周目有可靠获取记录时恢复一把 |
| 无获取证据 | 即使对应门已开启也不发放 |
| 拿到钥匙但未开门 | 保留钥匙，门沿用原版默认值 |
| 已开启的普通门、单向捷径、带锁门 | 重新加载区域后核对外观、碰撞和实际通行情况 |
| 无使用记录 | 沿用新周目的默认状态 |
| 谜题门或首领雾门 | 谜题和战斗触发与原版一致 |
| 任务、其他角色、敌人、首领和检查点 | 保持原版进度规则 |
| 重复触发或重新载入 | 物品不重复，不影响其他存档槽 |

只合并目标记录，保留原版新增物品和无关关卡数据。退出游戏再进入后，复查背包与门的实际状态。

## 离线接口与接入条件

[入口](../NGPlusShortcutInheritance/Scripts/main.lua)返回一个切换会话。以下示例只处理内存中的数据表。

```lua
package.path = "NGPlusShortcutInheritance/Scripts/?.lua;" .. package.path
local session = require("main")
local token, reason = session.begin(slotId, beforeIncrement, 2, history)
if not token then return nil, reason end
local prepared, status = session.finish(token, slotId, afterReset)
return prepared, status
```

- 调用方在原版递增计数前提供源状态和目标周目，清理后提供同一存档的新状态。取消或读档时调用 `session.cancel()`。返回结果只复制被修改的分区，其他分区与输入共享，按只读处理。
- 可选历史参数为 `{slot=slotId, cycle=1, acquiredKeys={[21061]=true}}`。仅接收同槽、同周目的明确记录。未接入真实获取历史时，以实际背包为依据。钥匙数量取原有数量与新档默认数量的较大值。
- 当前用白名单内的 `used` 标记判断使用情况。独立槽需对照玩家手动开启和剧情自动开启的门，确认能否区分操作者。已观察到一次完整的切换时序和普元寺三扇门的通行结果，其他区域仍需验证。
