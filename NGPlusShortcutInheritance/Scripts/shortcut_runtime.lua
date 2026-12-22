-- Xbox PC 1.13.2.0. Use the game's save executor only during a witnessed reset.
local settings = require("shortcut_settings")
local fields = {}
for _,f in ipairs(require("shortcut_fields")) do
    if settings[f.kind]==true then fields[#fields+1]=f end
end
local bag = "beibao_specialitem"
local root = "/Script/GameSaver.GameSaveExecutor:"
local cleanup = "/Game/DynamicCombatSystem/Blueprints/Online/DCSGameState.DCSGameState_C:RemoveItemByNewGamePlus"
local trade = "/Game/DynamicCombatSystem/Blueprints/Components/TradeComponent.TradeComponent_C:NGPUpdate"
local function log(s) print("[NG+ Shortcuts] "..s.."\n") end
local function str(v)
    if type(v)=="string" then return v end
    return v:ToString()
end
local function read(e,slot,key)
    local out={}
    local ret=e:GetSlotValue(slot,key,out)
    return str(out.Value or out.value or ret)
end
local function integer(v)
    if type(v)=="userdata" or type(v)=="table" then v=v:get() end
    if type(v)=="string" and v:match("^%d+$") then v=tonumber(v) end
    assert(type(v)=="number" and v%1==0 and v>=0 and v<=2147483647,"bad inventory scalar: "..type(v))
    return v
end
local function inventory(e)
    local array,map,ids={},{},{}
    e:GetSlotIntArray(bag,"targetarray",array)
    for i,v in pairs(array.ResultArray or array) do ids[integer(i)]=integer(v) end
    e:GetSlotIntIntMap(bag,"number",map)
    local numbers={}
    for id,n in pairs(map.ResultMap or map) do
        local key=tostring(integer(id))
        assert(not numbers[key],"duplicate inventory key")
        numbers[key]=integer(n)
    end
    for _,id in ipairs(ids) do assert(numbers[tostring(id)],"missing item count") end
    return {targetarray=ids,number=numbers}
end
local function snapshot(e,count)
    local save={newgameplus={count=count}}
    if settings.keys==true then save[bag]=inventory(e) end
    for _,f in ipairs(fields) do
        local section=save[f.slot] or {}
        section[f.key]=read(e,f.slot,f.key)
        save[f.slot]=section
    end
    return save
end
local function same(a,b)
    for k,v in pairs(a) do if b[k]~=v then return false end end
    for k,v in pairs(b) do if a[k]~=v then return false end end
    return true
end
local function putBag(e,data)
    local counts={}
    for id,n in pairs(data.number) do counts[tonumber(id)]=n end
    e:UpdateSlotIntIntMap(bag,"number",counts)
    e:UpdateSlotIntArray(bag,"targetarray",data.targetarray)
    local check=inventory(e)
    assert(same(check.number,data.number) and same(check.targetarray,data.targetarray),"inventory readback failed")
end
local function apply(e,fresh,result)
    local undo={}
    local changed={doors=0,ladders=0,lifts=0,controls=0,bridges=0}
    local keys=0
    local ok,err=pcall(function()
        local old,new=fresh[bag],result[bag]
        if settings.keys==true and (not same(old.number,new.number) or not same(old.targetarray,new.targetarray)) then
            undo[#undo+1]=function() putBag(e,old) end
            putBag(e,new)
            for id,n in pairs(new.number) do if old.number[id]~=n then keys=keys+1 end end
        end
        for _,f in ipairs(fields) do
            local slot,field=f.slot,f.key
            local prior,v=fresh[slot][field],result[slot][field]
            if prior~=v and f.values[v] then
                undo[#undo+1]=function() e:UpdateSlotValue(slot,field,prior,false) end
                e:UpdateSlotValue(slot,field,v,false)
                assert(read(e,slot,field)==v,"readback failed: "..f.area.."/"..f.name)
                changed[f.kind]=changed[f.kind]+1
            end
        end
    end)
    if not ok then
        for i=#undo,1,-1 do
            if not pcall(undo[i]) then log("rollback failed") end
        end
        error(err)
    end
    log(("executor verified doors=%d keys=%d ladders=%d lifts=%d controls=%d bridges=%d pending native save")
        :format(changed.doors,keys,changed.ladders,changed.lifts,changed.controls,changed.bridges))
end
local function install()
    local switches={}
    for _,name in ipairs({"keys","doors","ladders","lifts","controls","bridges"}) do
        switches[#switches+1]=name.."="..(settings[name]==true and "on" or "off")
    end
    log("conservative chapters=1,2,3,5 "..table.concat(switches," "))
    if #fields==0 and settings.keys~=true then
        log("all inheritance disabled")
        return
    end
    local session=require("shortcut_session").new()
    local attempt,enabled,cleanupInstalled,tradeInstalled
    local function cancel()
        attempt=nil
        session.cancel()
    end
    local function guard(fn)
        return function(...)
            if not enabled then return end
            local ok,err=pcall(fn,...)
            if not ok then cancel(); log("aborted: "..tostring(err)) end
        end
    end
    local function identity(e)
        assert(e:IsValid(),"invalid executor")
        local state=require("UEHelpers").GetGameStateBase()
        assert(state and state:IsValid() and state.GameSaveExe:GetAddress()==e:GetAddress(),"inactive executor")
        return tostring(state:GetAddress()).."/"..tostring(e:GetAddress())
    end
    local function match(e)
        assert(attempt and attempt.id==identity(e) and os.time()<=attempt.deadline,"stale transition")
    end
    local function cleaned(ctx)
        if not attempt then return end
        local state=ctx:get()
        match(state.GameSaveExe)
        assert(state:GetAddress()==attempt.state and attempt.reset,"unexpected cleanup order")
        attempt.cleaned=true
        log("item cleanup complete")
    end
    -- The next FlushSaved in DCSGameState belongs to GetGlobalExtend.
    -- Finish on the post-call of the last reset step, never on a config flush.
    local function updated(ctx)
        if not attempt or not attempt.cleaned then return end
        local state=require("UEHelpers").GetGameStateBase()
        assert(state and state:IsValid() and state:GetAddress()==attempt.state,"game state changed")
        local component=ctx:get()
        assert(component:IsValid(),"invalid trade component")
        local owner=component:GetOwner()
        assert(owner and owner:IsValid(),"invalid trade owner")
        local world=owner:GetWorld()
        local active=state:GetWorld()
        assert(world and world:IsValid() and active and active:IsValid()
            and world:GetAddress()==active:GetAddress(),"trade world changed")
        local e=state.GameSaveExe
        match(e)
        local ticket=attempt
        attempt=nil
        local count=read(e,"newgameplus","count")
        assert(count=="2" and read(e,"newgameplus","gamecompletionprocess")=="","target not initialized")
        log("trade reset complete; original slot confirmed cycle=2")
        local fresh=snapshot(e,count)
        local result=assert(session.finish(ticket.token,ticket.id,fresh))
        assert(identity(e)==ticket.id and read(e,"newgameplus","count")=="2","changed before apply")
        apply(e,fresh,result)
    end
    local function capture(ctx,group,key,value)
        if str(group:get()):lower()~="newgameplus" or str(key:get()):lower()~="count" then return end
        cancel()
        if str(value:get())~="2" then return end
        local e=ctx:get()
        if read(e,"newgameplus","count")~="1" or read(e,"newgameplus","gamecompletionprocess")~="finished" then
            log("skip: no finished cycle 1"); return
        end
        local id=identity(e)
        if not cleanupInstalled then
            RegisterHook(cleanup,guard(cleaned))
            cleanupInstalled=true
        end
        if not tradeInstalled then
            RegisterHook(trade,guard(updated))
            tradeInstalled=true
        end
        local src=snapshot(e,"1")
        local token=assert(session.begin(id,src,2))
        attempt={token=token,id=id,state=require("UEHelpers").GetGameStateBase():GetAddress(),deadline=os.time()+30}
        log("captured 1 -> 2")
    end
    local function resetBegin(ctx)
        if not attempt then return end
        local e=ctx:get()
        match(e)
        assert(not attempt.started and read(e,"newgameplus","count")=="2","reset without count 2")
        attempt.started=true
    end
    local function resetEnd(ctx)
        if not attempt then return end
        match(ctx:get())
        assert(attempt.started,"missing reset start")
        attempt.reset=true
        log("native reset complete")
    end
    RegisterHook(root.."UpdateSaveFileByNewGamePlus",guard(resetBegin),guard(resetEnd))
    RegisterHook(root.."UpdateSlotValue",guard(capture))
    enabled=true
    log("0.3.0-test armed 1 -> 2 | post NGPUpdate | text replacement=off")
end
return {install=install}
