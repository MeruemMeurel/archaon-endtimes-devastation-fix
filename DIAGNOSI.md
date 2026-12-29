# Archaon e Tantiratti

Analisi statica di [WH3-Dump 9.0.6](https://github.com/Shazbot/WH3-Dump/tree/ca81f8b34baa6d0ae277197497ec29162ac58b41/script/campaign). Hash Git verificati. Build del giocatore da confermare.

## Conflitto

1. In wh3_dlc29_archaon_narrative.lua (205–262), ArchaonAndAlliesRazeSettlement ascolta CharacterRazedSettlement per Archaon e i vassalli diretti. Applica wh3_dlc29_chs_archaon_block_occupation, imposta tipo wh3_dlc29_devastated e stato devastated, poi chiama il gestore comune.
2. In wh3_campaign_devastation_manager.lua (120–205), update_province_devastation_for_region conserva le attribuzioni ancora valide. Per quelle nuove valuta la Vermintide prima di Archaon. Legge la cultura da devastation_manager.persistent o dallo stato condiviso devastation_culture.
3. In main_warhammer/episodes/episode_vermintide.lua (980–1060), durante l'invasione principale basta che oltre metà delle regioni della stessa area evento siano abbandonate o controllate dalla fazione invasore. Esiste anche una forzatura temporanea tramite wh3_dlc29_episodes_skaven_devastated_region. A crisi terminata un riesame può rimuovere la devastazione Skaven, con un'eccezione per Thanquol.
4. In wh3_dlc29_archaon_narrative.lua (806–842), il percorso di distruzione conta tutte le regioni abbandonate della stessa area evento. Tre rovine su quattro superano la soglia stretta del 50% per entrambi i percorsi anche senza intervento Skaven.
5. Archaon_DevastationAddedToArea accetta solo wh_main_chs_chaos. Incrementa devastated_provinces_total, aggiorna devastated_province_key_list, emette ScriptEventArchaonDevastatedProvince e ricalcola i bonus. L'obiettivo richiede 8 province. apply_devastated_province_bonus usa 2 volte il totale per resistenza dell'armata del leader, riduzione del mantenimento e aumento delle entrate da distruzione e saccheggio.

## Recupero da verificare

Archaon_ScriptedEventRegionDevastated applica il blocco di occupazione anche alle regioni coinvolte indirettamente. Da solo non prova chi abbia distrutto un insediamento. Verificare su copia del salvataggio tipo e stato degli insediamenti, blocco di occupazione, cultura, effetti forzati Skaven e province già accreditate. Escludere i casi ambigui e controllare che il secondo caricamento non ripeta l'accredito.
