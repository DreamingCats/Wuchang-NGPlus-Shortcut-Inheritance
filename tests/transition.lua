-- Run from the repository root with Lua 5.3+ or Fengari.
package.path = "NGPlusShortcutInheritance/Scripts/?.lua;" .. package.path
local session = require("main")
local slot = "synthetic-slot"
local area = "levelsave_chapter1_pyuan_logic$persist"
local door = "bp_doorzhong1.statu_use"
local special = "beibao_specialitem"
local function save(n)
    return {newgameplus = {count = n}}
end
local function bag(ids, counts)
    return {targetarray = ids, number = counts}
end
local function rejected(expected, value, reason)
    assert(value == nil and reason == expected, tostring(reason) .. " expected " .. expected)
end
local old = save("1")
old[special] = bag({21061, 21060, 21065, 21069}, {["21061"]=1, ["21060"]=1, ["21065"]=1, ["21069"]=2})
old[area] = {
    [door]="used", ["bp_doorzhong2.statu_use"]="unused",
    ["bp_newpuzzlesdoor.statu_use"]="used", ["bp_wumen.status_active"]="noactive",
    ["bp_newgetgeemdoor.statu_use"]="used", ["bp_doorunknown.statu_use"]="used",
    ["bp_zhuanjingta.statu_use"]="used", ["enemy.stats"]="dead",
}
old.mark = {boss=1}
old["levelsave_chapter2_pyuan_logic$persist"] = {[door]="used"}
local fresh = save(2)
fresh[special] = bag({999,21060}, {["999"]=1, ["21060"]=2})
fresh[area] = {["bp_wumen.status_active"]="active", ["bp_doorzhong2.statu_use"]="closed"}
fresh.mark = {intro=1}
local function run(source, target)
    local ticket = assert(session.begin(slot, source, 2))
    return session.finish(ticket, slot, target)
end

local token = assert(session.begin(slot, old, 2))
old[special].number["21061"] = nil
old[area][door] = nil
local result, reason = session.finish(token, slot, fresh)
assert(reason=="prepared")
assert(table.concat(result[special].targetarray,",")=="999,21060,21061,21069")
assert(result[special].number["21061"]==1 and result[special].number["21060"]==2)
assert(result[special].number["21069"]==2 and result[special].number["21065"]==nil)
assert(result[special].number["21064"]==nil and result[special].number["999"]==1)
assert(result[area][door]=="used" and result[area]["bp_doorzhong2.statu_use"]=="closed")
assert(result[area]["bp_wumen.status_active"]=="active")
for field in pairs(result[area]) do assert(field==door or fresh[area][field]) end
assert(result.mark.intro==1 and not result.mark.boss and result.newgameplus.count==2)
assert(not result["levelsave_chapter2_pyuan_logic$persist"])
assert(not fresh[area][door] and #fresh[special].targetarray==2 and not fresh[special].number["21061"])
rejected("stale-attempt",session.finish(token,slot,fresh))
old[special].number["21061"],old[area][door]=1,"used"
local again = assert(run(old,result))
assert(#again[special].targetarray==4 and again[special].number["21069"]==2)
local empty = assert(run(save(1),save("2")))
assert(not empty[special] and not empty[area])
local missing = assert(run(old,save(2)))
assert(missing[area][door]=="used" and #missing[special].targetarray==3)

rejected("unsupported-transition",session.begin(slot,save("2"),3))
rejected("unsupported-transition",session.begin(slot,save(3),4))
for _, pair in ipairs({{1,1},{1,3},{1,4},{2,2},{2,4},{3,2},{4,5},{0,1},{"01",2},{"?",2}}) do
    rejected("unsupported-transition",session.begin(slot,save(pair[1]),pair[2]))
end
rejected("invalid-slot",session.begin("",old,2))
local first = assert(session.begin(slot,old,2))
local second = assert(session.begin(slot,save(1),2))
rejected("stale-attempt",session.finish(first,slot,fresh))
assert(not session.finish(second,slot,save(2))[special])
token = assert(session.begin(slot,old,2))
rejected("context-changed",session.finish(token,"other",fresh))
rejected("stale-attempt",session.finish(token,slot,fresh))
rejected("context-changed",run(old,save(3)))
token = assert(session.begin(slot,old,2))
session.cancel()
rejected("stale-attempt",session.finish(token,slot,fresh))
for _, broken in ipairs({bag({21061},{}),bag({}, {["21061"]=1}),
    bag({21061,21061},{["21061"]=1}),bag({21061},{["21061"]=-1}),
    bag({[2]=21061},{["21061"]=1}),bag({21061},{[21061]=1}),{}}) do
    local src, dst = save(1), save(2)
    src[special], dst[special] = broken, broken
    rejected("invalid-source-inventory",session.begin(slot,src,2))
    rejected("invalid-target-inventory",run(old,dst))
end
local bad = save(2)
bad[area] = "broken"
rejected("invalid-target-level",run(old,bad))
assert(not bad[special])
-- Door-only and key-only modes are independent, including validation.
local chapter1 = require("shortcut_chapter1")
local onlyDoors = chapter1.policy({doors=true})
local onlyKeys = chapter1.policy({keys=true})
local completed = save("1")
completed.newgameplus.gamecompletionprocess = "finished"
for _, dst in ipairs({completed, save(1), save(0), {}, save(nil), save(false),
    save("02"), save("2.0"), save(2.5), save("bad"), {newgameplus=true}}) do
    rejected("context-changed", run(old, dst))
    for _, policy in ipairs({onlyDoors, onlyKeys, chapter1.policy({doors=true, keys=true})}) do
        rejected("ngplus-required", policy.initialize(assert(policy.capture(old)), dst))
    end
    assert(not dst[area] and not dst[special])
end
local ngplus = assert(run(old, save("2")))
assert(ngplus[area][door]=="used" and ngplus[special].number["21061"]==1)
local synthetic = save(1)
synthetic[special] = "inventory unavailable"
synthetic[area] = old[area]
local doorsOutput = assert(onlyDoors.initialize(assert(onlyDoors.capture(synthetic)),fresh))
assert(doorsOutput[area][door]=="used" and doorsOutput[special]==fresh[special])
local keysOutput = assert(onlyKeys.initialize(assert(onlyKeys.capture(old)),fresh))
assert(keysOutput[special].number["21061"]==1 and keysOutput[area]==fresh[area])
local invalid = save(1)
invalid[area] = false
rejected("invalid-source-level",session.begin(slot,invalid,2))
local pending = assert(session.begin(slot,old,2))
rejected("unsupported-transition",session.begin(slot,save(2),3))
rejected("stale-attempt",session.finish(pending,slot,fresh))
-- A key does not unlock an unused door. A used door does not imply owning a key.
local keyOnly = save(1)
keyOnly[special] = bag({21061}, {["21061"]=1})
local closed = save(2)
closed[area] = {[door]="closed"}
local retained = assert(run(keyOnly,closed))
assert(retained[special].number["21061"] == 1 and retained[area][door]=="closed")
assert(not run(keyOnly,save(2))[area])
local previouslyOpen = save(1)
previouslyOpen[area] = {[door]="used"}
local noGrant = assert(run(previouslyOpen,save(2)))
assert(noGrant[area][door]=="used" and not noGrant[special])
local history = {slot=slot, cycle=1, acquiredKeys={[21061]=true,[21065]=true,[21069]=false}}
local attempt = assert(session.begin(slot, save(1), 2, history))
local earned = assert(session.finish(attempt,slot,save(2)))
assert(#earned[special].targetarray==1 and earned[special].number["21061"]==1)
assert(not earned[area])
history.slot = "other"
rejected("invalid-history",session.begin(slot,save(1),2,history))
history.slot, history.cycle = slot, 2
rejected("invalid-history",session.begin(slot,save(1),2,history))
print("PASS: isolated routes, lifecycle, Chapter 1 merge, exclusions, invalid input, doors-only, keys-only")
