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

local function ask(text, answer, beside_map)
    local root = core:get_ui_root()
    local box = UIComponent(root:CreateComponent(id, "UI/Common UI/dialogue_box"))
    local label = find_uicomponent(root, id, "DY_text")
    if not label or not find_uicomponent(root, id, "button_tick") or not find_uicomponent(root, id, "button_cancel") then
        box:Destroy()
        log("Dialog unavailable")
        return
    end
    label:SetStateText(text, id)
    if beside_map then
        local width = core:get_screen_resolution()
        box:SetDockOffset(math.max(0, math.floor(width / 2) - 235), 0)
    end
    box:PropagatePriority(99)
    box:LockPriority()
    core:add_listener(id, "ComponentLClickUp", function(ctx)
        return (ctx.string == "button_tick" or ctx.string == "button_cancel")
            and uicomponent_descended_from(UIComponent(ctx.component), id)
    end, function(ctx)
        local yes = ctx.string == "button_tick"
        box:UnLockPriority()
        box:Destroy()
        cm:callback(function() answer(yes) end, 0.2)
    end, false)
end

cm:add_first_tick_callback(function()
    local a, v, dm = archaon_narrative, episode_vermintide, devastation_manager
    if not a or not v or not dm or cm:is_multiplayer() or not cm:is_faction_human(a.config.archaon_faction_key) then return end
    local data = a.config.devastation_data
    local chaos = a.config.devastation_culture_key
    local function active()
        return a:should_check_devastation(chaos)
    end

    local function inspect(region)
        if not active() or not is_region(region) then return end
        local key = region:name()
        if dm:get_region_devastation_culture(key) ~= v.invasion_culture_key then return end
        local province = region:province()
        if not is_province(province) then return end
        local pk = province:key()
        local credited = a.persistent.devastated_province_key_list
        if not credited or table.contains(credited, pk) then return end
        local area = region:regions_in_same_event_area()
        if not area or area:is_null_interface() then return end
        local n, marked, ruins = area:num_items(), 0, 0
        local details, evidence, focus = {}, 0, nil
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
                if blocked then
                    evidence = evidence + 1
                    status = "Archaon block"
                    if kind == data.settlement_type then
                        marked = marked + 1
                        status = "Both markers"
                    end
                elseif kind == data.settlement_type then
                    status = "Devastated"
                end
                if not focus or blocked then focus = r:name() end
            end
            details[#details + 1] = display_name("regions_onscreen_", r:name()) .. " - " .. status
            log(pk .. " " .. r:name() .. " abandoned=" .. tostring(abandoned) .. " blocked=" .. tostring(blocked) .. " type=" .. tostring(kind))
        end
        log(pk .. " Vermintide ruins=" .. ruins .. "/" .. n .. " Archaon=" .. marked)
        if ruins * 2 > n and a:should_region_be_devastated(region) then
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

    local function confirm(item, next_item, progress)
        local name = display_name("provinces_onscreen_", item.province)
        local text = (progress or "") .. name .. "\nRuins " .. item.count .. "  |  Archaon blocks " .. item.evidence
            .. "\n" .. table.concat(item.details, "\n") .. "\nClaim for Chaos?  Tick = claim, X = skip"
        ask(text, function(yes)
            if yes then recover(item, true) end
            if next_item then next_item() end
        end, true)
    end

    local function scan()
        if not active() then return end
        local seen, pending, automatic, unmarked = {}, {}, {}, {}
        local regions = cm:model():world():region_manager():region_list()
        for i = 0, regions:num_items() - 1 do
            local r = regions:item_at(i)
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
        if #pending + #unmarked == 0 then return end
        local camera
        local function finish()
            if camera then cm:set_camera_position(unpack(camera)) end
        end
        local function review(group, i, done)
            local item = group[i]
            if not item then return done() end
            camera = camera or {cm:get_camera_position()}
            cm:scroll_camera_to_region(a.config.archaon_faction_key, item.focus, 0.6)
            cm:callback(function()
                confirm(item, function() review(group, i + 1, done) end, i .. "/" .. #group .. "  ")
            end, 0.7)
        end
        local function review_unmarked()
            if #unmarked == 0 then return finish() end
            ask("No Archaon occupation block (" .. #unmarked .. ")\nThese ruins may be Skaven. No credit granted.\nReview on the map anyway?\nX skips this entire group.", function(yes)
                if yes then review(unmarked, 1, finish) else finish() end
            end)
        end
        if #pending == 0 then return review_unmarked() end
        ask("Partial Archaon evidence (" .. #pending .. ")\nThese provinces have not been credited.\nReview on the map?\nOnly claim land razed by Archaon or his vassals.", function(yes)
            if yes then review(pending, 1, review_unmarked) else review_unmarked() end
        end)
    end

    cm:callback(scan, 2)
    core:add_listener("aedf_raze", "CharacterRazedSettlement", function(ctx)
        return active() and a:is_archaon_or_archaon_vassal(ctx:character():faction())
    end, function(ctx)
        local key = ctx:garrison_residence():region():name()
        -- Allow vanilla listeners and the map activation queue to finish first.
        cm:callback(function()
            local item = inspect(cm:get_region(key))
            if not item or audit_only then return end
            if item.auto then
                recover(item, false)
            elseif cm:is_local_players_turn()
                and not find_uicomponent(core:get_ui_root(), id) then
                confirm(item)
            end
        end, 0.5)
    end, true)
end)
