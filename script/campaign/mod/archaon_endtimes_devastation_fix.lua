local audit_only = false
local automatic_only = false
local id = "aedf_recovery"

local function log(text)
    out("[AEDF] " .. text)
end

-- Columns: en it fr de es cs ko pl pt ru zh zt tr. Saved roles and record keys stay language-independent.
local strings = {
    refresh = {"Refresh ruin models", "Aggiorna i modelli delle rovine", "Actualiser les modèles des ruines", "Ruinenmodelle aktualisieren", "Actualizar modelos de ruinas", "Obnovit modely ruin", "폐허 모델 새로 고침", "Odśwież modele ruin", "Atualizar modelos das ruínas", "Обновить модели руин", "刷新废墟模型", "重新整理廢墟模型", "Harabe modellerini yenile"},
    factions = {"Factions", "Fazioni", "Factions", "Fraktionen", "Facciones", "Frakce", "세력", "Frakcje", "Facções", "Фракции", "派系", "派系", "Taraflar"},
    victory = {"Victory", "Vittoria", "Victoire", "Sieg", "Victoria", "Vítězství", "승리", "Zwycięstwo", "Vitória", "Победа", "胜利", "勝利", "Zafer"},
    war = {"War", "Guerra", "Guerre", "Krieg", "Guerra", "Válka", "전쟁", "Wojna", "Guerra", "Война", "战争", "戰爭", "Savaş"},
    turn = {"Turn", "Turno", "Tour", "Runde", "Turno", "Tah", "턴", "Tura", "Turno", "Ход", "回合", "回合", "Tur"},
    yes = {"Yes", "Sì", "Oui", "Ja", "Sí", "Ano", "예", "Tak", "Sim", "Да", "是", "是", "Evet"},
    menu = {"The End Times", "Fine dei Tempi", "La Fin des Temps", "Die Endzeit", "El Fin de los Tiempos", "Konec časů", "엔드 타임", "Koniec Czasów", "Fim dos Tempos", "Конец Времён", "终焉之时", "終焉之時", "Son Zamanlar"},
    reviewAll = {"Review provinces", "Verifica province", "Voir les provinces", "Provinzen prüfen", "Revisar provincias", "Projít provincie", "영지 검토", "Sprawdź prowincje", "Revisar províncias", "Проверить провинции", "检查行省", "檢查行省", "Eyaletleri incele"},
    close = {"Close", "Chiudi", "Fermer", "Schließen", "Cerrar", "Zavřít", "닫기", "Zamknij", "Fechar", "Закрыть", "关闭", "關閉", "Kapat"},
    claim = {"Claim", "Assegna", "Attribuer", "Anrechnen", "Asignar", "Připsat", "인정", "Zalicz", "Atribuir", "Зачесть", "计入", "計入", "Say"},
    review = {"Review", "Verifica", "Examiner", "Prüfen", "Revisar", "Projít", "검토", "Sprawdź", "Revisar", "Проверить", "检查", "檢查", "İncele"},
    next = {"Next", "Avanti", "Suivante", "Weiter", "Siguiente", "Další", "다음", "Dalej", "Próxima", "Далее", "下一项", "下一項", "Sonraki"},
    skip = {"Skip group", "Salta gruppo", "Passer le lot", "Überspringen", "Omitir grupo", "Přeskočit", "그룹 건너뛰기", "Pomiń grupę", "Pular grupo", "Пропустить", "跳过该组", "跳過此組", "Grubu geç"},
    later = {"Skip for now", "Rimanda", "Plus tard", "Später", "Más tarde", "Později", "나중에", "Później", "Mais tarde", "Отложить", "稍后再看", "稍後再看", "Daha sonra"},
    exclude = {"Exclude until restored", "Ignora questa provincia", "Ignorer cette province", "Diese Provinz ignorieren", "Ignorar esta provincia", "Ignorovat provincii", "이 영지 제외", "Ignoruj tę prowincję", "Ignorar esta província", "Игнорировать провинцию", "忽略此行省", "忽略此行省", "Bu eyaleti yok say"},
    restore = {"Restore all excluded provinces", "Ripristina tutte le province ignorate", "Rétablir toutes les provinces ignorées", "Alle ignorierten Provinzen zurücksetzen", "Restaurar las provincias ignoradas", "Obnovit ignorované provincie", "제외한 영지 모두 복원", "Przywróć ignorowane prowincje", "Restaurar as províncias ignoradas", "Вернуть все исключённые провинции", "恢复所有已忽略的行省", "恢復所有已忽略的行省", "Yok sayılan eyaletleri geri al"},
    credited = {"Credited provinces", "Province conteggiate", "Provinces comptabilisées", "Angerechnete Provinzen", "Provincias contabilizadas", "Započítané provincie", "인정된 영지", "Zaliczone prowincje", "Províncias contabilizadas", "Зачтённые провинции", "已计入的行省", "已計入的行省", "Sayılan eyaletler"},
    history = {"Raze history", "Storico distruzioni", "Historique des destructions", "Zerstörte Siedlungen", "Historial de arrasamientos", "Přehled ničení", "파괴 기록", "Historia zniszczeń", "Histórico de destruições", "История разрушений", "夷平记录", "夷平紀錄", "Yıkım geçmişi"},
    back = {"Back to The End Times", "Torna al riepilogo", "Retour au résumé", "Zurück zur Übersicht", "Volver al resumen", "Zpět na přehled", "개요로 돌아가기", "Wróć do podsumowania", "Voltar ao resumo", "Назад к сводке", "返回概览", "返回總覽", "Özete dön"},
    prevPage = {"Previous page", "Pagina precedente", "Page précédente", "Vorherige Seite", "Página anterior", "Předchozí strana", "이전 페이지", "Poprzednia strona", "Página anterior", "Предыдущая страница", "上一页", "上一頁", "Önceki sayfa"},
    nextPage = {"Next page", "Pagina successiva", "Page suivante", "Nächste Seite", "Página siguiente", "Další strana", "다음 페이지", "Następna strona", "Próxima página", "Следующая страница", "下一页", "下一頁", "Sonraki sayfa"},
    empty = {"No entries yet.", "Nessuna voce per ora.", "Aucune entrée pour le moment.", "Noch keine Einträge.", "Sin registros por ahora.", "Zatím žádné záznamy.", "아직 기록이 없습니다.", "Brak wpisów.", "Nenhum registro ainda.", "Записей пока нет.", "暂无记录。", "暫無紀錄。", "Henüz kayıt yok."},
    done = {"No provinces to review right now.", "Nessuna provincia da verificare.", "Aucune province à examiner.", "Keine Provinzen zu prüfen.", "No hay provincias que revisar.", "Žádné provincie ke kontrole.", "검토할 영지가 없습니다.", "Brak prowincji do sprawdzenia.", "Nenhuma província para revisar.", "Нет провинций для проверки.", "暂无需要检查的行省。", "暫無需要檢查的行省。", "İncelenecek eyalet yok."},
    total = {"Devastated provinces", "Province devastate", "Provinces dévastées", "Verwüstete Provinzen", "Provincias devastadas", "Zpustošené provincie", "황폐해진 영지", "Spustoszone prowincje", "Províncias devastadas", "Разорённые провинции", "已荒废的行省", "已荒廢的行省", "Harap edilen eyaletler"},
    goal = {"Goal", "Obiettivo", "Objectif", "Ziel", "Objetivo", "Cíl", "목표", "Cel", "Meta", "Цель", "目标", "目標", "Hedef"},
    unknown = {"Unavailable", "Dato non disponibile", "Indisponible", "Nicht verfügbar", "No disponible", "Nedostupné", "확인 불가", "Brak danych", "Indisponível", "Нет данных", "暂无数据", "暫無資料", "Veri yok"},
    ward = {"Ward save for the leader's army", "Resistenza dell'armata del leader", "Résistance de l'armée du chef", "Rettungswurf der Armee des Anführers", "Salvación del ejército del líder", "Ochrana velitelovy armády", "지도자 군단의 피해 저항", "Odporność armii przywódcy", "Proteção do exército do líder", "Защита армии лидера", "领袖军队特保", "領袖軍隊特保", "Liderin ordusuna koruma"},
    upkeep = {"Army upkeep", "Mantenimento eserciti", "Entretien des armées", "Armeeunterhalt", "Mantenimiento de ejércitos", "Údržba armád", "군단 유지비", "Utrzymanie armii", "Manutenção dos exércitos", "Содержание армий", "军队维持费", "軍隊維持費", "Ordu bakımı"},
    income = {"Income from razing, looting and sacking", "Entrate da distruzioni e saccheggi", "Revenus des pillages et destructions", "Einnahmen aus Plünderung und Zerstörung", "Ingresos por arrasar, saquear y robar", "Příjmy z ničení a plenění", "파괴 및 약탈 수입", "Dochód z niszczenia i grabieży", "Renda de saques e destruição", "Доход от разрушения и грабежа", "夷平与劫掠收入", "夷平與劫掠收入", "Yıkım ve yağma geliri"},
    settled = {"Settled", "Occupato", "Occupée", "Besiedelt", "Ocupado", "Osídleno", "점령됨", "Zasiedlona", "Ocupado", "Заселено", "已占领", "已佔領", "Yerleşik"},
    ruin = {"Ruin", "Rovina", "Ruine", "Ruine", "Ruina", "Ruina", "폐허", "Ruiny", "Ruína", "Руины", "废墟", "廢墟", "Harabe"},
    ruins = {"Ruins", "Rovine", "Ruines", "Ruinen", "Ruinas", "Ruiny", "폐허", "Ruiny", "Ruínas", "Руины", "废墟", "廢墟", "Harabeler"},
    other = {"Other faction", "Altra fazione", "Autre faction", "Andere Fraktion", "Otra facción", "Jiná frakce", "다른 세력", "Inna frakcja", "Outra facção", "Другая фракция", "其他派系", "其他派系", "Diğer taraf"},
    archaon = {"Archaon", "Archaon", "Archaon", "Archaon", "Archaón", "Archaon", "아카온", "Archaon", "Archaon", "Архаон", "艾查恩", "艾查恩", "Archaon"},
    vassal = {"Direct vassal", "Vassallo diretto", "Vassal direct", "Direkter Vasall", "Vasallo directo", "Přímý vazal", "직속 속국", "Bezpośredni wasal", "Vassalo direto", "Прямой вассал", "直属附庸", "直屬附庸", "Doğrudan vasal"},
    block = {"Archaon block", "Blocco di Archaon", "Blocage d'Archaon", "Archaons Sperre", "Bloqueo de Archaón", "Archaonův zákaz", "아카온 점령 금지", "Blokada Archaona", "Bloqueio de Archaon", "Запрет Архаона", "艾查恩封锁", "艾查恩封鎖", "Archaon engeli"},
    both = {"Both markers", "Entrambi i segni", "Deux indices", "Beide Merkmale", "Ambas señales", "Oba znaky", "두 표식 모두", "Obie oznaki", "Ambos os sinais", "Оба признака", "两种标记", "兩種標記", "İki işaret"},
    devastated = {"Devastated", "Devastato", "Dévastée", "Verwüstet", "Devastado", "Zpustošeno", "황폐화", "Spustoszona", "Devastado", "Разорено", "已荒废", "已荒廢", "Harap"},
    evidence = {"Archaon evidence", "Segni di Archaon", "Indices d'Archaon", "Spuren Archaons", "Indicios de Archaón", "Stopy Archaona", "아카온의 흔적", "Ślady Archaona", "Sinais de Archaon", "Следы Архаона", "艾查恩的痕迹", "艾查恩的痕跡", "Archaon izleri"},
    focus = {"Click a settlement to find it on the map.", "Clicca un insediamento per vederlo sulla mappa.", "Cliquez sur une ville pour la situer.", "Klicke auf eine Siedlung, um sie zu sehen.", "Haz clic en un asentamiento para localizarlo.", "Kliknutím zobrazíš sídlo na mapě.", "정착지를 클릭하면 지도로 이동합니다.", "Kliknij osadę, by zobaczyć ją na mapie.", "Clique num assentamento para localizá-lo.", "Нажмите на поселение, чтобы найти его.", "点击城镇以在地图上查看。", "點選城鎮以在地圖上查看。", "Haritada görmek için yerleşime tıkla."},
    confirm = {"Only claim if you or your vassals razed over half.", "Tu e i tuoi vassalli ne avete rasi più della metà?", "Vos vassaux ou vous en avez rasé plus de la moitié ?", "Habt ihr und eure Vasallen über die Hälfte zerstört?", "¿Tú o tus vasallos arrasasteis más de la mitad?", "Zničili jste s vazaly víc než polovinu?", "당신과 속국이 절반 넘게 파괴했나요?", "Czy ty i wasale zniszczyliście ponad połowę?", "Você e seus vassalos arrasaram mais da metade?", "Вы с вассалами разрушили больше половины?", "你和附庸夷平的城镇超过一半吗？", "你和附庸夷平的城鎮超過一半嗎？", "Sen ve vasalların yarıdan fazlasını yıktınız mı?"},
    none = {"No Archaon evidence", "Nessun segno di Archaon", "Aucun indice d'Archaon", "Keine Spuren Archaons", "Sin indicios de Archaón", "Bez stop Archaona", "아카온의 흔적 없음", "Brak śladów Archaona", "Sem sinais de Archaon", "Нет следов Архаона", "没有艾查恩的痕迹", "沒有艾查恩的痕跡", "Archaon izi yok"},
    partial = {"Partial Archaon evidence", "Segni parziali di Archaon", "Indices partiels d'Archaon", "Einige Spuren Archaons", "Indicios parciales de Archaón", "Neúplné stopy Archaona", "아카온의 흔적 일부", "Nieliczne ślady Archaona", "Alguns sinais de Archaon", "Есть следы Архаона", "有部分艾查恩的痕迹", "有部分艾查恩的痕跡", "Bazı Archaon izleri"},
    skaven = {"These may be Skaven ruins. None count yet.", "Forse sono stati gli Skaven. Per ora non contano.", "Les Skavens sont peut-être en cause.", "Vielleicht waren es die Skaven.", "Quizá hayan sido los skavens.", "Možná za to mohou skaveni.", "스케이븐이 파괴했을 수 있습니다.", "To może być dzieło skavenów.", "Talvez tenham sido os Skaven.", "Возможно, это дело скавенов.", "这些城镇可能是鼠人夷平的。", "這些城鎮可能是鼠人夷平的。", "Skavenlar yıkmış olabilir."},
    map = {"Review them on the map?", "Vuoi controllarle sulla mappa?", "Les examiner sur la carte ?", "Auf der Karte prüfen?", "¿Verlas en el mapa?", "Zobrazit na mapě?", "지도에서 확인할까요?", "Sprawdzić na mapie?", "Ver no mapa?", "Проверить на карте?", "要在地图上查看吗？", "要在地圖上查看嗎？", "Haritada incelensin mi?"},
    pause = {"Skip for now pauses prompts until you return.", "Con Rimanda sospendi gli avvisi.", "Plus tard suspend les rappels.", "Später pausiert die Hinweise.", "Más tarde pausa los avisos.", "Později pozastaví výzvy.", "나중에를 누르면 알림이 중지됩니다.", "Później wstrzymuje powiadomienia.", "Mais tarde pausa os avisos.", "Отложить приостанавливает уведомления.", "选择稍后再看可暂停提示。", "選擇稍後再看可暫停提示。", "Daha sonra seçeneği uyarıları duraklatır."},
    pending = {"These provinces don't count toward your total yet.", "Queste province non sono ancora conteggiate.", "Ces provinces ne comptent pas encore.", "Diese Provinzen zählen noch nicht.", "Estas provincias aún no cuentan.", "Tyto provincie se zatím nepočítají.", "아직 합계에 포함되지 않은 영지입니다.", "Te prowincje jeszcze się nie liczą.", "Essas províncias ainda não contam.", "Эти провинции пока не зачтены.", "这些行省暂未计入。", "這些行省暫未計入。", "Bu eyaletler henüz sayılmadı."},
}

local function native(key, fallback)
    local text = common.get_localised_string(key)
    if not text or text == "" or text == key then return fallback end
    return text
end

local function interface_text()
    -- Use the active text packs, including fan translations, rather than the system locale.
    local probes = {
        {"random_localisation_strings_string_victory", strings.victory},
        {"ui_text_replacements_localised_text_hp_campaign_title_factions", strings.factions},
        {"random_localisation_strings_string_yes", strings.yes},
        {"ui_text_replacements_localised_text_hp_campaign_title_war", strings.war},
        {"campaign_localised_strings_string_turn", strings.turn},
    }
    local language = 1
    for _, probe in ipairs(probes) do
        local word = native(probe[1], ""):gsub("%[%[.-%]%]", ""):match("^%s*(.-)%s*$"):lower()
        local match
        for i, candidate in ipairs(probe[2]) do
            if word == candidate:lower() then
                if match then match = nil break end
                match = i
            end
        end
        if match and match ~= 1 then language = match break end
    end
    local t = {}
    for key, row in pairs(strings) do t[key] = row[language] or row[1] end
    t.ruins = native("random_localisation_strings_string_desolate", t.ruins)
    t.turn = native("campaign_localised_strings_string_turn", t.turn)
    t.close = native("ui_text_replacements_localised_text_wh3_dlc29_nag_black_pyramid_refund_exit_button_tooltip", t.close)
    t.back = native("campaign_localised_strings_string_wh3_dlc26_wrath_of_khorne_mission_details_back_button_tooltip_text", t.back)
    return t
end

local function display_name(prefix, key)
    local name = common.get_localised_string(prefix .. key)
    if name and name ~= "" and name ~= prefix .. key then return name end
    return (key:gsub("^wh%d+_main_", ""):gsub("^wh%d+_combi_", ""):gsub("_", " "))
end

local function button(parent, key, text, x, y, width)
    local b = core:get_or_create_component(key, "ui/templates/square_medium_text_button.twui.xml", parent)
    b:Resize(width, 34)
    b:SetDockingPoint(1)
    b:SetDockOffset(x, y)
    local label = find_uicomponent(b, "button_txt")
    if label then
        label:SetText(text, key)
        label:SetInteractive(false)
    end
    b:SetTooltipText(text, key, true)
    b:SetVisible(true)
    return b
end

cm:add_first_tick_callback(function()
    local a, v, dm = archaon_narrative, episode_vermintide, devastation_manager
    if not a or not v or not dm or cm:is_multiplayer() or not cm:is_faction_human(a.config.archaon_faction_key) then return end
    local t = automatic_only and {} or interface_text()
    local data = a.config.devastation_data
    local chaos = a.config.devastation_culture_key
    local function active()
        return a:should_check_devastation(chaos)
    end

    local records = cm:get_saved_value("aedf_razes") or {}
    local excluded = cm:get_saved_value("aedf_excluded") or {}
    local history = cm:get_saved_value("aedf_history") or {}
    local function inspect(region)
        if not active() or not is_region(region) then return end
        local key = region:name()
        if dm:get_region_devastation_culture(key) ~= v.invasion_culture_key then return end
        local province = region:province()
        if not is_province(province) then return end
        local pk = province:key()
        if excluded[pk] then return end
        local credited = a.persistent.devastated_province_key_list
        if not credited or table.contains(credited, pk) then return end
        local area = region:regions_in_same_event_area()
        if not area or area:is_null_interface() then return end
        local n, marked, ruins = area:num_items(), 0, 0
        local details, evidence, focus, other = {}, 0, nil, 0
        for i = 0, n - 1 do
            local r = area:item_at(i)
            local state = dm.persistent[r:name()]
            -- Thanquol shares Skaven culture. Only accept the episode's own bundle.
            if not state or state.devastation_culture ~= v.invasion_culture_key
                or state.devastation_region_bundle ~= v.devastated_province_bundle
                or r:has_effect_bundle(v.devastated_region_bundle)
                or (thanquol_chaotic_plans_token_payloads and thanquol_chaotic_plans_token_payloads:region_has_thanquol_devastation(r))
                or not is_province(r:province()) or r:province():key() ~= pk then
                log(pk .. " skipped: forced, foreign or incomplete state at " .. r:name())
                return
            end
            local abandoned = r:is_abandoned()
            local blocked = r:has_effect_bundle(data.block_occupation_effect_bundle)
            local kind = r:settlement():settlement_type_key()
            local status = t.settled
            if abandoned then
                ruins = ruins + 1
                status = t.ruin
                local record = records[r:name()]
                if record and record.role == "Other" then
                    status = t.other
                    other = other + 1
                elseif record then
                    status = record.role == "Archaon" and t.archaon or t.vassal
                    evidence = evidence + 1
                    marked = marked + 1
                elseif blocked then
                    evidence = evidence + 1
                    status = t.block
                    if kind == data.settlement_type then
                        marked = marked + 1
                        status = t.both
                    end
                elseif kind == data.settlement_type then
                    status = t.devastated
                end
                if not focus or blocked or (record and record.role ~= "Other") then focus = r:name() end
            end
            if not automatic_only then
                details[#details + 1] = {key=r:name(), text=display_name("regions_onscreen_", r:name()) .. " - " .. status}
            end
            log(pk .. " " .. r:name() .. " abandoned=" .. tostring(abandoned) .. " blocked=" .. tostring(blocked) .. " type=" .. tostring(kind))
        end
        log(pk .. " Vermintide ruins=" .. ruins .. "/" .. n .. " Archaon=" .. marked)
        if (ruins - other) * 2 > n and a:should_region_be_devastated(region) then
            return {key=key, province=pk, auto=marked * 2 > n, count=ruins .. "/" .. n,
                evidence=evidence, details=details, focus=focus}
        end
    end

    local function recover(item, manual)
        if audit_only then return end
        local fresh = inspect(cm:get_region(item.key))
        if not fresh or fresh.province ~= item.province or not (manual or fresh.auto) then return end
        local before = a.persistent.devastated_provinces_total
        if not dm:remove_devastation(item.key) then return end
        -- The original event credits the objective and recalculates all bonuses.
        if not dm:devastate_region(item.key, chaos, data.climate, data.devastation_effect_bundle) then
            if dm:can_region_be_devastated(item.key) then
                dm:devastate_region(item.key, v.invasion_culture_key, v.devastation_climate_key, v.devastated_province_bundle)
            end
            log(item.province .. " FAILED: check save before continuing")
            return
        end
        log(item.province .. (manual and " manual" or " automatic") .. " Vermintide -> Chaos " .. before .. " -> " .. a.persistent.devastated_provinces_total)
    end

    local panel_open, camera
    local menu_x, menu_y = 16, 48
    local function close()
        core:remove_listener(id)
        if panel_open then
            local panel = find_uicomponent(core:get_ui_root(), id)
            if panel then panel:Destroy() end
        end
        panel_open = false
    end

    local function finish()
        close()
        if camera then cm:set_camera_position(unpack(camera)) end
        camera = nil
    end

    local function pause()
        cm:set_saved_value("aedf_paused", true)
        finish()
    end

    -- A plain frame leaves the map interactive outside its bounds.
    local function ask(text, answer, rows, overview, actions)
        close()
        rows = rows or {}
        local height = (overview and 265 or (not answer and 262 or 206)) + #rows * 37 + (actions and #actions * 37 or 0)
        local w,h = core:get_screen_resolution()
        local panel = core:get_or_create_component(id, "ui/templates/panel_frame.twui.xml")
        if not panel then return log("panel creation failed") end
        panel_open = true
        panel:Resize(500, height, false)
        panel:SetDockingPoint(1)
        -- Use fixed offsets during HUD reconstruction. The button is 34 pixels tall.
        panel:SetDockOffset(math.max(0, math.min(menu_x, w - 500)), math.max(0, math.min(menu_y + 40, h - height)))
        panel:SetTextHAlign("centre")
        panel:SetTextVAlign("top")
        panel:SetStateText("\n" .. text, id)
        local locations, commands = {}, {}
        if overview then
            local divider = core:get_or_create_component("aedf_divider", "ui/templates/panel_subtitle.twui.xml", panel)
            divider:SetCanResizeHeight(true)
            divider:Resize(326, 14)
            divider:SetImagePath("ui/skins/default/separator_skull.png", 0, false)
            divider:SetDockingPoint(1)
            divider:SetDockOffset(87, 181)
            divider:SetInteractive(false)
        end
        for i,action in ipairs(actions or {}) do
            local key = "aedf_action_" .. i
            commands[key] = action[2]
            button(panel, key, action[1], 18, height - 52 - (#actions-i+1)*37, 464)
        end
        for i,row in ipairs(rows) do
            local key = "aedf_region_" .. i
            locations[key] = row.key
            button(panel, key, row.text, 18, 140 + (i-1)*37, 464)
        end
        local y = height - 52
        if overview then
            button(panel, "aedf_yes", t.reviewAll, 24, y, 244)
            button(panel, "aedf_no", t.close, 275, y, 201)
        elseif answer then
            button(panel, "aedf_yes", #rows > 0 and t.claim or t.review, 18, y, 144)
            button(panel, "aedf_no", #rows > 0 and t.next or t.skip, 166, y, 152)
            button(panel, "aedf_later", t.later, 322, y, 160)
        else
            button(panel, "aedf_no", t.close, 170, y, 160)
        end
        panel:PropagatePriority(99)
        panel:SetVisible(true)
        log("panel visible")
        core:add_listener(id, "ComponentLClickUp", function(ctx)
            return commands[ctx.string] ~= nil or locations[ctx.string] ~= nil or ctx.string == "aedf_yes" or ctx.string == "aedf_no" or ctx.string == "aedf_later"
        end, function(ctx)
            local target = locations[ctx.string]
            if commands[ctx.string] and cm:is_local_players_turn() then
                commands[ctx.string]()
            elseif target then
                cm:scroll_camera_to_region(a.config.archaon_faction_key, target, 0.4)
            elseif ctx.string == "aedf_later" then
                pause()
            elseif not answer or not cm:is_local_players_turn() then
                finish()
            else
                local yes = ctx.string == "aedf_yes"
                close()
                answer(yes)
            end
        end, true)
    end

    local function confirm(item, next_item, progress)
        local name = display_name("provinces_onscreen_", item.province)
        local text = (progress or "") .. name .. "\n" .. t.ruins .. " " .. item.count .. "  |  " .. t.evidence .. " " .. item.evidence
            .. "\n" .. t.focus .. "\n" .. t.confirm
        ask(text, function(yes)
            if yes then recover(item, true) end
            if next_item then next_item() else finish() end
        end, item.details, false, {{t.exclude, function()
            excluded[item.province] = true
            cm:set_saved_value("aedf_excluded", excluded)
            if next_item then next_item() else finish() end
        end}})
    end

    -- The campaign applies the ruins lock to every region, including inhabited towns.
    local function clear_occupied_lock(r)
        if not is_region(r) or r:is_abandoned() then return end
        local state = dm.persistent[r:name()]
        if state and state.devastation_culture == chaos
            and state.devastation_region_bundle == data.devastation_effect_bundle
            and r:has_effect_bundle(data.block_occupation_effect_bundle) then
            log(r:name() .. " occupied with Archaon lock, audit=" .. tostring(audit_only))
            if not audit_only then
                cm:remove_effect_bundle_from_region(data.block_occupation_effect_bundle, r:name())
            end
        end
    end

    local function scan(manual)
        if not active() then return end
        local seen, pending, automatic, unmarked = {}, {}, {}, {}
        local regions = cm:model():world():region_manager():region_list()
        for i = 0, regions:num_items() - 1 do
            local r = regions:item_at(i)
            if not automatic_only then clear_occupied_lock(r) end
            -- inspect requires a persistent claim. Skip engine lookups for unclaimed regions in Lite.
            if (not automatic_only or dm.persistent[r:name()])
                and dm:get_region_devastation_culture(r:name()) == v.invasion_culture_key then
                local area = r:event_area_name()
                if area and not seen[area] then
                    seen[area] = true
                    local item = inspect(r)
                    if item then
                        local group = item.auto and automatic or (item.evidence > 0 and pending or unmarked)
                        table.insert(group, item)
                    end
                end
            end
        end
        log("automatic=" .. #automatic .. " partial=" .. #pending .. " unmarked=" .. #unmarked .. " audit=" .. tostring(audit_only))
        if audit_only then return end
        for _, item in ipairs(automatic) do recover(item, false) end
        if automatic_only then return end
        if cm:get_saved_value("aedf_paused") or not cm:is_local_players_turn() then return end
        if #pending + #unmarked == 0 then
            if manual then ask(t.done) end
            return
        end
        local function review(group, i, done)
            local item = group[i]
            if not item then return done() end
            camera = camera or {cm:get_camera_position()}
            cm:scroll_camera_to_region(a.config.archaon_faction_key, item.focus, 0.6)
            confirm(item, function() review(group, i + 1, done) end, i .. "/" .. #group .. "  ")
        end
        local function review_unmarked()
            if not manual or #unmarked == 0 then return finish() end
            ask(t.none .. " (" .. #unmarked .. ")\n" .. t.skaven .. "\n" .. t.map .. "\n" .. t.pause, function(yes)
                if yes then review(unmarked, 1, finish) else finish() end
            end)
        end
        if #pending == 0 then return review_unmarked() end
        ask(t.partial .. " (" .. #pending .. ")\n" .. t.pending .. "\n" .. t.confirm .. "\n" .. t.map, function(yes)
            if yes then review(pending, 1, review_unmarked) else review_unmarked() end
        end)
    end

    local show_overview
    local function page(title, lines, first)
        local text = title .. " (" .. #lines .. ")\n"
        if #lines == 0 then text = text .. "\n" .. t.empty end
        for i=first,math.min(first+5,#lines) do text = text .. "\n" .. lines[i] end
        local actions = {{t.back, show_overview}}
        if first > 1 then
            table.insert(actions, 1, {t.prevPage, function() page(title, lines, first-6) end})
        end
        if first+6 <= #lines then
            table.insert(actions, 1, {t.nextPage, function() page(title, lines, first+6) end})
        end
        ask(text, nil, nil, false, actions)
    end
    -- Lua cannot tell whether the engine rendered the model. Only retry on request.
    local function refresh_ruins()
        if audit_only or not active() then return end
        local names = {}
        local regions = cm:model():world():region_manager():region_list()
        for i = 0, regions:num_items() - 1 do
            local r = regions:item_at(i)
            local key = r:name()
            local record = records[key]
            if r:is_abandoned() and r:has_effect_bundle(data.block_occupation_effect_bundle)
                and (not record or record.role ~= "Other")
                and r:settlement():settlement_type_key() == data.settlement_type then
                local culture = dm:get_region_devastation_culture(key)
                local state = dm.persistent[key]
                if not culture or culture == "" or (culture == chaos and state
                    and state.devastation_region_bundle == data.devastation_effect_bundle) then
                    local settlement = r:settlement()
                    log("refresh " .. key .. " primary=" .. (settlement:primary_building_chain() or "")
                        .. " display=" .. (settlement:display_primary_building_chain() or ""))
                    cm:set_settlement_devastated_state(settlement, data.settlement_state)
                    names[#names+1] = display_name("regions_onscreen_", key)
                end
            end
        end
        page(t.refresh, names, 1)
    end
    show_overview = function()
        local total = a.persistent.devastated_provinces_total
        local goal = a.config.mission_data.long_victory_mission.devastation_objective.total_provinces_to_devastate
        local bundles = cm:get_faction(a.config.archaon_faction_key):effect_bundles()
        local values = {}
        for i = 0, bundles:num_items() - 1 do
            local bundle = bundles:item_at(i)
            if bundle:key() == data.devastation_bonus_effect_bundle_key then
                local effects = bundle:effects()
                for j = 0, effects:num_items() - 1 do
                    local effect = effects:item_at(j)
                    values[effect:key()] = effect:value()
                end
                break
            end
        end
        local function bonus(key, fallback)
            local value = values[key]
            local amount = value and string.format("%+g%%", value) or (total == 0 and "0%" or t.unknown)
            local description = native("effects_description_" .. key, "")
            if description:find("%+n%", 1, true) then
                return (description:gsub("%%%+n%%", function() return amount end))
            end
            return fallback .. "   " .. amount
        end
        local tick = total >= goal and " [[img:ui/skins/default/bullet_point_tick.png]][[/img]]" or ""
        local text = "[[img:ui/flags/wh_main_chs_chaos/mon_24.png]][[/img]] " .. t.menu .. " [[img:icon_corruption_chs]][[/img]]"
            .. "\n" .. t.total .. "  " .. total .. "   |   " .. t.goal .. "  " .. goal .. tick
            .. "\n\n" .. bonus(data.devastation_bonus_effect_key_ward, t.ward)
            .. "\n" .. bonus(data.devastation_bonus_effect_key_upkeep, t.upkeep)
            .. "\n" .. bonus(data.devastation_bonus_effect_key_income, t.income)
        ask(text, function(yes)
            if not yes then return finish() end
            cm:set_saved_value("aedf_paused", false)
            scan(true)
        end, nil, true, {
            {t.credited, function()
                local names = {}
                for _,pk in ipairs(a.persistent.devastated_province_key_list) do
                    names[#names+1] = display_name("provinces_onscreen_", pk)
                end
                page(t.credited, names, 1)
            end},
            {t.history, function()
                local lines = {}
                for i=#history,1,-1 do
                    local entry = history[i]
                    local author = entry.role == "Archaon" and t.archaon or display_name("factions_screen_name_", entry.faction)
                    lines[#lines+1] = t.turn .. " " .. entry.turn .. "  " .. display_name("regions_onscreen_", entry.key) .. " - " .. author
                end
                page(t.history, lines, 1)
            end},
            {t.restore, function()
                excluded = {}
                cm:set_saved_value("aedf_excluded", excluded)
                show_overview()
            end},
            {t.refresh, refresh_ruins}
        })
    end

    local ready, opening = false, false
    local function install_menu()
        if not ready or audit_only or not active() then return end
        local root = core:get_ui_root()
        local bar = find_uicomponent(root, "menu_bar")
        button(bar or root, "aedf_menu", t.menu, menu_x, menu_y, 202)
        core:remove_listener("aedf_menu")
        core:add_listener("aedf_menu", "ComponentLClickUp", function(ctx)
            return ctx.string == "aedf_menu" and not opening
        end, function()
            log("menu clicked")
            opening = true
            cm:callback(function()
                opening = false
                if core:is_loading_screen_visible() or not cm:is_local_players_turn() or not active() then
                    return log("menu unavailable during loading or outside the player's turn")
                end
                log("opening overview")
                finish()
                show_overview()
            end, 0.1)
        end, true)
        log("menu ready")
    end

    local function initial_scan()
        log("initial scan started")
        scan(false)
        log("initial scan finished")
        if automatic_only then return end
        ready = true
        install_menu()
    end
    if audit_only then
        cm:callback(initial_scan, 2)
        core:add_listener("aedf_audit_raze", "CharacterRazedSettlement", active, function(ctx)
            local key = ctx:garrison_residence():region():name()
            log(key .. " razed by " .. ctx:character():faction():name())
            cm:callback(function() inspect(cm:get_region(key)) end, 0.5)
        end, true)
        return
    end
    if automatic_only then
        core:progress_on_loading_screen_dismissed(function()
            cm:callback(initial_scan, 10)
        end)
    else
        core:add_listener("aedf_occupied", "ScriptedEventRegionDevastated", function(ctx)
            return ctx:devastation_culture_key() == chaos and active() and not ctx:region():is_abandoned()
        end, function(ctx)
            local key = ctx:region():name()
            cm:callback(function() clear_occupied_lock(cm:get_region(key)) end, 0.5)
        end, true)
        cm:callback(function()
            core:progress_on_loading_screen_dismissed(initial_scan)
        end, 2)
        core:add_listener("aedf_path", "DilemmaChoiceMadeEvent", function(ctx)
            return ctx:dilemma() == a.config.short_victory_dilemma_key
        end, function() cm:callback(install_menu, 0.5) end, true)
        core:add_listener("aedf_turn_end", "FactionTurnEnd", function(ctx)
            return panel_open and ctx:faction():name() == a.config.archaon_faction_key
        end, finish, true)
    end

    core:add_listener("aedf_reoccupied", "RegionFactionChangeEvent", function(ctx)
        return records[ctx:region():name()] ~= nil and not ctx:region():is_abandoned()
    end, function(ctx)
        records[ctx:region():name()] = nil
        cm:set_saved_value("aedf_razes", records)
    end, true)

    core:add_listener("aedf_raze", "CharacterRazedSettlement", active, function(ctx)
        local key = ctx:garrison_residence():region():name()
        local faction = ctx:character():faction()
        local role = "Other"
        if a:is_archaon_or_archaon_vassal(faction) then
            role = faction:name() == a.config.archaon_faction_key and "Archaon" or "Direct vassal"
        end
        -- Preserve the relationship at the time of the raze, even if diplomacy later changes.
        records[key] = {faction=faction:name(), role=role}
        cm:set_saved_value("aedf_razes", records)
        log(key .. " razed by " .. faction:name() .. " (" .. role .. ")")
        if role == "Other" then return end
        history[#history+1] = {turn=cm:model():turn_number(), key=key, role=role, faction=faction:name()}
        cm:set_saved_value("aedf_history", history)
        cm:callback(function()
            local item = inspect(cm:get_region(key))
            if not item then return end
            if item.auto then
                recover(item, false)
            elseif ready and cm:is_local_players_turn() and not panel_open and not cm:get_saved_value("aedf_paused") then
                camera = {cm:get_camera_position()}
                confirm(item)
            end
        end, 0.5)
    end, true)
end)
