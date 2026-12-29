# Archaon and the Vermintide – campaign QA report

Suggested reply to [report 17801](https://community.creative-assembly.com/total-war/total-war-warhammer/bugs/bugs-redirect/17801-playing-as-archaon-razing-province-creates-skaven-devastation). Related [report 17570](https://community.creative-assembly.com/total-war/total-war-warhammer/bugs/bugs-redirect/17570-archaon-s-long-campaign-victory-condition-devastated-provinces-counter-stuck-at-0-8).

---

Hi Creative Assembly QA team,

I ran into this in my Immortal Empires campaign as Archaon. I'd chosen Lord of the End Times, but Obsidian Peaks showed Vermintide devastation and my long victory counter was still at 0/8.

I couldn't tell who had razed every settlement in my save, so I tried a four-region example with the 9.0.6 campaign scripts. On the third raze, the game scripts gave the province to the Skaven with the invasion active and to Chaos with it turned off. This was an offline test using the original devastation manager and Vermintide eligibility function. I simulated the campaign data and engine events. I still need to confirm the result in a clean game.

I think the order of the checks may explain it. In wh3_campaign_devastation_manager.lua, update_province_devastation_for_region keeps any valid claim already in place. For new claims it checks the Vermintide before Archaon. The Vermintide counts abandoned regions regardless of who razed them, so it can qualify first even when Archaon did all the razing. His objective only counts Chaos devastation.

Could you try the following in game?

1. In single-player Immortal Empires, choose Lord of the End Times and wait for the main Vermintide invasion.
2. Find four intact settlements in the same event area. Avoid areas affected by forced Skaven devastation or Thanquol. Raze two settlements as Archaon, then save.
3. Raze the third settlement. Compare the devastation type, long victory counter and Lord of the End Times bonuses with the save from step 2.
4. Repeat with a direct vassal. For comparison, try an area with two unrelated ruins and just one settlement razed by Archaon.

I'd expect three qualifying razes out of four to give Chaos credit once. Should ruins from before I chose the path count? What about settlements razed by unrelated factions?

I put together an [unofficial Lua workaround](https://github.com/MeruemMeurel/archaon-endtimes-devastation-fix) that records who razed each settlement and uses the game's own devastation events to restore credit. It also lets players review older saves when the evidence is unclear. With the workaround, the offline test counted one province in both cases.

Could you check who razed each settlement at the time and whether Archaon should take priority when he and his vassals account for a majority? Forced Skaven effects, Thanquol and provinces that already counted would still need separate handling.

Thank you for looking into this.
