# The End Times – test and release checklist

## Test on a copy

1. Close WH3. Keep a backup from before the final Vermintide battle outside the Steam sync folders. Record the exact build, active mods, campaign turn, devastation count and current bonuses.
2. Copy only `archaon_endtimes_devastation_fix.pack` into the WH3 `data` folder, replacing the older build. Remove any older audit pack from this folder. Enable the main pack in the launcher. No thumbnail or export tool is needed to play.
3. Load a copy of the campaign. Open **The End Times** below the top-left menu. Check the faction emblem, total, target and active effects. Verify **Credited provinces** and **Raze history**. An empty history on first use is expected.
4. Choose **Review provinces**. Confirm that you can click settlement rows and move the camera outside the panel. Skip a province with one occupation block and three unrelated ruins. Test **Exclude until restored**, save to a new slot and reload. Check that the province stays excluded. Restore exclusions from the overview. **Skip for now** should silence prompts until manual review resumes. Unmarked provinces should only appear in explicit review.
5. For the main test, start with an intact four-region area during the active Vermintide. Avoid forced effects and Thanquol. Raze two settlements as Archaon after choosing Lord of the End Times. Check that the total is unchanged. Make a separate save before the third raze.
6. Raze the third settlement. Expect one Chaos province, one increment, +2 percentage points of ward save for the leader's army, −2% upkeep and +2% razing, looting and sacking income. Verify the turn, settlement and faction in **Raze history**. Check that a separate, genuine Skaven area is unchanged.
7. Save, reload twice and end the turn. Confirm no duplicate credit. Repeat with a direct vassal, check the 8/8 objective and verify that the total and effects survive the final Vermintide battle. Compare with a campaign without the crisis when available.
8. If an issue occurs, exit without saving over the original. Record the step, build, screenshot and any available [AEDF] log entries. For a useful comparison, keep a separate, originally unmodded save and reproduce with mods disabled. Do not present a save already converted by the mod as vanilla.

## Prepare a Workshop preview

The mod references the game's own textures. This release does not distribute a thumbnail. The optional helper reads a local vanilla archive and copies the original 256 × 256 faction emblem without redrawing or rescaling it.

- Close the game. Move any older `archaon_endtimes_devastation_fix.png` out of `data` first. The helper refuses to overwrite an existing file.
- Review `Export-Emblem.ps1`. From its folder, run the following command in PowerShell with your actual WH3 data path.

```powershell
.\Export-Emblem.ps1 -Data 'D:\SteamLibrary\steamapps\common\Total War WARHAMMER III\data'
```

- If local policy prevents running scripts, the entry is compressed or the archive layout differs, use [RPFM](https://github.com/Frodo45127/rpfm) instead. Open the vanilla data packs read-only and search for `ui/flags/wh_main_chs_chaos/mon_256.png`. Export that file only. Rename the copy to `archaon_endtimes_devastation_fix.png` beside the main pack. Check the image before uploading. The exact asset and launcher acceptance still need confirmation on the installed build.

## Publish after validation

- Review the [official modding guidance](https://wiki.totalwar.com/w/Content_Creators), current game EULA and Steam Workshop terms. Check that you can use the preview. Keep the audit pack, helper, test saves and logs out of the upload.
- With Steam online, open the launcher Mod Manager, select the main local mod and use its Workshop upload action. Check the preview and title. Start with private visibility where available.
- Use the supplied description, updating the test status and exact build only after testing. Check the uploaded version from a clean Workshop subscription with the local pack removed, then make it public when satisfied.
- For Creative Assembly, add your actual build, exact mods, results and screenshots to the separate report draft. Use the existing ticket if replies are available. Review save files for personal information before sharing them.
