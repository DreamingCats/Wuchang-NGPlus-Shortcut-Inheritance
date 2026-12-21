-- Standalone smoke tests. Optional local fixtures contain the two licensed strings.
package.path = "NGPlusShortcutInheritance/Scripts/?.lua;" .. package.path
local callbacks, calls = {}, 0
function RegisterHook(path, fn)
    assert(not callbacks[path])
    callbacks[path], calls = fn, calls + 1
    return calls, calls + 10
end
function FText(s) return {ToString=function() return s end} end
local mod = require("main")
assert(calls == 0)
local state = {enabled=true,cycle=1,slot="test"}
assert(mod.installTextHooks(function() return state end) == 2)
assert(mod.installTextHooks(function() return state end) == 2 and calls==2)
local function show(s, rich)
    local value = FText(s)
    local param = {get=function() return value end, set=function(_,v) value=v end}
    callbacks[rich and "/Script/UMG.RichTextBlock:SetText" or "/Script/UMG.TextBlock:SetText"](nil,param)
    return value:ToString()
end
for _,s in ipairs({"", "倒转因果", "新的挑战", "SEQ_CHP1_020", string.rep("A",45), string.rep("B",244)}) do
    assert(show(s,false)==s and show(s,true)==s)
end
if arg[1] then
    local guide, line = dofile(arg[1])
    local notice = "（四周目轮回mod）已启用 NG+ 捷径继承。"
    local subtitle = "继承了前一世的轮回，普元寺左侧需要钥匙的门已打开"
    local lf = guide:gsub("\r\n","\n")
    local crlf = lf:gsub("\n","\r\n")
    assert(show(lf,true)==lf.."\n"..notice)
    assert(show(crlf,true)==crlf.."\r\n"..notice)
    local once = show(guide,true)
    assert(show(once,true)==once and show(line)==line)
    state.enabled=false
    assert(show(guide,true)==guide)
    state.enabled=true
    state.cycle=2
    assert(show(guide,true)==guide and show(line)==line)
    state.puyuan={slot="test",from=1,to=2,inherited=true,open=true,
        level="Chapter1_PYuan_logic",actor="BP_DoorZhong_C_1"}
    assert(show(line)==subtitle)
    for field,wrong in pairs({slot="other",from=2,to=3,inherited=false,open=false,
        level="Chapter1_TangW_logic",actor="BP_DoorZhong2"}) do
        local old=state.puyuan[field]
        state.puyuan[field]=wrong
        assert(show(line)==line)
        state.puyuan[field]=old
    end
    state.enabled=false
    assert(show(line)==line)
    print("PASS: zh guide, exact subtitle, active slot, confirmed door and exclusions")
end
print("PASS: optional UI callbacks, duplicate registration and unrelated text")
