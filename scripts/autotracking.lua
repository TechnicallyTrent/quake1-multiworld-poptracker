-- Archipelago autotracking for the Quake 1 apworld
ScriptHost:LoadScript("scripts/autotracking/item_mapping.lua")
ScriptHost:LoadScript("scripts/autotracking/location_mapping.lua")

-- basegame values this pack supports: 0 = Quake (Episodes 1-4), 4 = Dimension of the Past (Episode 5)
local SUPPORTED_BASEGAME = { [0] = true, [4] = true }
local CUR_INDEX = -1

local function set_stage(code, value)
    local obj = Tracker:FindObjectForCode(code)
    if obj and value ~= nil then obj.CurrentStage = tonumber(value) or 0 end
end

local function set_active(code, value)
    local obj = Tracker:FindObjectForCode(code)
    if obj and value ~= nil then obj.Active = (value == true or value == 1) end
end

local function reset_items()
    for _, v in pairs(ITEM_MAPPING) do
        local obj = Tracker:FindObjectForCode(v[1])
        if obj then
            if v[2] == "toggle" then
                obj.Active = false
            elseif v[2] == "consumable" then
                obj.AcquiredCount = 0
            end
        end
    end
end

local function reset_locations()
    for _, path in pairs(LOCATION_MAPPING) do
        local obj = Tracker:FindObjectForCode(path)
        if obj then obj.AvailableChestCount = obj.ChestCount end
    end
end

function onClear(slot_data)
    Tracker.BulkUpdate = true
    CUR_INDEX = -1
    reset_items()
    reset_locations()
    Q1.slot = nil

    if slot_data then
        local opts = slot_data.options or {}
        -- options -> settings items
        set_stage("setting_logic", opts.logic_difficulty)
        set_stage("setting_health", opts.difficulty)
        set_stage("setting_skill", opts.skill_level)
        set_active("setting_unlock_abilities", opts.unlock_abilities)
        set_active("setting_unlock_interact", opts.unlock_interact)
        set_active("setting_damage_remover", opts.damage_remover_abilities)
        -- "Use Episode N" is relative to the chosen game: Quake uses episode1-4 (episode5 is
        -- ignored); Dimension of the Past has a single episode switched by episode1, shown here as E5.
        local on = function(v) return v == true or v == 1 end
        if tonumber(opts.basegame or 0) == 4 then
            for n = 1, 4 do set_active("setting_ep" .. n, false) end
            set_active("setting_ep5", on(opts.episode1))
        else
            for n = 1, 4 do set_active("setting_ep" .. n, on(opts["episode" .. n])) end
            set_active("setting_ep5", false)
        end

        local slot = { levels = {}, locations = {} }
        for _, id in ipairs(slot_data.levels or {}) do
            local prefix = UNLOCK_ID_TO_PREFIX[id]
            if prefix then slot.levels[prefix] = true end
        end
        for _, id in ipairs(slot_data.locations or {}) do
            slot.locations[id] = true
        end
        Q1.slot = slot

        -- goal: show the required counts as the max of the goal counters
        local goal = slot_data.goal or {}
        for name, code in pairs({ Exit = "goal_exit", Secret = "goal_secret", Boss = "goal_boss" }) do
            local obj = Tracker:FindObjectForCode(code)
            if obj and goal[name] and goal[name].count and goal[name].count > 0 then
                obj.MaxCount = goal[name].count
            end
        end

        local bg = tonumber(opts.basegame or 0) or 0
        if not SUPPORTED_BASEGAME[bg] then
            print("Quake AP: this slot uses an expansion (basegame " .. bg .. "); this pack only " ..
                "covers Quake Episodes 1-5, so its locations will not show.")
        end
    end

    Q1.invalidate()
    Tracker.BulkUpdate = false
end

function onItem(index, item_id, item_name, player_number)
    if index <= CUR_INDEX then return end
    CUR_INDEX = index
    local v = ITEM_MAPPING[item_id]
    if not v then return end
    local obj = Tracker:FindObjectForCode(v[1])
    if not obj then return end
    if v[2] == "toggle" then
        obj.Active = true
    elseif v[2] == "consumable" then
        obj.AcquiredCount = obj.AcquiredCount + obj.Increment
    end
end

function onLocation(location_id, location_name)
    local path = LOCATION_MAPPING[location_id]
    if not path then return end
    local obj = Tracker:FindObjectForCode(path)
    if obj then
        obj.AvailableChestCount = obj.AvailableChestCount - 1
    end
end

Archipelago:AddClearHandler("q1 clear", onClear)
Archipelago:AddItemHandler("q1 item", onItem)
Archipelago:AddLocationHandler("q1 location", onLocation)
