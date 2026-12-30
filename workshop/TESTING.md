# The End Times – test and release checklist

## Test on a copy

For Beta 16, check that the panel opens below the top-left button. Open a review and verify that the camera zooms to a ruin and the game shows its province. Try a different settlement row and advance to the next province. Verify that navigation alone never awards credit. Close the review, select a character and check that the map remains responsive.

For Beta 15, remove all older packs and load a backup. After the button appears, select a character, then click The End Times. Check that the translated panel opens immediately on the right with the Chaos emblem. If it does not appear, stop and keep the latest script log. Otherwise close it and select another character. Repeat after ending a turn. Use Beta 12 Lite for regular play while testing.

For Beta 14, remove older packs and load a backup. Select a character before opening the menu. Click The End Times once. If no panel appears, stop there and keep the latest script log. Look for [AEDF] messages including "opening overview", "creating panel", "panel text set", "panel visible" or "overview failed". If the panel opens, close it and select a character again. Check the expected bonus values against the long victory tally. Report any flicker separately.

For Beta 13, remove Lite and install only the main pack. Load the same backup used with Beta 12 Lite. Wait for the button and select a lord before opening the panel. Check progress, close the panel and select a different lord. Reopen the panel, check history and start a review. The camera should stay still until you click a settlement row. Close the review, end the turn and reload a separate save. If a crash recurs, note the last action and keep the dump. Return to Lite using the original backup.

For Beta 12 Lite, use the same backup for both runs. First disable all copies of this mod. Load the campaign, wait 20 seconds, select a lord and check the long victory objective. Exit without saving. Repeat with only the Lite pack enabled. Record any freeze, whether it starts during loading or after the map appears, and whether selecting a lord works. There is no custom button. The game may still apply chains to inhabited towns. Older menu tests below do not apply to Lite.

Avoid Beta 9. For Beta 10, use a copy of the affected save. First check whether the campaign stays stable with the mod disabled. Exit without saving. With only the main pack enabled, wait for the button to appear on your turn, then click once. Leave the model refresh command alone. If the panel fails to appear, stop testing and keep the latest script log and crash dump. Look for `[AEDF]` entries from `initial scan started` through `menu ready`, `menu clicked`, `opening overview` and `panel visible`.

For Beta 9, compare an invisible old ruin and a visible new one at the same camera distance. Save and reload before using **Refresh ruin models**. Record any change. Open the panel under the button, run the command once and check whether both names appear. Compare the map again, then reload a new save. Check the province total, occupied towns and ordinary ruins. If a listed ruin stays invisible, capture its `[AEDF] refresh` log line.

For Beta 8, check the panel in Italian and English. Restart WH3 after switching languages and load the same save. Check the menu title, map names, bonus signs, history and exclusions. Look for clipped text, especially at higher UI scales.

For Beta 7, check a Chaos-devastated province with three ruins and one inhabited town. After loading, wait a few seconds and reopen the settlement panel. Check whether the chains disappear from the town and the occupation options return after a siege. The three ruins should stay locked. Check the same province again after reloading. Its point should count only once.

1. Close WH3. Keep a backup from before the final Vermintide battle outside the Steam sync folders. Record the exact build, active mods, campaign turn, devastation count and current bonuses.
2. Copy only `archaon_endtimes_devastation_fix.pack` into the WH3 `data` folder, replacing the older build. Remove any older audit pack from this folder. Enable the main pack in the launcher. No thumbnail or export tool is needed to play.
3. Load a copy of the campaign. Open **The End Times** below the top-left menu. Check the faction emblem, total, target and active effects. Check **Credited provinces** and **Raze history**. Your history starts empty.
4. Choose **Review provinces**. Confirm that you can click settlement rows and move the camera outside the panel. Skip a province with one occupation block and three unrelated ruins. Test **Exclude until restored**, save to a new slot and reload. Check that the province stays excluded. Restore exclusions from the overview. **Skip for now** should silence prompts until manual review resumes. Provinces without markers should appear only when you start a review yourself.
5. For the main test, start with an intact four-region area during the active Vermintide. Avoid forced effects and Thanquol. Raze two settlements as Archaon after choosing Lord of the End Times. Check that the total is unchanged. Make a separate save before the third raze.
6. Raze the third settlement. The province should switch to Chaos and the counter should go up by one. Check for +2 percentage points of ward save for the leader's army, −2% upkeep and +2% income from razing, looting and sacking. Verify the turn, settlement and faction in **Raze history**. Check that a separate, genuine Skaven area is unchanged.
7. Save, reload twice and end the turn. Confirm no duplicate credit. Repeat with a direct vassal, check the 8/8 objective and verify that the total and effects survive the final Vermintide battle. Compare with a campaign without the crisis when available.
8. If an issue occurs, exit without saving over the original. Take a screenshot and note the step, game build and any [AEDF] log entries. For comparison, disable all mods and try the same steps on a separate save that has never used mods. Disabling the mod won't undo changes already saved, so label any converted save accordingly.

## Prepare a Workshop preview

The mod uses textures from your copy of the game. The download doesn't include a thumbnail. The optional helper reads a local vanilla archive and copies the original 256 × 256 faction emblem without redrawing or rescaling it.

- Close the game. Move any older `archaon_endtimes_devastation_fix.png` out of `data` first. The helper refuses to overwrite an existing file.
- Review `Export-Emblem.ps1`. From its folder, run the following command in PowerShell with your actual WH3 data path.

```powershell
.\Export-Emblem.ps1 -Data 'D:\SteamLibrary\steamapps\common\Total War WARHAMMER III\data'
```

- If local policy prevents running scripts, the entry is compressed or the archive layout differs, use [RPFM](https://github.com/Frodo45127/rpfm) instead. Open the vanilla data packs read-only and search for `ui/flags/wh_main_chs_chaos/mon_256.png`. Export that file only. Rename the copy to `archaon_endtimes_devastation_fix.png` beside the main pack. Check the image before uploading. Check that your build contains the emblem and that the launcher accepts the file.

## Publish after validation

- Review the [official modding guidance](https://wiki.totalwar.com/w/Content_Creators), current game EULA and Steam Workshop terms. Check that you can use the preview. Keep the audit pack, helper, test saves and logs out of the upload.
- With Steam online, open the launcher Mod Manager, select the main local mod and use its Workshop upload action. Check the preview and title. Choose private visibility first if the launcher offers it.
- Use the supplied description, updating the test status and exact build only after testing. Move the local pack out of the game folder, subscribe to the Workshop version and test it. Make it public once that copy works.
- For Creative Assembly, add your actual build, exact mods, results and screenshots to the separate report draft. Use the existing ticket if replies are available. Review save files for personal information before sharing them.
