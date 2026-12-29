# Archaon and the Vermintide

This analysis uses the [WH3 9.0.6 campaign scripts](https://github.com/Shazbot/WH3-Dump/tree/ca81f8b34baa6d0ae277197497ec29162ac58b41/script/campaign). The Git object hashes matched the dump. The installed game build still needs confirmation.

## Why the counter can stay at 0/8

1. In `wh3_dlc29_archaon_narrative.lua` (205–262), `ArchaonAndAlliesRazeSettlement` listens for `CharacterRazedSettlement` from Archaon and his direct vassals. It applies `wh3_dlc29_chs_archaon_block_occupation`, sets the settlement type to `wh3_dlc29_devastated` and its state to `devastated`, then calls the shared manager.
2. In `wh3_campaign_devastation_manager.lua` (120–205), `update_province_devastation_for_region` preserves valid existing claims. For new claims it checks the Vermintide before Archaon. It reads the culture from `devastation_manager.persistent` or the shared state `devastation_culture`.
3. In `main_warhammer/episodes/episode_vermintide.lua` (980–1060), the main invasion qualifies when more than half the regions in an event area are abandoned or held by the invading faction. The effect `wh3_dlc29_episodes_skaven_devastated_region` can also force temporary devastation. After the crisis, a reassessment can clear Skaven devastation, with an exception for Thanquol.
4. In `wh3_dlc29_archaon_narrative.lua` (806–842), the destruction path counts every abandoned region in the same event area. Three ruins out of four satisfy both rules even if no Skaven participated.
5. `Archaon_DevastationAddedToArea` accepts only `wh_main_chs_chaos`. It increments `devastated_provinces_total`, updates `devastated_province_key_list`, fires `ScriptEventArchaonDevastatedProvince` and recalculates bonuses. The objective requires eight provinces. `apply_devastated_province_bonus` scales the leader's army ward save, upkeep reduction and income from razing, looting and sacking by twice the province count.

## Other factions

The Vermintide can count ruins created by any faction. A lost objective or reward depends on how each faction claims devastation.

- The Chaos invasion also counts a strict majority of abandoned regions (`episode_chaos_invasion.lua`, 1559–1593). If both checks run during overlapping invasions, the Vermintide has priority for new claims. Whether that situation arises in a normal campaign needs testing.
- Nagash requires a strict majority of regions under his control (`episode_nagash_endgame.lua`, 1578–1609). His Land of the Dead mechanic also requires a ritual flag (`wh3_dlc29_land_of_the_dead.lua`, 315–343 and 639–670). The ordinary abandoned-region threshold cannot overlap with a Nagash ownership majority. Forced devastation warrants a separate test.
- Thanquol's plan applies devastation directly and refuses an already devastated target (`wh3_dlc29_thanquol_chaotic_plans_token_payloads.lua`, 684–713). Shared Skaven culture alone cannot identify the source.

The beta only handles Archaon's objective. A broader fix would require a reproducible loss of credit and a reliable way to identify the intended owner for each mechanic.

## Save recovery checks

The [colonisation warning](https://github.com/Shazbot/WH3-Dump/blob/ca81f8b34baa6d0ae277197497ec29162ac58b41/text/db/campaign_localised_strings__.loc.tsv#L186) identifies Archaon. The [region bundle](https://github.com/Shazbot/WH3-Dump/blob/ca81f8b34baa6d0ae277197497ec29162ac58b41/db/effect_bundles_to_effects_junctions_tables/data__.tsv#L9525) supplies the [Archaon occupation effect](https://github.com/Shazbot/WH3-Dump/blob/ca81f8b34baa6d0ae277197497ec29162ac58b41/text/db/effects__.loc.tsv#L10589), mapped to [block_region_occupation](https://github.com/Shazbot/WH3-Dump/blob/ca81f8b34baa6d0ae277197497ec29162ac58b41/db/effect_bonus_value_basic_junction_tables/data__.tsv#L371). The exact engine condition for selecting that warning remains unverified.

The [vassalage listener](https://github.com/Shazbot/WH3-Dump/blob/ca81f8b34baa6d0ae277197497ec29162ac58b41/script/campaign/wh3_dlc29_archaon_narrative.lua#L227-L262) updates occupation restrictions. It does not award earlier razes on signing a treaty. The main pack records the faction and its relationship at the time of each new raze in `aedf_razes`. It stores the manual review pause separately in `aedf_paused`.

`Archaon_ScriptedEventRegionDevastated` also applies the occupation block to indirectly affected regions. The block alone cannot identify who razed a settlement. Check settlement type and state, occupation block, culture, forced Skaven effects and previously credited provinces on a backup. Review ambiguous cases manually and verify that reloading does not grant credit twice.
