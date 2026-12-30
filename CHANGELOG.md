# Changelog

## 0.1.0-beta.16

- Moved the panel to the top left below The End Times. The button still opens the panel directly.
- Reviewing a province now selects and zooms to a ruin, preferring one with evidence of Archaon's involvement. Click another settlement row to inspect it. Selection alone grants no credit.

## 0.1.0-beta.15

- Restored the Beta 8 campaign bar button, immediate click handling, right-side layout and icons. Retained calculated bonuses, manual review and the delayed initial scan. This is a test build for a reported crash after a failed menu click.

## 0.1.0-beta.14

- The overview uses plain text and the saved province count. It shows expected bonuses from the campaign formula. Opening it no longer reads live faction effects or looks up effect descriptions.
- Added logging around panel creation and cleanup after Lua errors. The crash when selecting a character after a failed menu click still needs in-game testing.

## 0.1.0-beta.13

- Restored the multilingual panel on demand. Check progress, bonuses, credited provinces and raze history. Start a manual review to see ambiguous provinces. Click a settlement row to move the camera.
- Kept the delayed scan from Beta 12 Lite. The panel pack leaves occupation locks and models to the game.

## 0.1.0-beta.12 Lite

- Lite leaves occupation locks to the game and schedules the first scan ten seconds after loading. It skips engine lookups for regions without a saved devastation record. New razes still trigger individual checks.

## 0.1.0-beta.11 Lite

- Released the automatic-only pack to isolate a crash reported with the menu builds. Lite skips the custom UI, camera controls and model refresh. Automatic recovery and existing exclusions still apply.

## 0.1.0-beta.10

- Two crashes were reported after clicking The End Times shortly after loading Beta 9. Avoid that build. The cause remains unconfirmed.
- The main pack now waits for loading and the first scan to finish before adding the button. It handles the click after the UI event, ignores repeated clicks during that delay and checks the turn again before opening.
- The panel uses fixed offsets below the default button position. It no longer reads the button's position or height. Script logs include startup and menu events.

## 0.1.0-beta.9

- The panel opens under The End Times button and stays within the screen edges.
- Added **Refresh ruin models** in all 13 languages. This experimental command reapplies the game's devastated state to eligible ruins and lists the settlements it processed. The visual result still needs testing in game.

## 0.1.0-beta.8

- The panel now recognizes 13 interface languages from game text. It uses the game's own labels and bonus descriptions where available. Custom prompts fall back to English if the language is unclear.

## 0.1.0-beta.7

- Fixed a case where Archaon's ruins lock also applied to inhabited settlements. The main pack checks existing saves and newly devastated areas. Ruins keep their lock. The audit pack only reports affected towns.

## 0.1.0-beta.6

- Clarified when to claim a province and how to interpret the bonuses in The End Times. Updated the English documentation, Workshop description and draft bug report. Gameplay is unchanged.

## 0.1.0-beta.5

- Renamed the menu to The End Times. The panel now uses the game's Chaos emblem and objective check mark.
- Added a list of credited provinces. You can now page through your raze history to see the turn, settlement and faction for each entry.
- You can now exclude provinces, save those choices and restore them later. Areas with no evidence of Archaon's involvement only appear when you start a review yourself.
- The optional export tool now copies the preview from your own game files.
- Added an in-game checklist and a draft report for Creative Assembly. In-game testing is still pending.

## 0.1.0-beta.4

- The mod now records who razed each settlement and whether they were a vassal at the time. It clears that record when someone resettles the ruin.
- Replaced the modal dialog with a side panel. Clicking a settlement moves the camera there without granting credit.
- Added Skip for now and a Devastation menu where you can check your total, see active effects and select Review provinces.
- Tested pausing and resuming a review, sorting three marked and seven unmarked provinces, and counting past eight. In-game testing is still pending.

## 0.1.0-beta.3

- The camera now moves to the province under review. The panel shows each settlement's name and status and your progress through the group.
- Separated provinces with partial evidence from those without Archaon's occupation block. You can skip either group in one click.
- Kept automatic recovery and scoring unchanged.

## 0.1.0-beta.2

- Switched all recovery prompts and documentation to English.
- Documented how other factions handle devastation. Gameplay remains limited to Archaon.

## 0.1.0-beta.1

- Added Vermintide checks for existing saves and new razes by Archaon and his direct vassals.
- Added automatic recovery using two settlement markers and manual review for uncertain provinces.
- Included a separate audit pack, Lua 5.1 tests and a Workshop thumbnail.
- In-game testing is still pending.
