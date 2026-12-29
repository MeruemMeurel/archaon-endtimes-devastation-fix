local audit_only = false
local id = "aedf_recovery"

local function log(text)
    out("[AEDF] " .. text)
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
            local status = "Settled"
            if abandoned then
                ruins = ruins + 1
                status = "Ruin"
                local record = records[r:name()]
                if record and record.role == "Other" then
                    status = "Other faction"
                    other = other + 1
                elseif record then
                    status = record.role
                    evidence = evidence + 1
                    marked = marked + 1
                elseif blocked then
                    evidence = evidence + 1
                    status = "Archaon block"
                    if kind == data.settlement_type then
                        marked = marked + 1
                        status = "Both markers"
                    end
                elseif kind == data.settlement_type then
                    status = "Devastated"
                end
                if not focus or blocked or (record and record.role ~= "Other") then focus = r:name() end
            end
            details[#details + 1] = {key=r:name(), text=display_name("regions_onscreen_", r:name()) .. " - " .. status}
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

    local panel, camera
    local function close()
        core:remove_listener(id)
        if panel then panel:Destroy() end
        panel = nil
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
        local height = (overview and 231 or (not answer and 244 or 164)) + #rows * 37 + (actions and #actions * 37 or 0)
        local w,h = core:get_screen_resolution()
        panel = core:get_or_create_component(id, "ui/templates/panel_frame.twui.xml")
        panel:Resize(438, height, false)
        panel:SetDockingPoint(1)
        panel:SetDockOffset(math.max(0, w - 455), math.max(0, math.floor((h - height) / 2)))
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
            divider:SetDockOffset(56, 149)
            divider:SetInteractive(false)
        end
        for i,action in ipairs(actions or {}) do
            local key = "aedf_action_" .. i
            commands[key] = action[2]
            button(panel, key, action[1], 18, height - 52 - (#actions-i+1)*37, 402)
        end
        for i,row in ipairs(rows) do
            local key = "aedf_region_" .. i
            locations[key] = row.key
            button(panel, key, row.text, 18, 98 + (i-1)*37, 402)
        end
        local y = height - 52
        if overview then
            button(panel, "aedf_yes", "Review provinces", 26, y, 198)
            button(panel, "aedf_no", "Close", 234, y, 178)
        elseif answer then
            button(panel, "aedf_yes", #rows > 0 and "Claim" or "Review", 18, y, 118)
            button(panel, "aedf_no", #rows > 0 and "Next" or "Skip group", 139, y, 132)
            button(panel, "aedf_later", "Skip for now", 274, y, 146)
        else
            button(panel, "aedf_no", "Close", 139, y, 160)
        end
        panel:PropagatePriority(99)
        panel:SetVisible(true)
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
        local text = (progress or "") .. name .. "\nRuins " .. item.count .. "  |  Archaon evidence " .. item.evidence
            .. "\nClick a settlement to find it on the map.\nOnly claim if you or your vassals razed over half."
        ask(text, function(yes)
            if yes then recover(item, true) end
            if next_item then next_item() else finish() end
        end, item.details, false, {{"Exclude until restored", function()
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
            clear_occupied_lock(r)
            if dm:get_region_devastation_culture(r:name()) == v.invasion_culture_key then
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
        if cm:get_saved_value("aedf_paused") or not cm:is_local_players_turn() then return end
        if #pending + #unmarked == 0 then
            if manual then ask("No provinces to review right now.") end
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
            ask("No Archaon evidence (" .. #unmarked .. ")\nThese may be Skaven ruins. None count yet.\nReview them on the map?\nSkip for now pauses prompts until you return.", function(yes)
                if yes then review(unmarked, 1, finish) else finish() end
            end)
        end
        if #pending == 0 then return review_unmarked() end
        ask("Partial Archaon evidence (" .. #pending .. ")\nThese provinces don't count toward your total yet.\nDid you or your vassals raze over half?\nCheck each province on the map.", function(yes)
            if yes then review(pending, 1, review_unmarked) else review_unmarked() end
        end)
    end

    local show_overview
    local function page(title, lines, first)
        local text = title .. " (" .. #lines .. ")\n"
        if #lines == 0 then text = text .. "\nNo entries yet." end
        for i=first,math.min(first+5,#lines) do text = text .. "\n" .. lines[i] end
        local actions = {{"Back to The End Times", show_overview}}
        if first > 1 then
            table.insert(actions, 1, {"Previous page", function() page(title, lines, first-6) end})
        end
        if first+6 <= #lines then
            table.insert(actions, 1, {"Next page", function() page(title, lines, first+6) end})
        end
        ask(text, nil, nil, false, actions)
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
        local function percent(key)
            local value = values[key]
            if value == nil then return total == 0 and "0%" or "Unavailable" end
            return string.format("%+g%%", value)
        end
        local tick = total >= goal and " [[img:ui/skins/default/bullet_point_tick.png]][[/img]]" or ""
        local text = "[[img:ui/flags/wh_main_chs_chaos/mon_24.png]][[/img]] The End Times [[img:icon_corruption_chs]][[/img]]"
            .. "\nDevastated provinces  " .. total .. "   |   Goal  " .. goal .. tick
            .. "\n\nWard save for the leader's army   " .. percent(data.devastation_bonus_effect_key_ward)
            .. "\nArmy upkeep   " .. percent(data.devastation_bonus_effect_key_upkeep)
            .. "\nIncome from razing, looting and sacking   " .. percent(data.devastation_bonus_effect_key_income)
        ask(text, function(yes)
            if not yes then return finish() end
            cm:set_saved_value("aedf_paused", false)
            scan(true)
        end, nil, true, {
            {"Credited provinces", function()
                local names = {}
                for _,pk in ipairs(a.persistent.devastated_province_key_list) do
                    names[#names+1] = display_name("provinces_onscreen_", pk)
                end
                page("Credited provinces", names, 1)
            end},
            {"Raze history", function()
                local lines = {}
                for i=#history,1,-1 do
                    local entry = history[i]
                    local author = entry.role == "Archaon" and entry.role or display_name("factions_screen_name_", entry.faction)
                    lines[#lines+1] = "T" .. entry.turn .. "  " .. display_name("regions_onscreen_", entry.key) .. " - " .. author
                end
                page("Raze history", lines, 1)
            end},
            {"Restore all excluded provinces", function()
                excluded = {}
                cm:set_saved_value("aedf_excluded", excluded)
                show_overview()
            end}
        })
    end

    local function install_menu()
        if audit_only or not active() then return end
        local root = core:get_ui_root()
        local bar = find_uicomponent(root, "menu_bar")
        button(bar or root, "aedf_menu", "The End Times", 16, 48, 150)
        core:remove_listener("aedf_menu")
        core:add_listener("aedf_menu", "ComponentLClickUp", function(ctx)
            return ctx.string == "aedf_menu" and cm:is_local_players_turn() and active()
        end, function()
            finish()
            show_overview()
        end, true)
    end

    local function initial_scan()
        if not panel then scan(false) end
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
    cm:callback(install_menu, 1)
    core:add_listener("aedf_occupied", "ScriptedEventRegionDevastated", function(ctx)
        return ctx:devastation_culture_key() == chaos and active() and not ctx:region():is_abandoned()
    end, function(ctx)
        local key = ctx:region():name()
        cm:callback(function() clear_occupied_lock(cm:get_region(key)) end, 0.5)
    end, true)
    cm:callback(initial_scan, 2)
    core:add_listener("aedf_path", "DilemmaChoiceMadeEvent", function(ctx)
        return ctx:dilemma() == a.config.short_victory_dilemma_key
    end, function() cm:callback(install_menu, 0.5) end, true)
    core:add_listener("aedf_turn_end", "FactionTurnEnd", function(ctx)
        return panel ~= nil and ctx:faction():name() == a.config.archaon_faction_key
    end, finish, true)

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
            elseif cm:is_local_players_turn() and not panel and not cm:get_saved_value("aedf_paused") then
                camera = {cm:get_camera_position()}
                confirm(item)
            end
        end, 0.5)
    end, true)
end)
