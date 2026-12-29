# Archaon – End Times Devastation Fix (Unofficial)

[Download the beta](https://github.com/MeruemMeurel/archaon-endtimes-devastation-fix/releases/tag/v0.1.0-beta.5) · [Test and release checklist](workshop/TESTING.md) · [Workshop description](workshop/description.md) · [Technical diagnosis](DIAGNOSIS.md)

This single-player mod for Total War: WARHAMMER III – Immortal Empires helps Archaon recover credit for provinces assigned to the Vermintide on the **Lord of the End Times** path.

**Experimental beta based on the 9.0.6 scripts. In-game testing is still pending. Back up your save before enabling the mod.**

## Installation

1. Close the game and copy your save outside the game and cloud sync folders. On Windows, check `%APPDATA%\The Creative Assembly\Warhammer3\save_games`. Keep a backup from before the final battle. For the first test, use a campaign that allows manual saves.
2. Browse the local WH3 files in Steam. Copy **one pack at a time** into `data` and enable it in the Mod Manager. Both packs use the same Lua path. No console is required.
3. For a read-only check, start with `archaon_endtimes_devastation_fix_audit.pack`. Load a copy of your save and wait a few seconds. The audit pack only writes diagnostic messages through `out`. With script logging enabled, search the campaign log for `[AEDF]`. This pack shows no dialogs.
4. Exit the game, remove the audit pack and enable `archaon_endtimes_devastation_fix.pack`. Reload your copy. **The main pack can change campaign state automatically.** Wait for notifications to finish before saving to a new slot.

## Province recovery

The mod checks Vermintide devastation when you load a campaign and after Archaon or a direct vassal razes a settlement. It uses the game's own events to update climate, objective progress and bonuses. The original scripts and reward values stay unchanged.

- **New razes** are recorded by region while the main pack and the Lord of the End Times path are active. The record stores the faction and its relationship to Archaon at that moment. Becoming a vassal later does not change past credit. Reoccupation clears the record.
- **Automatic recovery** requires more than half of all regions in the event area to be abandoned with qualifying evidence. A recorded raze by Archaon or a direct vassal qualifies. For older ruins without a record, the mod requires both the occupation block and the devastated settlement type. A known third-party raze takes precedence over indirect markers.
- **Manual review** covers uncertain cases where a qualifying majority is still possible. Genuine Skaven devastation can appear in the list. Only confirm provinces razed by Archaon or his direct vassals.
- The mod skips areas below the threshold, previously credited provinces, mixed or incomplete devastation records, forced Skaven effects and Thanquol's devastation. After temporary effects expire, reopen the review to scan again. The mod only converts areas still assigned to the Vermintide.

### Using the side panel

On your turn, choose **The End Times** below the top-left campaign menu. The overview shows the total credited by the narrative, including provinces beyond the objective target. It reads ward save, upkeep and income modifiers from the active Lord of the End Times effect bundle. These are the contributions from this mechanic alone. If a value cannot be read with a positive count, the panel shows **Unavailable**.

Opening the overview does not grant credit. Choose **Review provinces** to scan again and resume manual prompts. The opening group count shows candidates awaiting review. Provinces with partial evidence appear first. Provinces without evidence only appear when you explicitly choose **Review provinces**. A province with a single blocked settlement and several ordinary ruins is still uncertain. If you did not raze a strict majority after taking the path, skip or exclude it.

- **Credited provinces** lists every province in the original narrative's saved list.
- **Raze history** shows the newest recorded razes first, with turn, settlement and faction. History starts when you enable this version on the destruction path. The historical log survives reoccupation. The current attribution resets on reoccupation.
- **Exclude until restored** keeps a province out of both automatic and manual recovery, including after reload. **Restore all excluded provinces** clears those exclusions. Select **Review provinces** to run a fresh scan.

- **Review** opens a group. **Skip group** leaves the whole group unchanged.
- Click a settlement row to center the camera. You can also move the camera and click the map outside the panel. Selecting a settlement does not grant credit.
- **Claim** converts the displayed province to Chaos. **Next** leaves it unchanged and continues. The first fraction shows progress through the group. The Ruins fraction counts abandoned settlements.
- **Skip for now** closes the panel and suspends manual prompts until you choose **The End Times → Review provinces**. The pause is saved with the campaign. Tracking and automatic recovery continue. Reopening starts a fresh scan. Closing the review restores the starting camera position.

| Settlement status | Meaning |
|---|---|
| Archaon | Recorded raze by Archaon's faction |
| Direct vassal | Recorded raze by a direct vassal at the time |
| Other faction | Recorded raze by another faction |
| Both markers | Archaon's occupation block and the devastated settlement type |
| Archaon block | Occupation block only, which can spread across an area |
| Devastated | Devastated settlement type without the block |
| Ruin | Abandoned with neither marker |
| Settled | Currently occupied |

If you cannot identify a province, skip it. The map and settlement names help you recognize the area, but cannot prove who razed it.

Winning the Vermintide battle may allow a later ownership change to trigger a reassessment. The scripts do not guarantee that victory will restore every province. Reaching eight provinces completes one of the long victory objectives.

## In-game test checklist

- Record the game build, active mods, starting counter and faction leader bonuses. Check Obsidian Peaks and a province devastated by the Skaven themselves.
- Test map clicks, settlement rows, pausing, saving and reopening through The End Times. Test both Claim and Next. Confirm that a recovered province switches to Chaos and the counter increases by one. Check for +2 percentage points of ward save for the faction leader's army, −2% upkeep and +2% income from razing, looting and sacking.
- Save to a new slot, reload twice and end the turn. Test direct and vassal razes, the 8/8 threshold and the final battle. Compare with a campaign without the crisis.
- If anything goes wrong, exit without saving. Disable the mod and restore your backup to undo the test. Removing the mod does not reverse saved conversions. Compatibility with other mods that change crises, devastation, objectives or the UI remains unverified.

## Build and offline tests

Use Python 3 and a separate checkout of the [9.0.6 dump](https://github.com/Shazbot/WH3-Dump/tree/ca81f8b34baa6d0ae277197497ec29162ac58b41) with its script directory available. Run these commands from the repository root.

```sh
python build.py
python -m pip install lupa
python tests/run.py /path/to/WH3-Dump
pwsh -File tests/emblem.ps1
```

The build produces two uncompressed PFH5 Mod packs in `dist`. Tests run the packed Lua code under Lua 5.1 with the original devastation manager, Archaon narrative and Vermintide eligibility function. They simulate the engine, UI, event delivery and campaign data. A four-region test compares the third raze with and without the crisis. Coverage includes thresholds, allies and vassals, missing or foreign records, manual choices, bonuses, repeated recovery, objective completion and audit mode. Pack loading, save persistence and dialog rendering still require in-game testing.

The menu uses the game’s faction emblem and objective check mark. The [Workshop checklist](workshop/TESTING.md) explains how to copy an unchanged preview from your own game files. No game textures are distributed with these packs. See the [draft QA report](workshop/CA-REPORT.md) for reproduction steps.
