-- On-demand UE4SS console inspection. Never cache game objects between calls.
local catalog = require("shortcut_catalog")
local fields = require("shortcut_fields")
local M = {}
local command = "ngplus_shortcut_status"
local registered = false
local areas = {}
for area in pairs(catalog) do areas[#areas+1] = area end
table.sort(areas)

local function safe(fn)
    local ok, value = pcall(fn)
    if ok then return value end
    return nil
end

local function valid(obj)
    return obj and obj:IsValid()
end

-- UE4SS passes named out parameters via a table. Some bindings return a string.
local function read(executor, slot, key)
    if not executor then return nil end
    return safe(function()
        local out = {}
        local returned = executor:GetSlotValue(slot, key, out)
        local value = out.Value or out.value or returned
        if type(value) == "string" then return value end
        if value ~= nil then return value:ToString() end
    end)
end

local function fromMaps(executor)
    local out = {}
    executor:GetSlotStrArray("restart","pmaps",out)
    local maps = out.ResultArray or out
    local chapter
    for i=1,#maps,2 do
        local name = maps[i]
        if type(name)~="string" then
            name=safe(function() return name:get() end) or name
        end
        if type(name) ~= "string" then name = name:ToString() end
        local n = name:lower():match("^chapter(%d+)_")
        if n and chapter and chapter ~= n then return nil end
        chapter = n or chapter
    end
    return chapter
end

local function game()
    local helper = require("UEHelpers")
    local state = helper.GetGameStateBase()
    if not valid(state) then return nil end
    local executor = safe(function()
        local obj = state.GameSaveExe
        if valid(obj) then return obj end
    end)
    local world = safe(function() return helper.GetWorld():GetFullName():lower() end) or ""
    local chapter = world:match("/chapter(%d+)[/_%.]") or world:match("%.chapter(%d+)$")
    if world:find("chapterdlc", 1, true) then chapter = "DLC" end
    local saved = tonumber(read(executor, "restart", "mapslevelchapter"))
    local cycle = tonumber(read(executor, "newgameplus", "count"))
    if not cycle then
        cycle = safe(function()
            local lib = StaticFindObject("/Game/DynamicCombatSystem/Blueprints/Libraries/PlayerModelLibrary.Default__PlayerModelLibrary_C")
            if valid(lib) then return tonumber(lib:GetNewGamePlusCount(state)) end
        end)
    end
    local source
    if not chapter and not saved then
        chapter = safe(function() return fromMaps(executor) end)
        if chapter then source = " (存档地图)" end
    end
    return {executor=executor, chapter=chapter, saved=saved, cycle=cycle, source=source}
end

local function liveDoors()
    local found = {}
    local list = safe(function() return FindAllOf("BP_InteractionObject_Door_C") end)
    for _, actor in ipairs(list or {}) do
        safe(function()
            if not valid(actor) then return end
            local area, object = actor:GetFullName():lower():match("chapter1_([%w]+)_logic[:%.]persistentlevel%.([%w_]+)$")
            if not area or not catalog[area] then return end
            local used = actor.Used
            if type(used) == "boolean" then
                found[area .. "/" .. object] = used and "used" or "unused"
            end
        end)
    end
    return found
end

local function report(args, log)
    local mode = (args[1] or ""):lower()
    if #args > 1 or (mode ~= "" and mode ~= "all" and mode ~= "eligible" and not catalog[mode]) then
        log(command .. " [all|" .. table.concat(areas, "|") .. "|eligible]")
        return
    end
    local context = safe(game)
    if not context then log("未找到当前游戏状态，请进入角色后重试。") return end
    local chapter = context.chapter or (context.saved and tostring(context.saved))
    local live
    if not chapter then
        live = liveDoors()
        if next(live) then
            chapter = "1"
            context.source=" (已加载第一章门)"
        end
    end
    log(("周目=%s 章节=%s%s | 只读查询"):format(context.cycle or "?", chapter or "?",
        context.source or (not context.chapter and context.saved and " (存档重生点)" or "")))
    if mode=="eligible" or chapter ~= "1" then
        local n=0
        for _,f in ipairs(fields) do
            if mode=="eligible" or tostring(f.chapter)==chapter then
                n=n+1
                local value=read(context.executor,f.slot,f.key)
                log(("CH%d %s %s=%s"):format(f.chapter,f.area,f.name,value=="" and "无记录" or value or "?"))
            end
        end
        log("白名单字段数="..n.."，不含钥匙。")
        return
    end
    live = live or liveDoors()
    local total, used, missing, unknown, loaded, liveUsed = 0,0,0,0,0,0
    local rows = {}
    for _, area in ipairs(areas) do
        if mode == "" or mode == "all" or mode == area then
            local slot = "levelsave_chapter1_" .. area .. "_logic$persist"
            for _, door in ipairs(catalog[area]) do
                local recorded = read(context.executor, slot, door[1] .. ".statu_use")
                local current = live[area .. "/" .. door[2]:lower()]
                total = total + 1
                if recorded == "used" then used = used + 1
                elseif recorded == "" then missing = missing + 1
                elseif recorded ~= "unused" then unknown = unknown + 1 end
                if current then loaded = loaded + 1 end
                if current == "used" then liveUsed = liveUsed + 1 end
                if mode ~= "" then
                    local label = recorded == "" and "无记录" or
                        ((recorded == "used" or recorded == "unused") and recorded or "?")
                    rows[#rows+1] = ("%s/%s 保存=%s 实时=%s%s"):format(
                        area, door[1], label, current or "?", door[3] and " 关联钥匙=" .. door[3] or "")
                end
            end
        end
    end
    log(("门=%d 保存used=%d 无记录=%d 未知=%d unused=%d | 实时可读=%d 其中used=%d"):format(
        total,used,missing,unknown,total-used-missing-unknown,loaded,liveUsed))
    log("used 为使用标记，? 为未读到。无记录不代表门关闭。")
    for _, row in ipairs(rows) do log(row) end
    local labels={bridges="反向吊桥",ladders="梯子",lifts="电梯",controls="外部拉杆"}
    for _,f in ipairs(fields) do
        if f.chapter==1 and labels[f.kind] and (mode=="all" or mode==f.area) then
            local value=read(context.executor,f.slot,f.key)
            local known=f.values[value] or (f.kind=="bridges" and value=="unused")
            local status=value=="" and "无记录" or (known and value or "?")
            log(("%s %s %s 保存=%s"):format(f.area,labels[f.kind],f.name,status))
        end
    end
    if mode == "" then log(command .. " all | " .. command .. " pyuan | " .. command .. " help") end
end

-- Changed: 2026-12-14T18:15:02+08:00 | Send one keyed message per query, independent of FOutputDevice.
local function screen(lines)
    local helper = require("UEHelpers")
    local world = helper.GetWorld()
    if not valid(world) then return "no world" end
    local lib = helper.GetKismetSystemLibrary()
    if not valid(lib) then return "no KismetSystemLibrary" end
    local key = helper.FindOrAddFName("NGPlusShortcutStatus")
    local text = "[NG+ Shortcuts] " .. table.concat(lines, "\n")
    lib:PrintString(world, text, true, false, {R=0.35,G=1,B=0.85,A=1}, #lines > 10 and 25 or 15, key)
    return "PrintString called (visibility unverified)"
end

function M.install()
    if registered or type(RegisterConsoleCommandHandler) ~= "function" then return end
    RegisterConsoleCommandHandler(command, function(_, args, ar)
        -- Changed: 2026-12-14T18:15:02+08:00 | Log first and diagnose each display channel once.
        local lines = {}
        local function log(text)
            lines[#lines+1] = text
            print("[NG+ Shortcuts] " .. text .. "\n")
        end
        local ok = pcall(report, args or {}, log)
        if not ok then log("读取失败，请等场景加载完成后重试。") end
        local sent, detail = pcall(screen, lines)
        local console = "no output device"
        if ar then
            local wrote, err = pcall(function()
                for _, line in ipairs(lines) do ar:Log("[NG+ Shortcuts] " .. line) end
            end)
            console = wrote and "Log called" or tostring(err)
        end
        print(("[NG+ Shortcuts] screen=%s%s | console=%s\n"):format(
            sent and "" or "error: ", tostring(detail), console))
        return true
    end)
    registered = true
end
return M
