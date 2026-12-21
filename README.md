# Wuchang · NG+ Shortcut Inheritance

[简体中文](README.zh-CN.md) · [Technical report in Chinese](docs/TECHNICAL_REPORT_zh-CN.md) · [Transition tests](docs/transition.md) · [MITNC-1.0 (MIT + NO CLAUDE)](LICENSE)

Keep selected door records and keys still in your inventory when starting New Game Plus in *WUCHANG: Fallen Feathers*. This standalone Lua mod covers Chapter 1 on the first transition only. It has no dependency on Four Cycles of Samsara. **Early access to shortcuts may change the order of story events. Keep a backup of your completed first playthrough.**

- Carry over recorded use of ordinary doors, one-way shortcuts and keyed doors.
- Preserve acquired keys separately. Owning a key never unlocks an unopened door.
- Leave puzzle doors, boss fog gates, other mechanisms and story progress to the game.

**0.2.2-test enables experimental transition hooks.** Keep a backup and use a separate test slot. A witnessed finished cycle 1 to cycle 2 transition, native reset, item cleanup and matching save executor are required before merging the door records and held keys after TradeComponent.NGPUpdate in the same world. Ordinary loads do not grant items. A use record alone cannot confirm who opened a door. Text changes remain disabled. Verify persistence and collision in game.

Run `lua tests/transition.lua` from this repository with Lua 5.3+ or Fengari. The [session](NGPlusShortcutInheritance/Scripts/shortcut_session.lua) accepts in-memory snapshots. The [Chapter 1 policy](NGPlusShortcutInheritance/Scripts/shortcut_chapter1.lua) handles the merge. Tests use synthetic data.

## Simplified Chinese UI prototype

The optional [text adapter](NGPlusShortcutInheritance/Scripts/shortcut_text.lua) appends a guide notice when inheritance is enabled. It changes one subtitle only after the host confirms that the matching door was inherited and is open in the active slot. Audio is unchanged. Run `lua tests/text.lua` for the mock callback tests. Registration is opt-in and has not been verified in the game.

## Read-only F10 command

The entry point registers `ngplus_shortcut_status` when UE4SS provides console commands. Use `ngplus_shortcut_status all` for the 23 Chapter 1 doors, `ngplus_shortcut_status pyuan` for the three temple doors, or `ngplus_shortcut_status help` for area codes. Output uses Simplified Chinese and is mirrored to the UE4SS log.

The command compares the save executor’s use flags with loaded actors on demand. A missing value does not establish that a door is closed. Other chapters show no door list. Run `lua tests/console.lua` to test with mocks. The original four queries were verified in the log during a first playthrough. Close the console after Enter to check the experimental screen message (15 seconds, or 25 for all). Search UE4SS.log for [NG+ Shortcuts] to see the full report and independent screen= and console= diagnostics. A successful call does not guarantee visible text.
