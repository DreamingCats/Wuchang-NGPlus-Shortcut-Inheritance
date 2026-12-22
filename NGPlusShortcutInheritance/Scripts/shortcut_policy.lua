-- Persisted identifiers only. Never match all objects in a level or by a door prefix.
local registry = require("shortcut_fields")
local keys, fields = registry.keys, registry

local function copy(t)
    local out = {}
    for k, v in pairs(t or {}) do out[k] = v end
    return out
end

local function positive(n)
    return type(n) == "number" and n > 0 and n <= 2147483647 and n % 1 == 0
end

-- The decoded save stores numeric IDs in the array and string keys in the count map.
local function inventory(save)
    local bag = save.beibao_specialitem
    if bag == nil then return {}, {}, {} end
    if type(bag) ~= "table" or type(bag.targetarray) ~= "table"
        or type(bag.number) ~= "table" then return nil end
    local seen, length = {}, 0
    for i, id in pairs(bag.targetarray) do
        if not positive(i) or not positive(id) or seen[id] then return nil end
        seen[id], length = true, length + 1
    end
    for i = 1, length do if not bag.targetarray[i] then return nil end end
    for _, id in ipairs(keys) do
        local count = bag.number[tostring(id)]
        if bag.number[id] ~= nil then return nil end
        if seen[id] then
            if not positive(count) then return nil end
        elseif count ~= nil and count ~= 0 then return nil end
    end
    return seen, bag.targetarray, bag.number
end

local function captureLevels(save, enabled)
    local levels = {}
    for _, f in ipairs(fields) do
        if enabled[f.kind] then
            local section = save[f.slot]
            if section ~= nil then
                if type(section) ~= "table" then return nil, "invalid-source-level" end
                local value = section[f.key]
                if f.values[value] then
                    levels[f.slot] = levels[f.slot] or {}
                    levels[f.slot][f.key] = value
                end
            end
        end
    end
    return levels
end

local function captureKeys(save, acquired)
    local held, _, counts = inventory(save)
    if not held then return nil, "invalid-source-inventory" end
    local owned = {}
    for _, id in ipairs(keys) do
        if held[id] then
            owned[id] = 1 -- Never introduce a second copy of a key.
        elseif acquired and acquired[id] == true then
            owned[id] = 1
        end
    end
    return owned
end

local function mergeKeys(owned, fresh, result)
    local held, ids, counts = inventory(fresh)
    if not held then return nil, "invalid-target-inventory" end
    if next(owned) then
        local bag = copy(fresh.beibao_specialitem)
        bag.targetarray, bag.number = copy(ids), copy(counts)
        for _, id in ipairs(keys) do
            local quantity = owned[id]
            if quantity then
                local key = tostring(id)
                if not held[id] then table.insert(bag.targetarray, id) end
                bag.number[key] = math.max(quantity, counts[key] or 0)
            end
        end
        result.beibao_specialitem = bag
    end
    return true
end

local function cycle(save)
    if type(save) ~= "table" or type(save.newgameplus) ~= "table" then return nil end
    local n = save.newgameplus.count
    if type(n) == "string" and n:match("^[1-4]$") then return tonumber(n) end
    if type(n) == "number" and n >= 1 and n <= 4 and n % 1 == 0 then return n end
end

local function initialize(snapshot, fresh)
    -- Check the actual destination even when called outside the session.
    local count = cycle(fresh)
    if not count or count < 2 then return nil, "ngplus-required" end
    -- Copy only changed branches. Never publish a partial result.
    local result = copy(fresh)
    if snapshot.keys then
        local ok, reason = mergeKeys(snapshot.keys, fresh, result)
        if not ok then return nil, reason end
    end
    for slot, changes in pairs(snapshot.levels or {}) do
        if fresh[slot] ~= nil and type(fresh[slot]) ~= "table" then
            return nil, "invalid-target-level"
        end
        result[slot] = copy(fresh[slot])
        for field, state in pairs(changes) do result[slot][field] = state end
    end
    return result, "prepared"
end

-- A door-only policy never reads or edits inventory.
local function policy(options)
    local enabled = {bridges=options.bridges==true, doors=options.doors==true, ladders=options.ladders==true,
        lifts=options.lifts==true, controls=options.controls==true}
    local keysEnabled = options.keys == true
    local function capture(save, acquired)
        local snapshot, reason = {}
        if enabled.doors or enabled.bridges or enabled.ladders or enabled.lifts or enabled.controls then
            snapshot.levels, reason = captureLevels(save, enabled)
            if not snapshot.levels then return nil, reason end
        end
        if keysEnabled then
            snapshot.keys, reason = captureKeys(save, acquired)
            if not snapshot.keys then return nil, reason end
        end
        return snapshot
    end
    return {capture = capture, initialize = initialize}
end

return {policy = policy, cycle = cycle}
