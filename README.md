# Archaon – End Times Devastation Fix (Unofficial)

[Test Beta 16 with the panel](https://github.com/MeruemMeurel/archaon-endtimes-devastation-fix/releases/tag/v0.1.0-beta.16) · [Beta 12 Lite](https://github.com/MeruemMeurel/archaon-endtimes-devastation-fix/releases/tag/v0.1.0-beta.12) · [Test and release checklist](workshop/TESTING.md) · [Workshop description](workshop/description.md) · [Technical diagnosis](DIAGNOSIS.md)

In Total War: WARHAMMER III, the Vermintide can get credit for provinces you raze as Archaon. That can leave your long victory counter at 0/8. This mod helps you recover those provinces in single-player Immortal Empires after you choose **Lord of the End Times**.

**Avoid the Beta 9, 10 and 13 menu builds.** A crash after loading is under investigation. Test on a copy of your save. Both versions use the 9.0.6 scripts.

## Choose one pack

Close the game. Move every previous copy of this mod out of the data folder, including renamed copies and the audit pack. Copy one pack into the WH3 data folder and enable it in the launcher.

- **Beta 16** uses `archaon_endtimes_devastation_fix.pack`. The button appears after the initial scan. Click it on your turn to open the panel. Start a review yourself to see ambiguous provinces.
- **Beta 12 Lite** uses `archaon_endtimes_devastation_fix_lite.pack`. It runs without a custom interface.

Both versions track new razes immediately and schedule the first scan ten seconds after the loading screen closes. Automatic recovery can change campaign state. It skips ambiguous and previously excluded provinces. Neither version changes ruin models or removes occupation locks. The game may still apply chains to inhabited towns.

## Language

The panel reads the game's translated labels to identify your interface language. It supports English, Italian, French, German, Spanish, Czech, Korean, Polish, Brazilian Portuguese, Russian, Simplified Chinese, Traditional Chinese and Turkish. If the labels are missing or ambiguous, the mod uses English for its own messages.

The game supplies settlement, province and faction names, along with standard labels. The mod supplies its own prompts. Switching languages preserves your history and exclusions.

## Province recovery

The mod checks provinces assigned to the Vermintide when you load a campaign and after Archaon or a direct vassal razes a settlement. It uses the game's own events to update the climate, objective and bonuses. It leaves the original scripts and reward values alone.

For a province to count automatically, Archaon or his direct vassals must have razed more than half the regions in the event area. In a four-region area, that means three. Here's how the mod checks each ruin.

- While the main pack and the destruction path are active, the mod records who razed each settlement. A vassal's raze counts if they were a direct vassal at the time. A later treaty doesn't change that record.
- For older ruins, the mod looks for both Archaon's occupation block and the devastated settlement type. If the record says another faction razed the settlement, that record takes precedence.
- If a majority is still possible but the evidence is incomplete, you can review the province. A single blocked settlement and several ordinary ruins leave room for doubt. Some of those ruins may be the Skaven's work.

The mod only converts areas still assigned to the Vermintide. It skips areas below the threshold, provinces you've already earned, mixed or incomplete devastation records, forced Skaven effects and Thanquol's devastation. When temporary effects expire, reopen the review to check again.

Winning the final Vermintide battle may let the game reassess a province the next time it changes hands. Victory alone may leave some provinces unchanged. Eight credited provinces complete one of the long victory objectives.

### Using the panel

The button appears after the initial scan. Click it to open the panel below the button at the top left. The panel uses the original campaign emblem and objective check mark.

On your turn, open **The End Times** below the top-left campaign menu. You can check your total here even after you've reached eight provinces. **Expected bonuses** uses the campaign formula. Each credited province adds two percentage points to ward save for the leader’s army, reduces upkeep by 2% and increases income from razing, looting and sacking by 2%. The panel does not verify active effects.

**Credited provinces** lists the provinces the game has counted. **Raze history** shows the newest razes first, with the turn, settlement and faction. History starts when you enable this version on the destruction path. If someone resettles a ruin, the mod clears the current record but keeps the entry in your history.

Opening the overview won't give you credit. Choose **Review provinces** to scan again and check ambiguous provinces. The first number you see in each group tells you how many provinces await a decision. Those with some evidence come first. You'll only see the group without evidence when you start a review yourself.

- Choose **Review** to open a group or **Skip group** to leave it unchanged.
- Each review selects and zooms to a ruin, preferring one with evidence of Archaon's involvement. Click a settlement row to select another location. You can also move the camera and click the map outside the panel. Selecting a settlement doesn't give you credit.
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

The [Workshop checklist](workshop/TESTING.md) explains how to copy an unchanged preview from your own game files. No game textures are distributed with these packs. See the [draft QA report](workshop/CA-REPORT.md) for reproduction steps.
