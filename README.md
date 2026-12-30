# Archaon – End Times Devastation Fix (Unofficial)

[Test Beta 12 Lite](https://github.com/MeruemMeurel/archaon-endtimes-devastation-fix/releases/tag/v0.1.0-beta.12) · [Test and release checklist](workshop/TESTING.md) · [Workshop description](workshop/description.md) · [Technical diagnosis](DIAGNOSIS.md)

In Total War: WARHAMMER III, the Vermintide can get credit for provinces you raze as Archaon. That can leave your long victory counter at 0/8. This mod helps you recover those provinces in single-player Immortal Empires after you choose **Lord of the End Times**.

**Avoid the Beta 9 and 10 menu builds.** A crash after loading is under investigation. Beta 12 Lite is an experimental test build based on the 9.0.6 scripts. Test on a copy of your save.

## Beta 12 Lite

Close the game. Move every previous copy of this mod out of the data folder, including renamed copies and the audit pack. Install only `archaon_endtimes_devastation_fix_lite.pack`. Enable it in the launcher. Compare the same backed-up save with the mod disabled and with Lite alone. Select a lord and check the long victory objective. Exit without overwriting the original.

Lite schedules the first scan ten seconds after the loading screen closes. It tracks new razes immediately. Automatic recovery can change campaign state. Ambiguous and previously excluded provinces stay unchanged.

Lite has no custom button, panel, camera movement or model refresh. It leaves occupation locks to the game, so inhabited towns may still show chains. It cannot undo changes already saved. The full interface instructions below apply to earlier versions.

## Earlier builds and development testing

1. Close the game and copy your save outside the game and cloud sync folders. On Windows, check `%APPDATA%\The Creative Assembly\Warhammer3\save_games`. Keep a backup from before the final battle. For the first test, use a campaign that allows manual saves.
2. Browse the local WH3 files in Steam. Copy **one pack at a time** into `data` and enable it in the Mod Manager. Both packs use the same Lua path, so they can't run together. You don't need a console.
3. For a read-only check, start with `archaon_endtimes_devastation_fix_audit.pack`. Load a copy of your save and wait a few seconds. The audit pack runs silently and writes messages through `out`. If you've enabled script logging, search the campaign log for `[AEDF]`.
4. Exit the game, remove the audit pack and enable `archaon_endtimes_devastation_fix.pack`. Reload your copy. **The main pack can change campaign state automatically.** Wait for notifications to finish before saving to a new slot.

## Language

The panel reads the game's translated labels to identify your interface language. It supports English, Italian, French, German, Spanish, Czech, Korean, Polish, Brazilian Portuguese, Russian, Simplified Chinese, Traditional Chinese and Turkish. If the labels are missing or ambiguous, the mod uses English for its own messages.

The game supplies settlement, province and faction names, along with standard labels and compatible bonus descriptions. The mod supplies its own prompts. Switching languages preserves your history and exclusions.

## Occupied settlements

The main pack removes Archaon's ruins lock from inhabited towns in provinces devastated by Lord of the End Times. It checks when you load a save, review provinces or trigger new devastation. This check leaves ownership, buildings, climate and province credit alone.

## Province recovery

The mod checks provinces assigned to the Vermintide when you load a campaign and after Archaon or a direct vassal razes a settlement. It uses the game's own events to update the climate, objective and bonuses. It leaves the original scripts and reward values alone.

For a province to count automatically, Archaon or his direct vassals must have razed more than half the regions in the event area. In a four-region area, that means three. Here's how the mod checks each ruin.

- While the main pack and the destruction path are active, the mod records who razed each settlement. A vassal's raze counts if they were a direct vassal at the time. A later treaty doesn't change that record.
- For older ruins, the mod looks for both Archaon's occupation block and the devastated settlement type. If the record says another faction razed the settlement, that record takes precedence.
- If a majority is still possible but the evidence is incomplete, you can review the province. A single blocked settlement and several ordinary ruins leave room for doubt. Some of those ruins may be the Skaven's work.

The mod only converts areas still assigned to the Vermintide. It skips areas below the threshold, provinces you've already earned, mixed or incomplete devastation records, forced Skaven effects and Thanquol's devastation. When temporary effects expire, reopen the review to check again.

Winning the final Vermintide battle may let the game reassess a province the next time it changes hands. Victory alone may leave some provinces unchanged. Eight credited provinces complete one of the long victory objectives.

### Using the panel

The panel opens below the default position of **The End Times** once the initial scan finishes. If the panel would extend past the edge of the screen, it shifts inward.

If a ruined settlement looks empty, try **Refresh ruin models** on a copy of your save. This experimental command asks the game to reapply its devastated state to qualifying ruins, including ones already visible. The list shows which settlements received the request. Only the game can show whether the models reappeared.

The command requires an abandoned settlement with both Archaon's occupation block and the devastated settlement type. It skips areas assigned to other devastation mechanics and ruins recorded as another faction's work. It doesn't reset settlement types or award points.

On your turn, open **The End Times** below the top-left campaign menu. You can check your total here even after you've reached eight provinces. The panel shows how much Lord of the End Times contributes to ward save, upkeep and income. If you've earned at least one province and the panel can't read a bonus from the active effect bundle, it shows **Unavailable**.

**Credited provinces** lists the provinces the game has counted. **Raze history** shows the newest razes first, with the turn, settlement and faction. History starts when you enable this version on the destruction path. If someone resettles a ruin, the mod clears the current record but keeps the entry in your history.

Opening the overview won't give you credit. Choose **Review provinces** to scan again and resume any paused prompts. The first number you see in each group tells you how many provinces await a decision. Those with some evidence come first. You'll only see the group without evidence when you start a review yourself.

- Choose **Review** to open a group or **Skip group** to leave it unchanged.
- Click a settlement row to center the camera. You can also move the camera and click the map outside the panel. Selecting a settlement doesn't give you credit.
- The first fraction shows your place in the group. **Ruins** shows how many settlements are abandoned. Choose **Claim** to give Chaos credit or **Next** to leave the province unchanged. If you can't tell who razed most of the settlements after you chose the path, skip the province.
- **Exclude until restored** keeps a province out of automatic and manual recovery, even after you reload. To check excluded provinces again, choose **Restore all excluded provinces**, then **Review provinces**.
- **Skip for now** closes the panel and pauses prompts until you choose **The End Times → Review provinces**. The game saves this preference. Tracking and automatic recovery continue. Closing the review returns the camera to where you started.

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

## In-game test checklist

- Record the game build, active mods, starting counter and faction leader bonuses. Check Obsidian Peaks and a province devastated by the Skaven themselves.
- Click a settlement row and the map. Pause the review, save and reopen it through The End Times. Try both Claim and Next. Confirm that a recovered province switches to Chaos and the counter increases by one. Check for +2 percentage points of ward save for the faction leader's army, −2% upkeep and +2% income from razing, looting and sacking.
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

The build writes three uncompressed PFH5 Mod packs to `dist`. The tests run their Lua code under Lua 5.1 with the original devastation manager, Archaon narrative and Vermintide eligibility function. They simulate the engine, UI, event delivery and campaign data.

One test compares what happens on the third raze in a four-region area with and without the crisis. Others check thresholds, allies and vassals, missing or foreign records, manual choices, bonuses, repeated recovery, objective completion and audit mode. You still need the game to check whether the packs load, the changes survive a reload and the dialogs display correctly.

The menu uses the game’s faction emblem and objective check mark. The [Workshop checklist](workshop/TESTING.md) explains how to copy an unchanged preview from your own game files. No game textures are distributed with these packs. See the [draft QA report](workshop/CA-REPORT.md) for reproduction steps.
