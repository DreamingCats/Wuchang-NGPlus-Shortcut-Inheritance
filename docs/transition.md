# Chapter 1–5 transition test plan

[简体中文](#zh-cn) · [Project overview](../README.md)

## 0.3.0-test checklist · December 22, 2026

- [x] Confirm the native reset finished before the mod applied the 14 records. Compare the main save and its backup with the source across consecutive autosaves.
- [x] Check all four Mort Grotto records while the player is still in Chapter 1.
- [ ] Restart the game and reload before using the shortcuts. Compare the records again.
- [ ] Walk through the four doors, climb the ladder and call and ride all three lifts from both landings. Save and reload after moving each lift.
- [ ] Compare NPC encounters, summon availability and shrine destinations with an unmodified run from the same save.

The remaining tables describe regression cases. See the [observed results](技术报告.md#test-030-story) for this build.

Use a separate test slot with a pre-transition backup. Compare against an unmodified transition from the same starting point. See the [technical report](技术报告.md) for current results and outstanding checks.

| Starting condition | Expected result after entering the second playthrough |
| --- | --- |
| Lightzen Key | Off by default. Test opt-in, manual opening, then normal acquisition and reload. |
| Previously acquired key absent from inventory | Restore one only with verified acquisition history for this slot and cycle. |
| No acquisition evidence | Do not grant a key, even if the door is open. |
| Owned key and unopened door | With opt-in enabled, keep the Lightzen Key and leave its door at the native default. |
| Open allowlisted door or one-way shortcut | Retain passage. Verify both collision and appearance after reloading the area. |
| Foyuan bridge and all keyed doors | Keep the new game defaults even if previously used. |
| Lowered ladder | Climb from below before and after reloading. Verify a fixed ladder stays unchanged. |
| Upper or lower lift stop | Check the platform before calling it, operate both controls and ride in both directions. Reload and verify the new stop. |
| Missing or unknown mechanism state | Keep native defaults. Do not infer a control unlock from a platform position. |
| No saved use record | Leave the new playthrough’s default state untouched. |
| Puzzle door or boss fog gate | Match the unmodified game, including puzzle and encounter triggers. |
| Other progression | Leave quests, NPCs, enemies, bosses and checkpoints to the game. |
| Reload or repeat a transition callback | Do not duplicate items or carry data between slots. |

Apply only explicitly selected records. Keep the game’s new inventory entries and unrelated level state intact. Test quitting and reloading before reporting persistence.

<a id="zh-cn"></a>

## 五章周目切换测试计划

[返回中文首页](../README.zh-CN.md)

### 0.3.0-test 验收进度 · 2026-12-22

- [x] 确认原版初始化完成后再合并。连续自动保存后，主档及备份与源档逐项对照均为 14/14。
- [x] 角色仍在第一章时，确认寄死窟四项已落盘。
- [ ] 完全退出游戏并重启，使用捷径前重新核对这 14 项。
- [ ] 实地通过四扇门、攀爬活动梯，从两端分别呼叫并乘坐三台电梯。改变停靠层后保存、重载并复查。
- [ ] 从相同源档对照原版路线，核对 NPC 会面、召唤资格及神龛传送列表。

以下为回归测试用例，已验证范围见[技术报告](技术报告.md)。使用独立测试槽，保留切换前备份。以同一份进度分别运行原版和模组，比较一周目进入二周目后的结果。

| 起始条件 | 预期结果 |
| --- | --- |
| 禅院钥匙 | 默认不发。开启后手动开门，回原获取点验证正常获取、提示、数量和重载 |
| 曾获得但已不在背包 | 仅在同一存档和周目有可靠获取记录时恢复一把 |
| 无获取证据 | 即使对应门已开启也不发放 |
| 拿到钥匙但未开门 | 仅实验项开启时保留禅院钥匙，门沿用原版默认值 |
| 白名单内已开启的普通门、单向捷径 | 重新加载区域后核对外观、碰撞和实际通行情况 |
| 佛源镇反向吊桥 | 与原版对照，两种源档均不得提前开启 |
| 已放下梯子 | 从下方实爬，重载后复测，并以固定梯子对照 |
| 电梯停靠与外部拉杆 | 呼叫前确认初始停靠层，再从两端呼叫、上下乘坐、重载并核对新位置 |
| 机关缺失或异常 | 保留新档默认值，不用停靠层推导拉杆状态 |
| 无使用记录 | 沿用新周目的默认状态 |
| 谜题门或首领雾门 | 谜题和战斗触发与原版一致 |
| 任务、其他角色、敌人、首领和检查点 | 保持原版进度规则 |
| 重复触发或重新载入 | 物品不重复，不影响其他存档槽 |

只合并目标记录，保留原版新增物品和无关关卡数据。退出游戏再进入后，复查背包与门的实际状态。

## 保守名单回归

检查 `ngplus_shortcut_status eligible` 的跨章字段。分别核对第 2 章竖井、第 3 章年岁长附近门、第 4 章全部门、第 5 章全部平台 未提前启用。确认首领战前不出现战后神龛，传送列表与相同进度的原版一致。先在未开门时测试重复获取，再用另一份副本先开锁后领取，核对奖励、提示、地面物件、背包、任务及重载结果。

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
- 可选历史参数为 `{slot=slotId, cycle=1, acquiredKeys={[21069]=true}}`。仅接收同槽、同周目的明确记录。未接入真实获取历史时，以实际背包为依据。仅在实验项开启时补足到一把，新档已有时不追加。
- 当前用白名单内的 `used` 标记判断使用情况。独立槽需对照玩家手动开启和剧情自动开启的门，确认能否区分操作者。已观察到一次完整的切换时序和普元寺三扇门的通行结果，其他区域仍需验证。
