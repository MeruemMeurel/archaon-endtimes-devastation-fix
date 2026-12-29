# Archaon and the Vermintide – campaign QA report

Suggested reply to [report 17801](https://community.creative-assembly.com/total-war/total-war-warhammer/bugs/bugs-redirect/17801-playing-as-archaon-razing-province-creates-skaven-devastation). Related [report 17570](https://community.creative-assembly.com/total-war/total-war-warhammer/bugs/bugs-redirect/17570-archaon-s-long-campaign-victory-condition-devastated-provinces-counter-stuck-at-0-8).

---

Hi Creative Assembly QA team,

I encountered the same issue in an Immortal Empires campaign as Archaon. After choosing Lord of the End Times, I saw Vermintide devastation in Obsidian Peaks while my long victory counter stayed at 0/8. I investigated the 9.0.6 campaign scripts and found a possible explanation.

In wh3_campaign_devastation_manager.lua, update_province_devastation_for_region retains an existing valid claim and checks the Vermintide before Archaon for new claims. The Vermintide counts abandoned regions regardless of who razed them. Archaon's objective listener requires Chaos devastation. As a result, razes by Archaon can satisfy the Vermintide condition first.

A controlled reproduction would help distinguish this from pre-existing ruins.

1. In single-player Immortal Empires, choose Lord of the End Times and let the main Vermintide invasion begin.
2. Select an intact four-region area without a forced Skaven effect or Thanquol's devastation. Save before razing a third settlement after razing the first two as Archaon.
3. Raze the third settlement and compare the area's devastation culture, long victory counter and Lord of the End Times bonuses before and after the action.
4. Repeat with a direct vassal, then with only one qualifying raze and two unrelated ruins as a negative control.

I would expect three qualifying razes out of four to award Chaos devastation once. Can you confirm whether ruins created before the path choice or by unrelated factions should count?

I built an [unofficial Lua workaround](https://github.com/MeruemMeurel/archaon-endtimes-devastation-fix) that tracks new razes and reuses the vanilla devastation events for eligible areas. It also offers optional manual recovery for ambiguous older saves. In a four-region offline test using the 9.0.6 manager and Vermintide eligibility function, the third raze initially produced a Skaven claim with the invasion active and a Chaos claim without it. With the workaround, the final count was one in both cases. Engine events and campaign data were simulated. The mod is a diagnostic reference and does not establish the result of a clean in-game reproduction.

For a native fix, could you check the razing faction at the time of destruction and review claim priority when the qualifying majority belongs to Archaon? Forced Skaven effects, Thanquol and previously credited provinces need separate handling.

Thank you for investigating.
