-- Quake 1 Multiworld PopTracker pack
local variant = Tracker.ActiveVariantUID
if variant == nil or variant == "" or variant == "standard" then
    variant = "quake"
end
Q1_VARIANT = variant

-- skip per-item logic refreshes while autotracking applies many items at once
Tracker.AllowDeferredLogicUpdate = true

ScriptHost:LoadScript("scripts/logic.lua")
ScriptHost:LoadScript("scripts/data/" .. variant .. ".lua")

Tracker:AddItems("items/" .. variant .. ".json")
Tracker:AddMaps("maps/" .. variant .. ".json")
Tracker:AddLocations("locations/" .. variant .. ".json")
Tracker:AddLayouts("layouts/" .. variant .. ".json")

Q1.init_watches()

if Archipelago then
    ScriptHost:LoadScript("scripts/autotracking.lua")
end
