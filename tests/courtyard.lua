package.path="NGPlusShortcutInheritance/Scripts/?.lua;"..package.path
local function yes() return true end
local function object(name,id)
    return {IsValid=yes, GetFullName=function() return "Class "..name end, GetAddress=function() return id end}
end
local count,record,where,loaded,other="1","used",{X=37501,Y=-8552,Z=-525},true,false
local e=object("save",1)
function e:GetSlotValue(group,key,out)
    if group=="newgameplus" and key=="count" then out.Value=count
    else
        assert(group=="levelsave_chapter1_pyuan_logic$persist" and key=="bp_doorzhong1.statu_use")
        out.Value=record
    end
end
local world=object("world",2)
world.GameState=object("state",3)
world.GameState.GameSaveExe=e
local pc=object("controller",4)
pc.Pawn=object("player",5)
function pc:GetWorld() return world end
function pc.Pawn:K2_GetActorLocation() return where end
package.loaded.UEHelpers={GetPlayerController=function() return pc end}
local name="/Game/Maps/Chapter1_logic/Chapter1_PYuan_logic.Chapter1_PYuan_logic:PersistentLevel.BP_DoorZhong_C_1"
local door=object(name,6)
door.Used=true
function door:GetWorld() return other and object("elsewhere",9) or world end
local widget=object("subtitle",7)
local messages,removed=0,0
widget.NPCName={SetVisibility=yes}
widget.RichText_TalkText={SetVisibility=yes,SetText=function(_,s)
    assert(s=="（四周目轮回mod）无常继承了前世的记忆，门已打开")
    messages=messages+1
end}
widget.SetVisibility,widget.HideKey,widget.AddToViewport=yes,yes,yes
widget.IsInViewport,widget.IsVisible=yes,yes
function widget:RemoveFromParent() removed=removed+1 end
local lib=object("lib",8)
function lib:Create(owner,cls,player) assert(owner==pc and player==pc) return widget end
function FText(s) return s end
function StaticFindObject(n)
    if n==name then return loaded and door or nil end
    if n=="controller" then return pc end
    if n=="subtitle" then return widget end
    if n:find("WidgetBlueprintLibrary") then return lib end
    if n:find("NewDialogueText") then return object("class",10) end
end
function FindAllOf(c)
    assert(c=="BP_InteractionObject_Door_C")
    return loaded and {door} or {}
end
local callback,queue=nil,{}
local onLoad
function RegisterInitGameStatePostHook(fn) onLoad=fn end
function NotifyOnNewObject(c,fn) assert(c:match("BP_DoorZhong_C$")) callback=fn end
function ExecuteWithDelay(ms,fn) queue[#queue+1]={ms,fn} end
function ExecuteInGameThread(fn) fn() end
local function step() assert(#queue==1) table.remove(queue,1)[2]() end
require("main")
assert(not callback and #queue==0)
require("shortcut_courtyard").install()
step()
assert(#queue==0 and messages==0)
count="3" callback() step()
assert(#queue==0 and messages==0)
count=nil callback() callback() step()
count="2" other=true step()
other=false where={X=36948,Y=-13407,Z=795} step()
where={X=37501,Y=-8552,Z=795} step()
where={X=37501,Y=-8552,Z=-520} door.Used=false step()
door.Used=true record="unused" step()
record="used" loaded=false step()
assert(messages==0)
loaded=true onLoad() step()
assert(messages==1 and queue[1][1]==4500)
callback() step() callback()
assert(removed==1 and messages==1 and #queue==0)
print("PASS: courtyard guards, delayed loading, independent subtitle, cleanup and deduplication")
