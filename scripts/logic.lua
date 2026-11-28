-- Region-graph logic engine for the Quake 1 apworld.
--
-- Every level is a small graph of regions (taken 1:1 from the apworld's
-- level files). A location is in logic when its region is reachable from the
-- level's start region and the location's own rule passes. In-level events
-- (buttons, bridges, ...) are solved with a fixed-point loop, exactly like
-- Archipelago's sweep.
--
-- Results are cached and the cache is dropped whenever any item changes.

Q1 = {
    levels = {},        -- prefix -> level data
    loc_level = {},     -- location id -> prefix
    order = {},         -- prefixes in pack order
    cache = {},         -- [logic][prefix] -> {reach=, ev=}
    counts = {},        -- per-pass item count cache
    slot = nil,         -- slot_data derived info when connected to AP
}

-- Globals read by the generated rule functions --------------------------------
LOGIC = 1          -- logic_difficulty (0 easy .. 3 extreme)
SKILL = 1          -- skill_level
FACTOR = 0.5       -- heal factor from 'difficulty'
OPT = { unlock_abilities = true, unlock_interact = true, damage_remover_abilities = true }
EV = {}

local HEAL_FACTORS = { [0] = 1.0, [1] = 0.5, [2] = 0.25, [3] = 0.125 }
local CONSUMABLE = {
    supershotgun = true, nailgun = true, supernailgun = true, grenadelauncher = true,
    rocketlauncher = true, thunderbolt = true, proximitygun = true, mjolnir = true,
    lasercannon = true, lavanailgun = true, lavasupernailgun = true, multigrenade = true,
    multirocket = true, plasmagun = true, quad = true, invuln = true, biosuit = true,
    invis = true, backpack = true, empathy = true, powershield = true, antigrav = true,
    smallmedkit = true, largemedkit = true, megahealth = true,
    goal_exit = true, goal_secret = true, goal_boss = true,
}

function C(code)
    local v = Q1.counts[code]
    if v == nil then
        local obj = Tracker:FindObjectForCode(code)
        if obj == nil then
            v = 0
        elseif CONSUMABLE[code] then
            v = obj.AcquiredCount or 0
        else
            v = obj.Active and 1 or 0
        end
        Q1.counts[code] = v
    end
    return v
end

function H(code)
    return C(code) > 0
end

function HEAL(required)
    local amount = (C("smallmedkit") * 15 + C("largemedkit") * 25 + C("megahealth") * 100) * FACTOR
    return amount > required
end

local function stage(code, default)
    local obj = Tracker:FindObjectForCode(code)
    if obj == nil then return default end
    return obj.CurrentStage or default
end

local function active(code, default)
    local obj = Tracker:FindObjectForCode(code)
    if obj == nil then return default end
    return obj.Active
end

local function refresh_settings()
    Q1.counts = {}
    Q1.logic_setting = stage("setting_logic", 1)
    SKILL = stage("setting_skill", 1)
    FACTOR = HEAL_FACTORS[stage("setting_health", 1)] or 0.5
    OPT.unlock_abilities = active("setting_unlock_abilities", true)
    OPT.unlock_interact = active("setting_unlock_interact", true)
    OPT.damage_remover_abilities = active("setting_damage_remover", true)
end

function Q1.invalidate()
    Q1.cache = {}
    Q1.fresh = false
end

local function ensure_fresh()
    if not Q1.fresh then
        refresh_settings()
        Q1.fresh = true
    end
end

-- Data registration (called by scripts/data/<variant>.lua) ---------------------
function Q1.add_level(prefix, episode, data)
    data.prefix = prefix
    data.episode = episode
    Q1.levels[prefix] = data
    table.insert(Q1.order, prefix)
    for id, _ in pairs(data.locs) do
        Q1.loc_level[id] = prefix
    end
end

-- Reachability -------------------------------------------------------------------
local function solve(L, logic)
    LOGIC = logic
    local reach, ev = {}, {}
    EV = ev
    if not H(L.unlock) then
        return { reach = reach, ev = ev }
    end
    reach[L.start] = true
    local changed = true
    while changed do
        changed = false
        for _, e in ipairs(L.edges) do
            if reach[e[1]] and not reach[e[2]] and (e[3] == nil or e[3]()) then
                reach[e[2]] = true
                changed = true
            end
        end
        for name, evd in pairs(L.events) do
            if not ev[name] and reach[evd[1]] and (evd[2] == nil or evd[2]()) then
                ev[name] = true
                changed = true
            end
        end
    end
    return { reach = reach, ev = ev }
end

local function state_for(L, logic)
    local per = Q1.cache[logic]
    if per == nil then
        per = {}
        Q1.cache[logic] = per
    end
    local st = per[L.prefix]
    if st == nil then
        st = solve(L, logic)
        per[L.prefix] = st
    end
    return st
end

local function loc_ok(L, loc, logic)
    local st = state_for(L, logic)
    if not st.reach[loc[1]] then return false end
    if loc[2] == nil then return true end
    LOGIC = logic
    EV = st.ev
    return loc[2]() and true or false
end

-- Functions referenced from locations json ----------------------------------------
function q1_access(id)
    ensure_fresh()
    id = tonumber(id)
    local prefix = Q1.loc_level[id]
    if prefix == nil then return AccessibilityLevel.None end
    local L = Q1.levels[prefix]
    local loc = L.locs[id]
    local setting = Q1.logic_setting or 1
    if loc_ok(L, loc, setting) then
        return AccessibilityLevel.Normal
    end
    -- harder tricks than the selected logic difficulty -> sequence break (yellow)
    if setting < 3 and loc_ok(L, loc, 3) then
        return AccessibilityLevel.SequenceBreak
    end
    return AccessibilityLevel.None
end

function q1_level_open(prefix)
    ensure_fresh()
    local L = Q1.levels[prefix]
    return L ~= nil and H(L.unlock)
end

function q1_level_visible(prefix)
    if Q1.slot and Q1.slot.levels then
        return Q1.slot.levels[prefix] == true
    end
    local L = Q1.levels[prefix]
    if L == nil then return false end
    if L.episode == 0 then return true end
    return active("setting_ep" .. L.episode, true)
end

function q1_loc_visible(id)
    if Q1.slot and Q1.slot.locations then
        return Q1.slot.locations[tonumber(id)] == true
    end
    return true
end

function Q1.init_watches()
    ScriptHost:AddWatchForCode("q1_invalidate", "*", function(_) Q1.invalidate() end)
end
