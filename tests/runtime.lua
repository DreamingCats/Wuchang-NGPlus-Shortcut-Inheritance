package.path="NGPlusShortcutInheritance/Scripts/?.lua;"..package.path
local hooks={}
local matrix=arg[1]=="--settings"
local cfg=require("shortcut_settings")
if not matrix and not arg[1] then cfg.keys=true end
local touched={}
local types={}
for _,f in ipairs(require("shortcut_fields")) do types[f.slot.."/"..f.key]=f.kind end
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
local data,writes,fail,failAt
local group="levelsave_chapter1_foyuanz_logic$persist"
local door="bp_doorzhong1.statu_use"
local source={[group]={[door]="used"},ids={21069,21068,111},counts={[21069]=1,[21068]=1,[111]=1}}
local level="levelsave_chapter1_dgong_logic$persist"
local rung="levelsave_chapter2_jisik_logic$persist"
local ladder="bp_ladder_child./game/maps/chapter2_logic/chapter2_jisik_logic.chapter2_jisik_logic:persistentlevel.bp_ladder_child_c_2"
local lift="bp_woodenelevator3.bp_woodenelevator3"
local rod="bp_woodenexternalpushrod5.bp_woodenexternalpushrod5"
local absent="bp_woodenelevator2.bp_woodenelevator2"
local unknown="bp_woodenexternalpushrod4.bp_woodenexternalpushrod4"
source[rung]={[ladder]="true"}
source[level]={[lift]="down",[rod]="open",[absent]="moving",[unknown]="open"}
local town="levelsave_chapter1_foyuanz_logic$persist"
local bridge="bp_jgq_01.statu_use"
source[town][bridge]="used"
source[town]["bp_jgq_02.statu_use"]="used"
if arg[1] and not matrix then source=dofile(arg[1]) end
function e:GetSlotValue(slot,key,out)
    if slot~="newgameplus" then touched[assert(types[slot.."/"..key])]=true end
    out.Value=(data[slot] or {})[key] or ""
end
function e:GetSlotIntArray(_,_,out) touched.keys=true; for i,v in ipairs(data.ids) do out[i]=wrap(v) end end
function e:GetSlotIntIntMap(_,_,out)
    touched.keys=true
    out.ResultMap={}
    for id,n in pairs(data.counts) do out.ResultMap[wrap(id)]=wrap(n) end
end
function e:UpdateSlotIntArray(_,_,ids) data.ids=ids; writes=writes+1 end
function e:UpdateSlotIntIntMap(_,_,counts) data.counts=counts; writes=writes+1 end
function e:UpdateSlotValue(slot,key,v,flush)
    assert(not flush and data.newgameplus.count=="2")
    if fail or key==failAt then fail=false; failAt=nil;error("simulated failure") end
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
if matrix then
    if not next(hooks) then
        for k,v in pairs(cfg) do assert(k=="bridges" or v==false) end
        return
    end
    start()
    finish()
    local expected=0
    for kind,on in pairs(cfg) do
        if kind=="bridges" then on=false end
        assert((touched[kind]==true)==on,kind.." read mismatch")
        if on then expected=expected+(kind=="keys" and 2 or 1) end
    end
    assert(writes==expected)
    assert((data.counts[21069]==1)==cfg.keys)
    assert(not data.counts[21068] and data.counts[999]==2)
    for _,item in ipairs({{group,door,"doors"},
        {rung,ladder,"ladders"},{level,lift,"lifts"},{level,rod,"controls"}}) do
        local slot,key,kind=table.unpack(item)
        assert((data[slot] or {})[key]==(cfg[kind] and source[slot][key] or nil),kind)
    end
    return
end
start()
finish()
assert(data[group][door]=="used" and (data.counts[21069]==1)==cfg.keys and data.counts[999]==2 and not data.counts[111])
if not arg[1] then
    assert(data[rung][ladder]=="true" and data[level][lift]=="down" and data[level][rod]=="open")
    assert(data[level][absent]==nil and data[level][unknown]==nil)
    assert(writes==6 and not (data[town] or {})[bridge])
end
local n=writes
finish()
assert(n==writes)
if arg[1] then assert(n==tonumber(arg[2] or 14) and #data.ids==(cfg.keys and 2 or 1)) end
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
assert(data[group][door]=="used" and (data.counts[21069]==1)==cfg.keys)
if arg[1] then assert(writes==tonumber(arg[2] or 14) and #data.ids==(cfg.keys and 1 or 0)) end
start()
fail=true
finish()
assert(#data.ids==1 and data.counts[999]==2 and data.counts[21069]==nil)
assert(not data[group] or data[group][door]~="used")
if not arg[1] then
    start()
    data[rung]={[ladder]="false"}
    data[level]={[lift]="up",[absent]="up",[rod]="closed"}
    failAt=rod
    finish()
    assert(not (data[town] or {})[bridge])
    assert(failAt==nil and data[rung][ladder]=="false" and data[level][lift]=="up")
    assert(data[level][rod]=="closed" and not data.counts[21069] and data[group][door]~="used")
    start()
    data[level]={[absent]="up",[lift]="up"}
    finish()
    assert(data[level][absent]=="up" and data[level][lift]=="down")
end
print("PASS: native hook simulation, protected transition and rollback")
