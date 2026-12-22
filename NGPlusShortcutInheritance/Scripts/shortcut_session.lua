-- Chapter-specific allowlists share one transition. Only the first NG+ transition is enabled.
local chapter = require("shortcut_policy")
local route = chapter.policy(require("shortcut_settings"))
local cycle = chapter.cycle

local function new()
    local pending
    local session = {}
    function session.cancel()
        pending = nil
    end

    -- Call before the original game increments Count. Token belongs to this attempt only.
    function session.begin(slot, source, target, history)
        pending = nil
        if type(slot) ~= "string" or not slot:match("%S") then return nil, "invalid-slot" end
        local from = cycle(source)
        if from ~= 1 or target ~= 2 then return nil, "unsupported-transition" end
        -- Optional proof supplied by the host, never inferred from an open door.
        if history ~= nil and (type(history) ~= "table" or history.slot ~= slot
            or history.cycle ~= from or type(history.acquiredKeys) ~= "table") then
            return nil, "invalid-history"
        end
        local snapshot, reason = route.capture(source, history and history.acquiredKeys)
        if not snapshot then return nil, reason end
        local token = {}
        pending = {token = token, slot = slot, target = target, data = snapshot}
        return token, "captured"
    end

    function session.finish(token, slot, fresh)
        if not pending or pending.token ~= token then return nil, "stale-attempt" end
        local attempt = pending
        pending = nil
        if attempt.slot ~= slot or cycle(fresh) ~= attempt.target then
            return nil, "context-changed"
        end
        return route.initialize(attempt.data, fresh)
    end
    return session
end

return {new = new}
