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
local prompt, focus, restored
table.size=function(t) return #t end
local function list(items)
    return {is_null_interface=no, num_items=function() return #items end, item_at=function(_,i) return items[i+1] end}
end
local function stub(t) return setmetatable(t, {__index=function() return noop end}) end
cm = stub{
    get_camera_position=function() return 1,2,3,4,5 end,
    scroll_camera_to_region=function(_,_,key) focus=key end,
    set_camera_position=function(_,...) restored=table.concat({...},",") end,
    increase_scripted_mission_count=function() increments=increments+1 end,
    complete_scripted_mission_objective=function() completions=completions+1 end,
    is_multiplayer=no, is_faction_human=yes, is_new_game=yes, is_local_players_turn=yes,
    model=identity, world=identity, region_manager=identity, region_list=function() return list(regions) end,
    get_region=function(_,k) return regions[tonumber(k)] end,
    callback=function(_,fn) fn() end, get_campaign_ui_manager=identity, override=identity,
    get_faction=function() return {has_effect_bundle=no} end,
    create_new_custom_effect_bundle=function()
        effects = {}
        return {add_effect=function(_,_,_,v) table.insert(effects,v) end}
    end
}
core = stub{
    SetStateText=function(_,text) prompt=text end,
    get_screen_resolution=function() return 1920,1080 end,
    trigger_event=function(_,event)
        if event=="ScriptEventArchaonDevastatedProvince" and listeners.ArchaonDevastatesProvince then
            listeners.ArchaonDevastatesProvince[2]()
        end
    end,
    remove_listener=function(_,id) listeners[id]=nil end,
    add_listener=function(_,id,_,condition,action) listeners[id]={condition,action} end,
    trigger_custom_event=function(_,event,t)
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
find_uicomponent = function(_,_,child) if child then return core end end
common = {get_localised_string=function(key)
    if key=="regions_onscreen_1" then return "Clar Karond" end
    if key=="provinces_onscreen_peaks" then return "Obsidian Peaks" end
end}
dofile(campaign .. "wh3_campaign_devastation_manager.lua")
dofile(campaign .. "wh3_dlc29_archaon_narrative.lua")
local a,dm = archaon_narrative,devastation_manager
local v = {invasion_culture_key="skaven", devastated_province_bundle="episode", devastated_region_bundle="forced"}
episode_vermintide = v
local p = a.persistent
p.long_victory_condition_chosen_option_key="option_2"
a:add_victory_objective_listeners("option_2")
local function setup(ruins, marked)
    listeners.aedf_recovery=nil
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
        r.has_effect_bundle=function(_,k)
            if k=="forced" then return r.forced end
            return r.marked
        end
        r.settlement=identity
        r.settlement_type_key=function() return r.marked and a.config.devastation_data.settlement_type or "ordinary" end
        r.logical_position_x=noop
        r.logical_position_y=noop
        regions[i]=r
        dm.persistent[r:name()]={devastation_culture="skaven", devastation_region_bundle="episode"}
    end
end
local tick
cm.add_first_tick_callback=function(_,fn) tick=fn end
assert(loadstring(source))()
setup(3,3)
tick()
if audit then
    assert(dm.persistent["1"].devastation_culture=="skaven" and p.devastated_provinces_total==0 and not listeners.aedf_recovery)
    return
end
assert(p.devastated_provinces_total==1 and table.concat(effects,",")=="2,-2,2")
tick()
assert(p.devastated_provinces_total==1)
setup(2,2)
tick()
assert(p.devastated_provinces_total==0 and not listeners.aedf_recovery)
local function faction(name,master)
    return {name=function() return name end, master=function() return master end, is_null_interface=no}
end
local lord=faction(a.config.archaon_faction_key)
local function raze(f)
    local l=listeners.aedf_raze
    local ctx={character=identity, faction=function() return f end, garrison_residence=identity, region=function() return regions[3] end}
    if l[1](ctx) then l[2](ctx) end
end
regions[3].marked,regions[3].abandoned=true,true
raze(faction("ally"))
assert(p.devastated_provinces_total==0)
raze(faction("vassal",lord))
assert(p.devastated_provinces_total==1)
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
local function click(button) listeners.aedf_recovery[2]({string=button}) end
setup(3,1)
tick()
assert(prompt:find("Partial Archaon evidence",1,true))
click("button_tick")
assert(focus=="1" and prompt:find("1/1  Obsidian Peaks",1,true))
assert(prompt:find("Clar Karond - Both markers",1,true) and prompt:find("Ruins 3/4",1,true))
assert(prompt:find("2 - Ruin",1,true) and prompt:find("4 - Settled",1,true))
click("button_cancel")
assert(restored=="1,2,3,4,5" and p.devastated_provinces_total==0)
setup(4,0)
focus=nil
tick()
assert(prompt:find("No Archaon occupation block",1,true))
click("button_cancel")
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
assert(prompt:find("No Archaon occupation block (10)",1,true))
click("button_tick")
for i=1,10 do
    assert(prompt:find(i.."/10  province"..i,1,true) and focus==tostring(i*4-3))
    click("button_cancel")
end
assert(p.devastated_provinces_total==0 and restored=="1,2,3,4,5")
setup(3,1)
raze(lord)
assert(p.devastated_provinces_total==0)
click("button_tick")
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
click("button_tick")
click("button_cancel")
assert(p.devastated_provinces_total==0)
tick()
click("button_tick")
click("button_tick")
assert(p.devastated_provinces_total==1)
setup(3,3)
p.devastated_provinces_total=7
increments=0
raze(lord)
tick()
assert(p.devastated_provinces_total==8 and table.concat(effects,",")=="16,-16,16")
assert(increments==1 and completions==1)
setup(3,3)
p.long_victory_condition_chosen_option_key="option_1"
tick()
assert(p.devastated_provinces_total==0)
