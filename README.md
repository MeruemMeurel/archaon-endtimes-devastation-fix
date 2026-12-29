# Archaon – End Times Devastation Fix (Unofficial)

[Download the beta](https://github.com/MeruemMeurel/archaon-endtimes-devastation-fix/releases/tag/v0.1.0-beta.3) · [Workshop description](workshop/description.md) · [Technical diagnosis](DIAGNOSIS.md)

This single-player mod for Total War: WARHAMMER III – Immortal Empires helps Archaon recover credit for provinces assigned to the Vermintide on the **Lord of the End Times** path.

**Experimental beta based on the 9.0.6 scripts. In-game testing is still pending. Back up your save before enabling the mod.**

## Installation

1. Close the game and copy your save outside the game and cloud sync folders. On Windows, check `%APPDATA%\The Creative Assembly\Warhammer3\save_games`. Keep a backup from before the final battle. For the first test, use a campaign that allows manual saves.
2. Browse the local WH3 files in Steam. Copy **one pack at a time** into `data` and enable it in the Mod Manager. Both packs use the same Lua path. No console is required.
3. For a read-only check, start with `archaon_endtimes_devastation_fix_audit.pack`. Load a copy of your save and wait a few seconds. The audit pack only writes diagnostic messages through `out`. With script logging enabled, search the campaign log for `[AEDF]`. This pack shows no dialogs.
4. Exit the game, remove the audit pack and enable `archaon_endtimes_devastation_fix.pack`. Reload your copy. **The main pack can change campaign state automatically.** Wait for notifications to finish before saving to a new slot.

## Province recovery

The mod checks Vermintide devastation when you load a campaign and after Archaon or a direct vassal razes a settlement. It uses the game's own events to update climate, objective progress and bonuses. The original scripts and reward values stay unchanged.

- **Automatic recovery** applies when more than half the regions in the event area are abandoned and each of those counted regions has both Archaon's occupation block and the devastated settlement type. These markers provide indirect evidence that still needs verification in a real save.
- **Manual review** is available when more than half the regions are abandoned but the evidence is inconclusive. The fraction shows ruined regions out of the total. Select the check mark to claim a province for Chaos or the cross to leave it unchanged. Genuine Skaven devastation can appear in the list. Only confirm provinces razed by Archaon or his direct vassals. You can review skipped provinces again on reload.
- A new raze during your turn may open the confirmation dialog directly. Reload during your turn to review uncertain cases from an AI turn.
- The mod skips areas below the threshold, previously credited provinces, mixed or incomplete records, forced Skaven devastation and Thanquol's devastation. Reload after temporary effects expire to scan again. Once Skaven devastation has disappeared, ruins alone cannot establish who razed the province.

### Reading the review screen

The number in each opening prompt counts **candidates awaiting your decision**. Opening the list grants no credit. Provinces with an Archaon occupation block appear first. Those without a block have a separate prompt. Select X at a group prompt to skip that entire group.

During review the camera moves to a ruined settlement. The first fraction shows progress through the group. The Ruins fraction counts abandoned settlements in this area. The camera returns to its starting position after review.

| Settlement status | Meaning |
|---|---|
| Both markers | Archaon's occupation block and the devastated settlement type |
| Archaon block | Occupation block only, which can spread across an area |
| Devastated | Devastated settlement type without the block |
| Ruin | Abandoned with neither marker |
| Settled | Currently occupied |

If you cannot identify a province, skip it. The map and settlement names help you recognize the area, but cannot prove who razed it.

Winning the Vermintide battle may allow a later ownership change to trigger a reassessment. The scripts do not guarantee that victory will restore every province. Reaching eight provinces completes one of the long victory objectives.

## In-game test checklist

- Record the game build, active mods, starting counter and faction leader bonuses. Check Obsidian Peaks and a province devastated by the Skaven themselves.
- Test both confirmation and cancellation. Confirm that a recovered province switches to Chaos and the counter increases by one. Check for +2 percentage points of ward save for the faction leader's army, −2% upkeep and +2% income from razing, looting and sacking.
- Save to a new slot, reload twice and end the turn. Test direct and vassal razes, the 8/8 threshold and the final battle. Compare with a campaign without the crisis.
- If anything goes wrong, exit without saving. Disable the mod and restore your backup to undo the test. Removing the mod does not reverse saved conversions. Compatibility with other mods that change crises, devastation, objectives or the UI remains unverified.

## Build and offline tests

Use Python 3 and a separate checkout of the [9.0.6 dump](https://github.com/Shazbot/WH3-Dump/tree/ca81f8b34baa6d0ae277197497ec29162ac58b41) with its script directory available. Run these commands from the repository root.

```sh
python build.py
python -m pip install lupa
python tests/run.py /path/to/WH3-Dump
```

The build produces two uncompressed PFH5 Mod packs in `dist`. Tests run the packed Lua code under Lua 5.1 with the original devastation manager and Archaon narrative script. They simulate the engine, UI, events and Vermintide data. Coverage includes thresholds, allies and vassals, missing or foreign records, manual choices, bonuses, repeated recovery, objective completion and audit mode. Pack loading, save persistence and dialog rendering still require in-game testing.

After in-game testing, use only the main pack and matching PNG in `dist` for the Workshop. The artwork source is in `workshop/cover.svg`.
