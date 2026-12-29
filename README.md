# Archaon – End Times Devastation Fix (Unofficial)

[Scarica la beta](https://github.com/MeruemMeurel/archaon-endtimes-devastation-fix/releases/tag/v0.1.0-beta.1) · [English overview](workshop/description.md) · [Diagnosi tecnica](DIAGNOSI.md)

Mod per Total War: WARHAMMER III, Immortal Empires, giocatore singolo. Pensata per Archaon sul percorso **Signore della Fine dei Tempi**. Basata sugli script 9.0.6. **Beta sperimentale, ancora da provare in gioco.**

## Installazione su una copia

1. A gioco chiuso, copia il salvataggio fuori dalla cartella del gioco e dai percorsi sincronizzati. Su Windows controlla `%APPDATA%\The Creative Assembly\Warhammer3\save_games`. Conserva una copia precedente alla battaglia finale. Evita la prima prova su una partita con salvataggi manuali disabilitati.
2. Nella libreria Steam apri i file locali di WH3. Copia in `data` **un solo pack** e attivalo nel Mod Manager. I due pack contengono lo stesso percorso Lua e si escludono a vicenda. La mod non richiede una console.
3. Per la prima verifica usa `archaon_endtimes_devastation_fix_audit.pack`. Carica la copia e attendi qualche secondo. Questa variante registra soltanto la diagnosi tramite `out`. Se il logging degli script è attivo cerca `[AEDF]` nel log della campagna. Senza logging non mostra alcuna finestra.
4. Esci, togli la variante audit e attiva `archaon_endtimes_devastation_fix.pack`. Ricarica la copia. La variante principale può cambiare lo stato della campagna automaticamente. Attendi che finiscano le notifiche prima di salvare in un nuovo slot.

## Quali province vengono recuperate

La mod esamina le devastazioni dei Tantiratti al caricamento e dopo una distruzione di Archaon o di un suo vassallo diretto. Usa gli eventi originali del gioco per clima, obiettivo e bonus. Non modifica gli script originali o i valori delle ricompense.

- Se oltre metà delle regioni dell’area è in rovina e presenta **sia** il blocco di Archaon **sia** il tipo di insediamento devastato, la conversione al Caos è automatica. È una deduzione dai dati rimasti, da verificare sul salvataggio.
- Se oltre metà è in rovina ma mancano prove sufficienti, al caricamento puoi aprire la revisione. Per ogni provincia il rapporto indica rovine sul totale. **Spunta** per attribuirla al Caos, **croce** per lasciarla invariata. Conferma solo le province distrutte da Archaon o dai suoi vassalli. Possono comparire anche vere devastazioni Skaven. La scelta negativa non viene memorizzata. Ricaricando puoi riesaminarle.
- Durante il turno del giocatore una nuova distruzione dubbia può aprire direttamente la domanda. Per gli eventi dubbi del turno IA ricarica al tuo turno.
- Restano escluse le aree sotto soglia, già accreditate, miste, con dati incompleti, con effetti forzati Skaven o segnalate come devastate da Thanquol. Dopo la scadenza degli effetti forzati ricarica per ripetere la scansione. Se la devastazione Skaven è già scomparsa la mod non ricostruisce la storia dalle sole rovine.

Vincere la battaglia dei Tantiratti può favorire un ricalcolo successivo al cambio di proprietario. Gli script esaminati non garantiscono un recupero globale alla vittoria. Le otto province completano uno degli obiettivi della vittoria lunga.

## Prova in gioco ancora necessaria

- Annota build, mod attive, contatore iniziale e bonus del leader. Controlla Picchi d'Ossidiana e una provincia effettivamente devastata dagli Skaven.
- Verifica la proposta manuale, la croce e la spunta. Controlla che la provincia scelta passi al Caos, il contatore salga di uno e i bonus cambino di +2, −2 e +2 nei rispettivi ambiti.
- Salva in un nuovo slot, ricarica due volte e passa il turno. Verifica nuove distruzioni dirette e dei vassalli, la soglia 8/8 e il comportamento dopo la battaglia finale. Confronta con una partita senza crisi.
- In caso di errore esci senza salvare. Per annullare la prova disabilita la mod e ripristina la copia precedente. La rimozione della mod non annulla le conversioni già salvate. Compatibilità con altre mod che cambiano crisi, devastazione, obiettivi o interfaccia da verificare.

## Build e verifiche offline

Da questa directory, con Python 3 e una copia separata del [dump 9.0.6](https://github.com/Shazbot/WH3-Dump/tree/ca81f8b34baa6d0ae277197497ec29162ac58b41) con la cartella script disponibile, esegui

```sh
python build.py
python -m pip install lupa
python tests/run.py /path/to/WH3-Dump
```

La build crea due pack Mod PFH5 non compressi in `dist`. I test eseguono il Lua estratto dai pack con Lua 5.1, il gestore della devastazione e lo script narrativo del dump. Motore, interfaccia, eventi e dati della Vermintide sono simulati. Verificati soglia, alleato e vassallo, dati mancanti o estranei, scelte manuali, bonus, ripetizione del recupero, completamento dell’obiettivo e modalità audit. Il caricamento dei pack nel gioco, la persistenza reale e la resa del dialogo restano da verificare.

Per il Workshop usa solo il pack principale e il PNG omonimo in `dist` dopo i test in gioco. Il sorgente grafico è in `workshop/cover.svg`.
