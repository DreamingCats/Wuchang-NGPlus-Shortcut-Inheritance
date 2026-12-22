-- Standalone, non-interactive caption. Only paths and scalars survive a delay.
local ui = require("UEHelpers")
local doorClass = "/Game/Game/Blueprints/InteractionObjects/intOBJ/BP_DoorZhong.BP_DoorZhong_C"
local widgetClass = "/Game/Game/WidgetsNew/DialogueMain/NewDialogueText.NewDialogueText_C"
local line = "（四周目轮回mod）无常继承了前世的记忆，门已打开"
local function log(s) print("[NG+ Shortcuts] courtyard "..s.."\n") end
local function valid(o) return o and o:IsValid() end
local function path(o) return o:GetFullName():match("^%S+ (.+)$") end
local function later(ms, fn)
    ExecuteWithDelay(ms, function()
        ExecuteInGameThread(function()
            local ok, err = pcall(fn)
            if not ok then log("error "..tostring(err)) end
        end)
    end)
end

local function display(pc)
    local lib = StaticFindObject("/Script/UMG.Default__WidgetBlueprintLibrary")
    local cls = StaticFindObject(widgetClass)
    if not valid(cls) and LoadAsset then
        LoadAsset(widgetClass)
        cls = StaticFindObject(widgetClass)
    end
    assert(valid(lib) and valid(cls), "NewDialogueText unavailable")
    local w = lib:Create(pc, cls, pc)
    assert(valid(w), "widget creation failed")
    local ok, err = pcall(function()
        w:AddToViewport(30)
        w:SetVisibility(3)
        w.NPCName:SetVisibility(1)
        w.RichText_TalkText:SetText(FText(line))
        w.RichText_TalkText:SetVisibility(3)
        w:HideKey(true)
        assert(w:IsInViewport() and w:IsVisible(), "hidden widget")
        local name, address = assert(path(w)), w:GetAddress()
        later(4500, function()
            local current = StaticFindObject(name)
            if valid(current) and current:GetAddress()==address then current:RemoveFromParent() end
        end)
    end)
    if not ok then w:RemoveFromParent() error(err) end
end

local function read(e, group, field)
    local out = {}
    local ret = e:GetSlotValue(group,field,out)
    local v = out.Value or out.value or ret
    if type(v)=="string" then return v end
    if v then return v:ToString() end
end

-- Ground floor around the soldier camp and courtyard pickups, excluding the upper temple.
local function inside(p)
    return p.X>=35800 and p.X<=40500 and p.Y>=-8950 and p.Y<=-5100
        and p.Z>=-850 and p.Z<=-270
end

local function locate()
    for _,actor in ipairs(FindAllOf("BP_InteractionObject_Door_C") or {}) do
        if valid(actor) then
            local name = path(actor)
            if name and name:lower():match("chapter1_pyuan_logic[:%.]persistentlevel%.bp_doorzhong_c_1$") then
                return name
            end
        end
    end
end

local function install()
    local pending, shown, doorPath, controllerPath, armed
    local attempts, errors = 0, 0
    local function check()
        local door = doorPath and StaticFindObject(doorPath)
        if not valid(door) then
            doorPath, controllerPath, armed = nil, nil, nil
            if attempts<=0 then return end
            attempts=attempts-1
            doorPath=locate()
            if not doorPath then return attempts>0 and 1500 or nil end
            door=StaticFindObject(doorPath)
            if not valid(door) then return 1000 end
        end
        local pc = controllerPath and StaticFindObject(controllerPath)
        if not valid(pc) then
            pc=ui.GetPlayerController()
            if not valid(pc) then return 1500 end
            controllerPath=path(pc)
        end
        local pawn, world=pc.Pawn, pc:GetWorld()
        if not valid(pawn) or not valid(world) or not valid(world.GameState) then return 1000 end
        local dw=door:GetWorld()
        if not valid(dw) or dw:GetAddress()~=world:GetAddress() then
            doorPath, controllerPath=nil,nil
            return 1000
        end
        local e=world.GameState.GameSaveExe
        if not valid(e) then return 1000 end
        local count=read(e,"newgameplus","count")
        if count~="2" then
            if count and count:match("^[1-9]%d*$") then return end
            return 1500
        end
        if not armed then log("watching cycle=2") armed=true end
        local p=pawn:K2_GetActorLocation()
        if not inside(p) then return 500 end
        if door.Used~=true or read(e,"levelsave_chapter1_pyuan_logic$persist","bp_doorzhong1.statu_use")~="used" then
            return 1000
        end
        display(pc)
        shown=true
        log(("shown cycle=2 x=%.0f y=%.0f z=%.0f"):format(p.X,p.Y,p.Z))
    end
    local function schedule(ms)
        if pending or shown then return end
        pending=true
        later(ms,function()
            pending=false
            local ok, delay=pcall(check)
            if not ok then
                errors=errors+1
                log("skipped "..tostring(delay))
                if errors<3 then schedule(2000) end
            elseif delay then
                schedule(delay)
            end
        end)
    end
    -- Object construction can occur off the game thread. Defer all lookups.
    local function wake()
        if shown then return end
        attempts=4
        schedule(800)
    end
    NotifyOnNewObject(doorClass,wake)
    if type(RegisterInitGameStatePostHook)=="function" then
        RegisterInitGameStatePostHook(wake)
    end
    wake()
    log("ready")
end
return {install=install}
