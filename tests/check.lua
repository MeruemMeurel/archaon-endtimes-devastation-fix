-- Engine stand-ins. Load the original campaign manager and narrative from a separate dump.
local function noop() end
local function yes() return true end
local function no() return false end
local function identity(x) return x end
is_table = function(v) return type(v) == "table" end
is_string = function(v) return type(v) == "string" end
is_region, is_province, out = is_table, is_table, noop
table.contains = function(t, x) for _,v in ipairs(t) do if v == x then return true end end return false end
generate_SCRIPTED_COMPLETE_SHORT_VICTORY_objective = noop
generate_SCRIPTED_MISSION_objective = noop
generate_DESTROY_FACTION_objective = noop
local listeners, regions, effects = {}, {}, {}
local increments, completions = 0, 0
local prompt, focus, restored, selected
local panel_x, panel_y, width, height = nil, nil, 1920, 1080
local saved, labels = {}, {}
table.size=function(t) return #t end
local function list(items)
    return {is_null_interface=no, num_items=function() return #items end, item_at=function(_,i) return items[i+1] end}
end
local function stub(t) return setmetatable(t, {__index=function() return noop end}) end
cm = stub{
    set_saved_value=function(_,key,value) saved[key]=value end,
    get_saved_value=function(_,key) return saved[key] end,
    get_camera_position=function() return 1,2,3,4,5 end,
    scroll_camera_to_region=function(_,_,key) focus=key end,
    set_camera_position=function(_,...) restored=table.concat({...},",") end,
    increase_scripted_mission_count=function() increments=increments+1 end,
    complete_scripted_mission_objective=function() completions=completions+1 end,
    is_multiplayer=no, is_faction_human=yes, is_new_game=yes, is_local_players_turn=yes,
    turn_number=function() return 27 end, model=identity, world=identity, region_manager=identity, region_list=function() return list(regions) end,
    get_region=function(_,k) return regions[tonumber(k)] end,
    callback=function(_,fn) fn() end, get_campaign_ui_manager=identity, override=identity,
    get_faction=function() return {has_effect_bundle=no, effect_bundles=function() error("Unexpected effect query") end} end,
    create_new_custom_effect_bundle=function()
        effects = {}
        return {add_effect=function(_,_,_,v) table.insert(effects,v) end}
    end
}
local components={}
core = stub{
    progress_on_loading_screen_dismissed=function(_,fn) fn() end,
    is_loading_screen_visible=no,
    get_or_create_component=function(_,key,path)
        assert(not path:find("dialogue_box"))
        components[key]=stub{key=key,SetStateText=function(_,text) prompt=text end,
            Destroy=function() components[key]=nil end,
            Position=function() error("unexpected HUD position query") end,
            SetDockOffset=function(_,x,y) if key=="aedf_recovery" then panel_x,panel_y=x,y end end}
        return components[key]
    end,
    get_screen_resolution=function() return width,height end,
    trigger_event=function(_,event)
        if event=="ScriptEventArchaonDevastatedProvince" and listeners.ArchaonDevastatesProvince then
            listeners.ArchaonDevastatesProvince[2]()
        end
    end,
    remove_listener=function(_,id) listeners[id]=nil end,
    add_listener=function(_,id,_,condition,action) listeners[id]={condition,action} end,
    trigger_custom_event=function(_,event,t)
        if event == "ScriptedEventRegionDevastated" then
            local ctx = {region=function() return t.region_obj end, devastation_culture_key=function() return t.devastation_culture_key end}
            local l = listeners.Archaon_ScriptedEventRegionDevastated
            if l[1](ctx) then l[2](ctx) end
            local cleanup = listeners.aedf_occupied
            if cleanup and cleanup[1](ctx) then cleanup[2](ctx) end
        end
        if event == "DevastationAddedToArea" then
            local l = listeners.Archaon_DevastationAddedToArea
            local ctx = {region_key=function() return t.region_key end, devastation_culture_key=function() return t.devastation_culture_key end}
            if l[1](ctx) then l[2](ctx) end
        end
    end,
    get_ui_root=identity, CreateComponent=identity
}
climate_change = stub{}
UIComponent, uicomponent_descended_from = identity, yes
find_uicomponent = function(parent,child)
    if components[child] then return components[child] end
    if child=="menu_bar" then return core end
    if child=="button_txt" then return stub{SetText=function(_,text) labels[parent.key]=text end} end
end
common = {call_context_command=function(context,cqi,command)
    assert(context=="CcoCampaignSettlement" and command=="SelectAndZoom(false)")
    selected=cqi
    focus=tostring(cqi-100)
end, get_localised_string=function(key)
    if key=="regions_onscreen_1" then return "Clar Karond" end
    if key=="provinces_onscreen_peaks" then return "Obsidian Peaks" end
end}
dofile(campaign .. "wh3_campaign_devastation_manager.lua")
dofile(campaign .. "wh3_dlc29_archaon_narrative.lua")
local a,dm = archaon_narrative,devastation_manager
local block = a.config.devastation_data.block_occupation_effect_bundle
cm.apply_effect_bundle_to_region=function(_,bundle,key)
    if bundle==block then cm:get_region(key).blocked=true end
end
cm.remove_effect_bundle_from_region=function(_,bundle,key)
    if bundle==block then cm:get_region(key).blocked=false end
end
local v = {invasion_culture_key="skaven", devastated_province_bundle="episode", devastated_region_bundle="forced"}
episode_vermintide = v
assert(loadstring(invasion_rule))()
v.is_main_invasion_active=yes
v.invasion_faction_key="invasion"
v.devastation_climate_key="vermintide_devastation"
cm.shared_states_manager=identity
local p = a.persistent
p.long_victory_condition_chosen_option_key="option_2"
a:add_victory_objective_listeners("option_2")
local function setup(ruins, marked)
    listeners.aedf_recovery=nil
    saved,labels={},{}
    regions={}
    p.devastated_province_key_list={}
    p.devastated_provinces_total=0
    for i=1,4 do
        local r={abandoned=i<=ruins, marked=i<=marked, is_null_interface=no}
        r.name=function() return tostring(i) end
        r.province=function() return {key=function() return "peaks" end} end
        r.regions_in_same_event_area=function() return list(regions) end
        r.event_area_name=function() return "area" end
        r.is_abandoned=function() return r.abandoned end
        r.owning_faction=function() return {name=function() return "neutral" end} end
        r.has_effect_bundle=function(_,k)
            if k=="forced" then return r.forced end
            if k==block and r.blocked~=nil then return r.blocked end
            return r.marked
        end
        r.settlement=identity
        r.cqi=function() return 100+tonumber(r:name()) end
        r.primary_building_chain=noop
        r.display_primary_building_chain=noop
        r.settlement_type_key=function() return r.marked and a.config.devastation_data.settlement_type or "ordinary" end
        r.logical_position_x=noop
        r.logical_position_y=noop
        regions[i]=r
        dm.persistent[r:name()]={devastation_culture="skaven", devastation_region_bundle="episode"}
    end
end
local tick
cm.add_first_tick_callback=function(_,fn) tick=fn end
if lite then
    local function forbidden() error("UI access in Lite") end
    core.get_ui_root,core.get_or_create_component=forbidden,forbidden
    cm.get_camera_position,cm.scroll_camera_to_region,cm.set_camera_position=forbidden,forbidden,forbidden
    cm.set_settlement_devastated_state,common.get_localised_string=forbidden,forbidden
    local remove_bundle=cm.remove_effect_bundle_from_region
    cm.remove_effect_bundle_from_region=function(self,bundle,key)
        assert(bundle~=block,"Lite removed the occupation lock")
        remove_bundle(self,bundle,key)
    end
end
assert(loadstring(source))()
setup(3,3)
if lite then
    local dismissed,scan
    local callback,progress=cm.callback,core.progress_on_loading_screen_dismissed
    core.progress_on_loading_screen_dismissed=function(_,fn) dismissed=fn end
    cm.callback=function(_,fn,seconds) assert(seconds==10 and not scan);scan=fn end
    tick()
    assert(dismissed and not scan and not listeners.aedf_occupied)
    dismissed()
    assert(scan and p.devastated_provinces_total==0)
    cm.callback,core.progress_on_loading_screen_dismissed=callback,progress
    scan()
else
    tick()
end
if audit then
    regions[4].blocked=true
    dm.persistent["4"]={devastation_culture=a.config.devastation_culture_key,
        devastation_region_bundle=a.config.devastation_data.devastation_effect_bundle}
    tick()
    assert(regions[4].blocked and not listeners.aedf_occupied)
    assert(not listeners.aedf_raze and not listeners.aedf_menu and next(saved)==nil)
    assert(dm.persistent["1"].devastation_culture=="skaven" and p.devastated_provinces_total==0 and not listeners.aedf_recovery)
    return
end
assert(p.devastated_provinces_total==1 and table.concat(effects,",")=="2,-2,2")
assert(regions[1].blocked and regions[2].blocked and regions[3].blocked)
assert(regions[4].blocked)
regions[4].blocked=true
tick()
assert(regions[4].blocked and regions[1].blocked)
assert(p.devastated_provinces_total==1)
setup(2,2)
regions[4].blocked=true
tick()
assert(regions[4].blocked, "Must leave unrelated occupation locks alone")
assert(p.devastated_provinces_total==0 and not listeners.aedf_recovery)
local function faction(name,master)
    return {name=function() return name end, master=function() return master end, is_null_interface=no}
end
local lord=faction(a.config.archaon_faction_key)
local function raze(f,i)
    local l=listeners.aedf_raze
    local ctx={character=identity, faction=function() return f end, garrison_residence=identity, region=function() return regions[i or 3] end}
    if l[1](ctx) then l[2](ctx) end
end
regions[3].marked,regions[3].abandoned=true,true
raze(faction("ally"))
assert(p.devastated_provinces_total==0)
raze(faction("vassal",lord))
assert(p.devastated_provinces_total==1)
-- Start with a clean area and let the vanilla scripts decide the initial claim.
for _,crisis in ipairs({true,false}) do
    setup(0,0)
    dm.persistent={}
    v.is_main_invasion_active=crisis and yes or no
    tick()
    for i=1,3 do
        regions[i].abandoned=true
        local owner=dm:update_province_devastation_for_region(tostring(i))
        if i<3 then
            assert(not owner)
        else
            assert(owner==(crisis and "skaven" or a.config.devastation_culture_key))
        end
        raze(i==3 and faction("vassal",lord) or lord,i)
        assert(p.devastated_provinces_total==(i==3 and 1 or 0))
    end
    assert(dm.persistent["4"].devastation_culture==a.config.devastation_culture_key)
    assert(regions[4].blocked and regions[3].blocked)
    tick()
    assert(p.devastated_provinces_total==1)
end
v.is_main_invasion_active=yes
setup(4,3)
regions[1].forced=true
tick()
assert(p.devastated_provinces_total==0 and not listeners.aedf_recovery)
setup(4,3)
dm.persistent["2"].devastation_region_bundle="thanquol"
tick()
assert(p.devastated_provinces_total==0 and not listeners.aedf_recovery)
setup(4,3)
p.devastated_province_key_list={"peaks"}
tick()
assert(p.devastated_provinces_total==0)
if lite then
    setup(3,1)
    tick()
    raze(lord,1)
    assert(p.devastated_provinces_total==0 and not listeners.aedf_recovery and not listeners.aedf_menu)
    setup(3,3)
    saved.aedf_excluded={peaks=true}
    tick()
    assert(p.devastated_provinces_total==0 and not listeners.aedf_path and not listeners.aedf_turn_end)
    return
end
local function click(button)
    local l=listeners[button=="aedf_menu" and button or "aedf_recovery"]
    local ctx={string=button}
    assert(l and l[1](ctx), button)
    l[2](ctx)
end
setup(3,1)
tick()
assert(not listeners.aedf_recovery)
click("aedf_menu")
click("aedf_yes")
assert(prompt:find("Partial Archaon evidence",1,true))
click("aedf_yes")
assert(focus=="1" and selected==101 and prompt:find("1/1  Obsidian Peaks",1,true))
assert(labels.aedf_region_1=="Clar Karond - Both markers" and prompt:find("Ruins 3/4",1,true))
assert(labels.aedf_region_2=="2 - Ruin" and labels.aedf_region_4=="4 - Settled")
assert(not listeners.aedf_recovery[1]({string="settlement_panel"}))
click("aedf_region_2")
assert(focus=="2" and selected==102 and p.devastated_provinces_total==0)
regions[3].cqi=function() return 0 end
click("aedf_region_3")
assert(focus=="3" and selected==102 and p.devastated_provinces_total==0)
click("aedf_later")
assert(saved.aedf_paused and not listeners.aedf_recovery)
tick()
assert(not listeners.aedf_recovery and labels.aedf_menu=="The End Times")
click("aedf_menu")
assert(saved.aedf_paused and prompt:find("Devastated provinces  0",1,true))
click("aedf_no")
assert(saved.aedf_paused and not listeners.aedf_recovery)
click("aedf_menu")
click("aedf_yes")
assert(not saved.aedf_paused and listeners.aedf_recovery)
click("aedf_yes")
click("aedf_no")
assert(restored=="1,2,3,4,5" and p.devastated_provinces_total==0)
setup(4,0)
focus=nil
tick()
assert(not listeners.aedf_recovery)
click("aedf_menu")
click("aedf_yes")
assert(prompt:find("No Archaon evidence",1,true))
click("aedf_no")
assert(not focus and p.devastated_provinces_total==0)
local ten={}
for i=1,10 do
    setup(4,0)
    local area=regions
    for _,r in ipairs(area) do
        local key=tostring(#ten+1)
        r.name=function() return key end
        r.event_area_name=function() return "area"..i end
        r.province=function() return {key=function() return "province"..i end} end
        r.regions_in_same_event_area=function() return list(area) end
        dm.persistent[key]=dm.persistent["1"]
        table.insert(ten,r)
    end
end
regions=ten
tick()
click("aedf_menu")
click("aedf_yes")
assert(prompt:find("No Archaon evidence (10)",1,true))
click("aedf_yes")
for i=1,10 do
    assert(prompt:find(i.."/10  province"..i,1,true) and focus==tostring(i*4-3))
    click("aedf_no")
end
assert(p.devastated_provinces_total==0 and restored=="1,2,3,4,5")
for i=1,9,4 do
    ten[i].marked=true
    ten[i].settlement_type_key=function() return "ordinary" end
end
click("aedf_menu")
click("aedf_yes")
assert(prompt:find("Partial Archaon evidence (3)",1,true))
click("aedf_yes")
for i=1,3 do
    assert(labels.aedf_region_1:find("Archaon block",1,true))
    click("aedf_yes")
end
assert(prompt:find("No Archaon evidence (7)",1,true))
assert(p.devastated_provinces_total==3)
click("aedf_menu")
click("aedf_yes")
assert(prompt:find("No Archaon evidence (7)",1,true) and p.devastated_provinces_total==3)
click("aedf_later")
setup(3,1)
tick()
click("aedf_menu")
click("aedf_yes")
click("aedf_yes")
click("aedf_action_1")
assert(saved.aedf_excluded.peaks and p.devastated_provinces_total==0)
tick()
assert(not listeners.aedf_recovery)
click("aedf_menu")
click("aedf_action_3")
assert(not saved.aedf_excluded.peaks)
click("aedf_yes")
assert(prompt:find("Partial Archaon evidence (1)",1,true))
click("aedf_no")
setup(0,0)
tick()
regions[1].abandoned=true
raze(lord,1)
regions[2].abandoned=true
raze(faction("vassal",lord),2)
assert(saved.aedf_razes["2"].role=="Direct vassal" and saved.aedf_razes["2"].faction=="vassal")
tick()
regions[3].abandoned=true
raze(lord,3)
assert(p.devastated_provinces_total==1)
tick()
assert(p.devastated_provinces_total==1)
click("aedf_menu")
click("aedf_action_1")
assert(prompt:find("Credited provinces (1)",1,true) and prompt:find("Obsidian Peaks",1,true))
click("aedf_action_1")
click("aedf_action_2")
assert(prompt:find("Raze history (3)",1,true) and prompt:find("Turn 27  Clar Karond - Archaon",1,true))
assert(prompt:find("2 - vassal",1,true))
click("aedf_no")
assert(#saved.aedf_history==3)
setup(0,0)
tick()
for i=1,7 do raze(lord,1) end
click("aedf_menu")
click("aedf_action_2")
assert(labels.aedf_action_1=="Next page")
click("aedf_action_1")
assert(labels.aedf_action_1=="Previous page")
click("aedf_action_1")
assert(labels.aedf_action_1=="Next page")
click("aedf_no")
setup(2,0)
tick()
raze(lord,1)
regions[1].abandoned=false
local change={region=function() return regions[1] end}
local listener=listeners.aedf_reoccupied
assert(listener[1](change))
listener[2](change)
assert(saved.aedf_razes["1"]==nil)
regions[1].abandoned=true
raze(faction("other"),1)
regions[3].abandoned=true
raze(lord,3)
assert(not listeners.aedf_recovery and p.devastated_provinces_total==0)
setup(3,1)
tick()
raze(lord)
assert(p.devastated_provinces_total==0 and not listeners.aedf_recovery)
click("aedf_menu")
click("aedf_yes")
click("aedf_yes")
click("aedf_yes")
assert(p.devastated_provinces_total==1)
setup(3,3)
dm.persistent={}
local get_culture=dm.get_region_devastation_culture
dm.get_region_devastation_culture=function() return nil end
tick()
assert(p.devastated_provinces_total==0 and not listeners.aedf_recovery)
dm.get_region_devastation_culture=get_culture
setup(4,0)
tick()
click("aedf_menu")
click("aedf_yes")
click("aedf_yes")
click("aedf_no")
assert(p.devastated_provinces_total==0)
tick()
click("aedf_menu")
click("aedf_yes")
click("aedf_yes")
click("aedf_yes")
assert(p.devastated_provinces_total==1)
setup(3,3)
p.devastated_provinces_total=7
increments=0
raze(lord)
tick()
assert(p.devastated_provinces_total==8 and table.concat(effects,",")=="16,-16,16")
assert(increments==1 and completions==1)
p.devastated_provinces_total=10
click("aedf_menu")
assert(prompt:find("Devastated provinces  10",1,true) and prompt:find("Goal  8",1,true))
assert(prompt:find("+20%",1,true) and prompt:find("-20%",1,true) and prompt:find("Expected bonuses",1,true) and prompt:find("bullet_point_tick.png",1,true))
click("aedf_no")
setup(3,3)
p.long_victory_condition_chosen_option_key="option_1"
tick()
assert(p.devastated_provinces_total==0)

p.long_victory_condition_chosen_option_key="option_2"
local original=common.get_localised_string
local words={}
common.get_localised_string=function(key) return words[key] or original(key) or key end
for victory,title in pairs({
    Victory="The End Times", Vittoria="Fine dei Tempi", Victoire="La Fin des Temps",
    Sieg="Die Endzeit", Victoria="El Fin de los Tiempos", ["Vítězství"]="Konec časů",
    ["승리"]="엔드 타임", ["Zwycięstwo"]="Koniec Czasów", ["Vitória"]="Fim dos Tempos",
    ["Победа"]="Конец Времён", ["胜利"]="终焉之时", ["勝利"]="終焉之時", Zafer="Son Zamanlar",
    Unknown="The End Times"
}) do
    setup(0,0)
    words.random_localisation_strings_string_victory= " [[b]]"..victory.."[[/b]] "
    tick()
    assert(labels.aedf_menu==title,victory)
end
setup(3,0)
saved.aedf_razes={["1"]={role="Direct vassal",faction="ally"}}
words={campaign_localised_strings_string_turn="Turno"}
tick()
assert(labels.aedf_menu=="The End Times") -- ambiguous across three languages
words.random_localisation_strings_string_yes="Sì"
tick()
assert(labels.aedf_menu=="Fine dei Tempi")
click("aedf_menu")
click("aedf_yes")
click("aedf_yes")
assert(labels.aedf_region_1=="Clar Karond - Vassallo diretto")
click("aedf_menu")
assert(prompt:find("Bonus previsti",1,true) and prompt:find("0%",1,true))
assert(saved.aedf_razes["1"].role=="Direct vassal")

words={}
setup(3,0)
regions[3].marked=true
selected=nil
tick()
click("aedf_menu")
click("aedf_yes")
assert(selected==nil)
click("aedf_yes")
assert(selected==103 and p.devastated_provinces_total==0)
click("aedf_later")
-- Reproduce a slow load, immediate opening on click and a blocked turn.
setup(2,2)
components={}
listeners.aedf_menu=nil
local pending,dismissed={},nil
cm.callback=function(_,fn) pending[#pending+1]=fn end
core.progress_on_loading_screen_dismissed=function(_,fn) dismissed=fn end
tick()
assert(dismissed and not listeners.aedf_menu and #pending==0)
dismissed()
assert(#pending==1 and not components.aedf_menu)
table.remove(pending,1)()
assert(components.aedf_menu and not components.aedf_recovery)
click("aedf_menu")
assert(#pending==0 and components.aedf_recovery and panel_x==16 and panel_y==88)
click("aedf_no")
cm.is_local_players_turn=no
assert(not listeners.aedf_menu[1]({string="aedf_menu"}))
cm.is_local_players_turn=yes
core.is_loading_screen_visible=yes
assert(not listeners.aedf_menu[1]({string="aedf_menu"}))
assert(not components.aedf_recovery)

-- A failed frame must leave no active panel or click handler. A retry should work.
core.is_loading_screen_visible=no
local create=core.get_or_create_component
core.get_or_create_component=function(self,key,path,parent)
    local component=create(self,key,path,parent)
    if key=="aedf_recovery" then
        component.SetStateText=function() error("frame unavailable") end
    end
    return component
end
click("aedf_menu")
assert(#pending==0)
assert(not components.aedf_recovery and not listeners.aedf_recovery)
core.get_or_create_component=create
cm.get_faction=function() error("overview queried a live faction") end
common.get_localised_string=function() error("overview queried game text") end
for _,total in ipairs({0,1,8,12}) do
    p.devastated_provinces_total=total
    click("aedf_menu")
    assert(#pending==0)
    assert(components.aedf_recovery and listeners.aedf_recovery)
    assert(prompt:find("Expected bonuses",1,true) and prompt:find(tostring(total*2).."%",1,true))
    assert(components.aedf_divider and prompt:find("mon_24.png",1,true))
    click("aedf_no")
    assert(not components.aedf_recovery and not listeners.aedf_recovery)
end
