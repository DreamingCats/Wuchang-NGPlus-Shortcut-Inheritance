package.path = "NGPlusShortcutInheritance/Scripts/?.lua;" .. package.path
local handler, lines, chapter, scans, reads = nil, {}, 1, 0, 0
local ar = {Log=function(_, line) lines[#lines+1]=line end}
local function yes() return true end
function RegisterConsoleCommandHandler(name, fn)
    assert(name=="ngplus_shortcut_status" and not handler)
    handler=fn
end
local cycle, mutations, hooks = "2", 0, 0
local function forbidden() mutations=mutations+1 end
function RegisterHook() hooks=hooks+1 end
local executor={IsValid=yes,UpdateSlotValue=forbidden,UpdateSlotIntArray=forbidden,
    UpdateSlotIntIntMap=forbidden,FlushSaved=forbidden,UpdateSaveFileByNewGamePlus=forbidden}
function executor:GetSlotValue(slot, key, out)
    reads=reads+1
    if slot=="newgameplus" and key=="count" then out.Value={ToString=function() return cycle end}
    elseif slot=="restart" and key=="mapslevelchapter" then out.Value="1"
    elseif slot=="levelsave_chapter1_dgong_logic$persist" and not key:match("^bp_door") then
        if key=="bp_woodenelevator3.bp_woodenelevator3" then out.Value="down"
        elseif key:match("^bp_ladder_child%.") then out.Value="true"
        elseif key=="bp_woodenexternalpushrod6.bp_woodenexternalpushrod6" then out.Value="open"
        else out.Value="" end
    elseif slot=="levelsave_chapter1_pyuan_logic$persist" then
        if key=="bp_doorzhong1.statu_use" then out.Value="used"
        elseif key=="bp_doorzhong2.statu_use" then out.Value=""
        else out.Value="unused" end
    else out.Value="used" end
end
local state={IsValid=yes,GameSaveExe=executor}
local worldName
package.loaded.UEHelpers={
    GetGameStateBase=function() return state end,
    GetWorld=function() return {IsValid=yes,GetFullName=function()
        return worldName or "World /Game/Maps/Chapter"..chapter..".Chapter"..chapter
    end} end,
    GetKismetSystemLibrary=function() return nil end,
}
local function actor(area, obj, used)
    return {IsValid=yes, Used=used, GetFullName=function()
        return "BP_DoorZhong_C /Game/Maps/Chapter1_"..area.."_logic.Chapter1_"..area.."_logic:PersistentLevel."..obj
    end}
end
function FindAllOf(cls)
    assert(cls=="BP_InteractionObject_Door_C")
    scans=scans+1
    return {actor("PYuan","BP_DoorZhong_C_1",true),actor("PYuan","BP_DoorZhong2",false),
        actor("PYuan","BP_NewPuzzlesDoor_C_0",true),actor("PYuan","BP_WuMen_C_0",true),
        actor("Elsewhere","BP_DoorZhong_C_1",false),{IsValid=function() return false end}}
end
local session=require("main")
require("shortcut_console").install()
assert(handler and scans==0 and reads==0)
local function query(...)
    lines={}
    assert(handler("ngplus_shortcut_status",{...},ar)==true)
    return table.concat(lines,"\n")
end
local function has(s,text) assert(s:find(text,1,true),text .. " missing in " .. s) end
has(query("help"),"pyuan")
assert(scans==0 and reads==0)
local s=query()
has(s,"周目=2 章节=1")
has(s,"门=23 保存used=21 无记录=1 未知=0")
has(s,"实时可读=2 其中used=1")
local count=reads
s=query("PYuan")
assert(reads-count==5)
has(s,"门=3 ")
has(s,"bp_doorzhong1 保存=used 实时=used 关联钥匙=21061")
has(s,"bp_doorzhong2 保存=无记录 实时=unused")
assert(not s:find("shuwang") and not s:find("Puzzles") and not s:find("WuMen"))
s=query("all")
local _, n=s:gsub("/bp_","")
assert(n==23)
assert(not s:find("bp_jgq_01"))
assert(not s:find("tangw 梯子 bp_ladder_child1"))
has(s,"dgong 电梯 bp_woodenelevator3 保存=down")
assert(not s:find("bp_woodenelevator2"))
has(s,"dgong 外部拉杆 bp_woodenexternalpushrod6 保存=open")
local approved=query("eligible")
has(approved,"白名单字段数=14")
has(approved,"CH2 jisik bp_ladder_child")
assert(not approved:find("CH5 ") and not approved:find("CH3 "))
assert(not approved:find("bp_jgq") and not approved:find("CH4 ") and not approved:find("CH1 pyuan bp_doorzhong1"))
chapter=2
s=query()
has(s,"章节=2")
assert(not s:find("门=23") and scans==3)
worldName="World /Game/Maps/ChapterDLC/ChapterDLC.ChapterDLC"
has(query(),"章节=DLC")
worldName="World /Game/Maps/Main.Main"
has(query(),"存档重生点")
local get=executor.GetSlotValue
function executor:GetSlotValue(group,key,out)
    if key=="mapslevelchapter" then out.Value="" else get(self,group,key,out) end
end
function executor:GetSlotStrArray(group,key,out)
    assert(group=="restart" and key=="pmaps")
    out[1],out[2]="Chapter1_Cave_logic","1"
end
has(query("all"),"章节=1 (存档地图)")
executor.GetSlotStrArray=nil
has(query("all"),"章节=1 (已加载第一章门)")
executor.GetSlotValue=get
chapter,worldName=1,nil
-- First playthrough: the console remains available with all gameplay hooks off.
cycle="1"
has(query(),"周目=1 章节=1")
has(query("pyuan"),"门=3 ")
has(query("all"),"门=23 ")
assert(mutations==0 and hooks==0)
local result,reason=session.finish({}, "test", {newgameplus={count="1"}})
assert(result==nil and reason=="stale-attempt")
print("PASS: first cycle read-only status, no auto hooks or save writes")
state.GameSaveExe=nil
s=query("pyuan")
has(s,"周目=?")
has(s,"未知=3")
has(s,"实时可读=2")
function StaticFindObject(path)
    assert(path:find("Default__PlayerModelLibrary_C",1,true))
    return {IsValid=yes,GetNewGamePlusCount=function(_,ctx) assert(ctx==state) return 3 end}
end
has(query(),"周目=3")
state=nil
has(query(),"未找到当前游戏状态")
assert(handler("ngplus_shortcut_status",{},nil))
print("PASS: F10 registration, read-only queries, area filter, chapter guard, missing data and live objects")

-- Changed: 2026-12-14T18:15:18+08:00 | Simulate unavailable console serialization and screen failures.
state={IsValid=yes,GameSaveExe=executor}
local helpers=package.loaded.UEHelpers
helpers.FindOrAddFName=function(name) return name end
local shown, logs, attempts={}, {}, 0
local originalPrint=print
print=function(line) logs[#logs+1]=line end
local broken={Log=function() attempts=attempts+1; error("Serialize unavailable") end}
local lib={IsValid=yes}
function lib:PrintString(world,text,visible,mirror,color,duration,key)
    assert(world:IsValid() and visible and not mirror and color.A==1 and key=="NGPlusShortcutStatus")
    shown[#shown+1]={text=text,duration=duration}
end
helpers.GetKismetSystemLibrary=function() return lib end
for _,mode in ipairs({"","pyuan","all","help"}) do
    assert(handler("ngplus_shortcut_status",mode=="" and {} or {mode},broken))
end
assert(attempts==4 and #shown==4)
has(shown[1].text,"周目=1 章节=1")
has(shown[2].text,"关联钥匙=21061")
local _,countAll=shown[3].text:gsub("/bp_","")
assert(countAll==23 and shown[3].duration==25 and shown[2].duration==15)
has(shown[4].text,"all|dgong")
has(table.concat(logs),"Serialize unavailable")
logs={}
function lib:PrintString() error("screen unavailable") end
assert(handler("ngplus_shortcut_status",{"pyuan"},nil))
has(table.concat(logs),"screen unavailable")
has(table.concat(logs),"no output device")
has(table.concat(logs),"关联钥匙=21061")
has(query(),"门=23")
assert(mutations==0 and hooks==0)
print=originalPrint
print("PASS: screen messages, complete logs and independent output failures")
