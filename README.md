# Wuchang · NG+ Shortcut Inheritance

[简体中文](README.zh-CN.md) · [Technical report in Chinese](docs/技术报告.md) · [Transition tests](docs/transition.md) · [MITNC-1.0 (MIT + NO CLAUDE)](LICENSE)

**0.3.0-test · Story-first rules.** This UE4SS for WFF mod merges selected local records only after the native reset from a completed first playthrough to cycle 2. Keep a pre-transition backup and use a separate test slot. Early traversal can still affect story order.

The chapter files cover 4 doors, 1 ladder, 3 platforms and 6 external controls. Chapters 3–5 have no approved entries. Shrines, keyed doors, bridges, quest flags and checkpoints remain under game control. The old Puyuan caption is inactive.

## 0.3.0-test results

On December 22, 2026, **all 14 shortcut records matched the completed first playthrough** across consecutive NG+ autosaves on Xbox PC (WinGDK). While the player was still in Chapter 1, the save already recorded the Chapter 2 Mort Grotto ladder as lowered, the wooden lift at the lower landing and both call levers as unlocked.

This run verified reset order and save writes. Reloading after a restart, using the shortcuts in person and checking NPC story progression remain open. See the [test record in Chinese](docs/技术报告.md#test-030-story).

## Where to find all 14 shortcuts and controls

The mod carries over used doors, lowered ladders, the floor where each lift stopped and unlocked call levers. Each lift counts as three entries because its two levers are tracked separately. Missing records keep their normal starting state.

**Set the map to north up.** Distances below are approximate horizontal offsets between map markers. Heights are listed separately. Use shrines as reference points and allow for bends in the path. If you have already collected an item, check the nearby ladders, doors and elevation instead. These locations have been checked against map data and still need a full in-game walkthrough.

**World coordinates** come from Wuchang Minimap markers in game units (about 100 units per metre). X increases northward, Y eastward and Z upward. Lift coordinates mark the lower landing even when the platform is upstairs. Check Z to distinguish the call levers.

### Chapter 1 · Four doors north of Shu Sanctum

Use the **Shu Sanctum shrine** as your reference. The two eastern doors line up almost directly north and south of each other. Check their height before looking for the nearby items.

| Location | World coordinates | How to recognize it |
|---|---|---|
| Low door beside a ladder | `X 33183.38`<br>`Y 4998.26`<br>`Z 58.40` | About 142 m north and 8 m east of the shrine, 12 m below it. A ladder sits just 6 m southeast of the door. Look for Growing Red Mercury to the north and a Steamed Bunny Bun to the south. This is the only one of the four below the shrine. |
| Door north of the Purple Camellia and Steamed Bunny Bun | `X 30512.74`<br>`Y 7682.21`<br>`Z 2412.87` | About 115 m north and 34 m east of the shrine, 12 m higher. The camellia is south and slightly west of the door, the bun south and slightly east. The nearest ladder on this level is about 15 m northeast. |
| Door by the Kong Wine | `X 31996.79`<br>`Y 11873.64`<br>`Z 2438.09` | About 130 m north and 76 m east of the shrine, 12 m higher. The wine is about 5 m northwest of the door. From the Annalum shrine, look about 115 m west and slightly south at almost the same elevation. |
| High door near the Divination Crescent | `X 27779.55`<br>`Y 12168.50`<br>`Z 3325.48` | About 88 m north and 79 m east of Shu Sanctum, 21 m higher. This door is 42 m south of the Kong Wine door and about 9 m above it. The Divination Crescent is about 18 m southwest of the door, near a Purple Camellia. |

### Chapter 1 · Two underground wooden lifts

The shafts are about 280 m apart. The lift near Lu Mansion has call levers on opposite sides of the shaft. The two levers near Mercury Workshop almost overlap on the map.

| Location | World coordinates | How to recognize it |
|---|---|---|
| Lift northeast of Lu Mansion | `X 11887.39`<br>`Y -18679.62`<br>`Z -7113.91` | The lower landing is about 71 m east and 61 m north of the Lu Mansion shrine, 77 m below it. From the Doomwillow Beach shrine, look 116 m north and 23 m east. A Faint Red Feather marks the northwest side of the shaft. |
| Lu Mansion lift · lower lever | `X 11676.16`<br>`Y -18287.34`<br>`Z -7103.69` | About 4 m southeast of the shaft, level with the lower landing. Look on the east side. |
| Lu Mansion lift · upper lever | `X 11725.26`<br>`Y -19610.88`<br>`Z -5125.21` | About 20 m above the lower lever and 9 m west of the shaft, slightly to the south. The two levers are about 13 m apart on the map. |
| Lift northeast of Mercury Workshop | `X 20336.97`<br>`Y 8418.11`<br>`Z -3594.65` | The lower landing is about 29 m east and 21 m north of the Mercury Workshop shrine, 20 m below it. A Raven Pill lies about 13 m west on this level, with a ladder northwest of the shaft. |
| Mercury Workshop lift · lower lever | `X 20181.78`<br>`Y 7848.16`<br>`Z -3584.66` | About 6 m west and slightly south of the shaft, on the Raven Pill level. The pill is about 7 m west of the lever. |
| Mercury Workshop lift · upper lever | `X 20098.94`<br>`Y 7847.07`<br>`Z -1637.00` | Also about 6 m west and slightly south of the shaft, 20 m above the lower lever and roughly level with the shrine. The two markers are less than a metre apart in plan view. |

### Chapter 2 · Mort Grotto ladder and lift

Use the **Mort Grotto shrine** as your reference. Both shortcuts are northeast of it and about 13–14 m lower. The Cloudspire City shrine looks close on the map but is about 100 m above them.

| Location | World coordinates | How to recognize it |
|---|---|---|
| Lowerable ladder by the Fire Pot | `X 45964.10`<br>`Y -45365.85`<br>`Z 3938.84` | About 93 m north and 71 m east of the shrine. Look for a Fire Pot 8 m due west of the ladder and a Steamed Bunny Bun 11 m northwest, both at the same height. The ladder carries over if you lowered it. |
| Wooden lift by the Mind Lotus Seed | `X 48420.34`<br>`Y -47764.87`<br>`Z 4060.00` | The lower landing is about 118 m north and 47 m east of the shrine. It is about 34 m northwest of the ladder at almost the same elevation. The seed is about 5 m east of the shaft. |
| Mort Grotto · lower lever | `X 47522.68`<br>`Y -47437.71`<br>`Z 3998.02` | About 10 m southeast of the shaft on the Mind Lotus Seed level. From the seed, look about 8 m south and slightly west. |
| Mort Grotto · upper lever | `X 47953.20`<br>`Y -48348.38`<br>`Z 7350.46` | About 7 m southwest of the shaft and 34 m above the lower lever. A Niter Fire Pot about 5 m southeast of the lever marks the upper landing. |

## Settings and testing

Use the new [settings](NGPlusShortcutInheritance/Scripts/shortcut_settings.lua) and all chapter modules together. Restart the game after changes. Switch `doors`, `ladders`, `lifts` and `controls` independently. The experimental `keys` option defaults to off. It carries only the held Lightzen Key, leaving its door for manual interaction. Acquiring the same key again in-game remains untested.

Use F10 and `ngplus_shortcut_status eligible` to inspect all eligible local fields. The original Chapter 1 diagnostic list includes excluded doors. Check UE4SS.log for full output. See the [test plan](docs/transition.md) for in-game verification.

## Special Thanks

Thank you to **Sennek**, creator of [Wuchang Minimap](https://www.nexusmods.com/wuchangfallenfeathers/mods/420). Its maps, shrine markers and item locations helped us identify the shortcuts and distinguish the landings. The minimap is optional. Shortcut Inheritance runs independently.
