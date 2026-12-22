-- The console is read-only. The transition has its own private session.
local settings = require("shortcut_settings")
local session = require("shortcut_session").new()
session.installTextHooks = require("shortcut_text").install
local console = require("shortcut_console")
if type(RegisterConsoleCommandHandler) == "function" then
    console.install()
    print("[NG+ Shortcuts] 0.3.0-test | ngplus_shortcut_status registered | query read-only\n")
end
if type(RegisterHook)=="function" and type(StaticFindObject)=="function" then
    local ok,err=pcall(function() require("shortcut_runtime").install() end)
    if not ok then print("[NG+ Shortcuts] transition disabled: "..tostring(err).."\n") end
end
local courtyardEligible=false
for _,f in ipairs(require("shortcut_fields")) do
    if f.chapter==1 and f.area=="pyuan" and f.key=="bp_doorzhong1.statu_use" then courtyardEligible=true end
end
if courtyardEligible and settings.doors==true and settings.courtyard==true
    and type(NotifyOnNewObject)=="function" and type(ExecuteWithDelay)=="function" then
    local ok,err=pcall(function() require("shortcut_courtyard").install() end)
    if not ok then print("[NG+ Shortcuts] courtyard disabled: "..tostring(err).."\n") end
end
return session
