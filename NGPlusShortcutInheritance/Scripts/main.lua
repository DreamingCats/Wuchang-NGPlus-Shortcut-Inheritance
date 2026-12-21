-- The console is read-only. The transition has its own private session.
local session = require("shortcut_session").new()
session.installTextHooks = require("shortcut_text").install
local console = require("shortcut_console")
if type(RegisterConsoleCommandHandler) == "function" then
    console.install()
    print("[NG+ Shortcuts] 0.2.2-test | ngplus_shortcut_status registered | query read-only\n")
end
if type(RegisterHook)=="function" and type(StaticFindObject)=="function" then
    local ok,err=pcall(function() require("shortcut_runtime").install() end)
    if not ok then print("[NG+ Shortcuts] transition disabled: "..tostring(err).."\n") end
end
return session
