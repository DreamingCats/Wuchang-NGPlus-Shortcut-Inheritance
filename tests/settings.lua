-- Run each combination through the simulated game callbacks in a fresh module context.
package.path="NGPlusShortcutInheritance/Scripts/?.lua;"..package.path
local kinds={"keys","doors","ladders","lifts","controls","bridges"}
local output=print
print=function() end
arg={"--settings"}
for mask=0,63 do
    local cfg={}
    for i,k in ipairs(kinds) do cfg[k]=(mask & (1 << (i-1)))~=0 end
    package.loaded.shortcut_settings=cfg
    package.loaded.shortcut_runtime=nil
    package.loaded.shortcut_session=nil
    dofile("tests/runtime.lua")
end
output("PASS: 64 settings combinations including reserved bridge toggle, disabled reads and writes, all-off hooks")
