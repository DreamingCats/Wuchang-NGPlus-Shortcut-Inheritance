package.path="NGPlusShortcutInheritance/Scripts/?.lua;"..package.path
local hooks={}
function RegisterHook(path,pre,post)
    local key=path:match(":(.*)$")
    assert(not hooks[key])
    hooks[key]={pre,post}
    return 1,2
end
local function wrap(v) return {get=function() return v end} end
local e={IsValid=function() return true end,GetAddress=function() return 13 end}
local state={GameSaveExe=e,IsValid=e.IsValid,GetAddress=function() return 17 end}
local world={IsValid=e.IsValid,GetAddress=function() return 21 end}
state.GetWorld=function() return world end
local owner={IsValid=e.IsValid,GetWorld=state.GetWorld}
local trade={IsValid=e.IsValid,GetOwner=function() return owner end}
package.loaded.UEHelpers={GetGameStateBase=function() return state end}
local data,writes,fail
local group="levelsave_chapter1_pyuan_logic$persist"
local door="bp_doorzhong2.statu_use"
local source={[group]={[door]="used"},ids={21061,21068,111},counts={[21061]=1,[21068]=1,[111]=1}}
if arg[1] then source=dofile(arg[1]) end
function e:GetSlotValue(slot,key,out) out.Value=(data[slot] or {})[key] or "" end
function e:GetSlotIntArray(_,_,out) for i,v in ipairs(data.ids) do out[i]=wrap(v) end end
function e:GetSlotIntIntMap(_,_,out)
    out.ResultMap={}
    for id,n in pairs(data.counts) do out.ResultMap[wrap(id)]=wrap(n) end
end
function e:UpdateSlotIntArray(_,_,ids) data.ids=ids; writes=writes+1 end
function e:UpdateSlotIntIntMap(_,_,counts) data.counts=counts; writes=writes+1 end
function e:UpdateSlotValue(slot,key,v,flush)
    assert(not flush and data.newgameplus.count=="2")
    if fail then fail=false;error("simulated failure") end
    data[slot]=data[slot] or {}
    data[slot][key]=v
    writes=writes+1
    hooks.UpdateSlotValue[1](wrap(e),wrap(slot),wrap(key),wrap(v))
end
require("shortcut_runtime").install()
assert(not hooks.FlushSaved,"global config flush must not consume a pending transition")
local function finish() hooks.NGPUpdate[1](wrap(trade)) end
local function start()
    data=source
    data.newgameplus={count="1",gamecompletionprocess="finished"}
    writes=0
    hooks.UpdateSlotValue[1](wrap(e),wrap("NewGamePlus"),wrap("Count"),wrap("2"))
    assert(writes==0)
    data.newgameplus.count="2"
    hooks.UpdateSaveFileByNewGamePlus[1](wrap(e))
    data={newgameplus={count="2",gamecompletionprocess=""},ids={999},counts={[999]=2}}
    hooks.UpdateSaveFileByNewGamePlus[2](wrap(e))
    finish()
    assert(writes==0)
    hooks.RemoveItemByNewGamePlus[1](wrap(state))
    assert(writes==0)
end
start()
finish()
assert(data[group][door]=="used" and data.counts[21061]==1 and data.counts[999]==2 and not data.counts[111])
local n=writes
finish()
assert(n==writes)
if arg[1] then assert(n==24 and #data.ids==6) end
for _,v in ipairs({"1","3","",false}) do
    start()
    data.newgameplus.count=v
    finish()
    assert(writes==0)
end
start()
data.newgameplus.gamecompletionprocess="finished"
finish()
assert(writes==0)
start()
state.GetAddress=function() return 18 end
finish()
assert(writes==0)
start()
state.GameSaveExe={IsValid=e.IsValid,GetAddress=function()return 88 end}
finish()
state.GameSaveExe=e
finish()
assert(writes==0)
start()
owner.GetWorld=function()return {IsValid=e.IsValid,GetAddress=function()return 91 end}end
finish()
owner.GetWorld=state.GetWorld
assert(writes==0)
start()
data.ids,data.counts={},{}
finish()
assert(data[group][door]=="used" and data.counts[21061]==1)
if arg[1] then assert(writes==24 and #data.ids==5) end
start()
fail=true
finish()
assert(#data.ids==1 and data.counts[999]==2 and data.counts[21061]==nil)
assert(not data[group] or data[group][door]~="used")
print("PASS: native hook simulation, protected transition and rollback")
