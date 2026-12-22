-- Run from the repository root with Lua 5.3+ or Fengari.
package.path = "NGPlusShortcutInheritance/Scripts/?.lua;" .. package.path
require("shortcut_settings").keys=true -- exercise opt-in
local session = require("main")
local slot = "synthetic-slot"
local area = "levelsave_chapter1_foyuanz_logic$persist"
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
old[special] = bag({21069, 21060, 21065, 21190}, {["21069"]=1, ["21060"]=1, ["21065"]=1, ["21190"]=2})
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
old[special].number["21069"] = nil
old[area][door] = nil
local result, reason = session.finish(token, slot, fresh)
assert(reason=="prepared")
assert(table.concat(result[special].targetarray,",")=="999,21060,21069")
assert(result[special].number["21069"]==1 and result[special].number["21060"]==2)
assert(result[special].number["21190"]==nil and result[special].number["21065"]==nil)
assert(result[special].number["21064"]==nil and result[special].number["999"]==1)
assert(result[area][door]=="used" and result[area]["bp_doorzhong2.statu_use"]=="closed")
assert(result[area]["bp_wumen.status_active"]=="active")
for field in pairs(result[area]) do assert(field==door or fresh[area][field]) end
assert(result.mark.intro==1 and not result.mark.boss and result.newgameplus.count==2)
assert(not result["levelsave_chapter2_pyuan_logic$persist"])
assert(not fresh[area][door] and #fresh[special].targetarray==2 and not fresh[special].number["21069"])
rejected("stale-attempt",session.finish(token,slot,fresh))
old[special].number["21069"],old[area][door]=1,"used"
local again = assert(run(old,result))
assert(#again[special].targetarray==3 and again[special].number["21190"]==nil)
local empty = assert(run(save(1),save("2")))
assert(not empty[special] and not empty[area])
local missing = assert(run(old,save(2)))
assert(missing[area][door]=="used" and #missing[special].targetarray==1)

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
for _, broken in ipairs({bag({21069},{}),bag({}, {["21069"]=1}),
    bag({21069,21069},{["21069"]=1}),bag({21069},{["21069"]=-1}),
    bag({[2]=21069},{["21069"]=1}),bag({21069},{[21069]=1}),{}}) do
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
local rules = require("shortcut_policy")
local onlyDoors = rules.policy({doors=true})
local onlyKeys = rules.policy({keys=true})
local completed = save("1")
completed.newgameplus.gamecompletionprocess = "finished"
for _, dst in ipairs({completed, save(1), save(0), {}, save(nil), save(false),
    save("02"), save("2.0"), save(2.5), save("bad"), {newgameplus=true}}) do
    rejected("context-changed", run(old, dst))
    for _, policy in ipairs({onlyDoors, onlyKeys, rules.policy({doors=true, keys=true})}) do
        rejected("ngplus-required", policy.initialize(assert(policy.capture(old)), dst))
    end
    assert(not dst[area] and not dst[special])
end
local ngplus = assert(run(old, save("2")))
assert(ngplus[area][door]=="used" and ngplus[special].number["21069"]==1)
local synthetic = save(1)
synthetic[special] = "inventory unavailable"
synthetic[area] = old[area]
local doorsOutput = assert(onlyDoors.initialize(assert(onlyDoors.capture(synthetic)),fresh))
assert(doorsOutput[area][door]=="used" and doorsOutput[special]==fresh[special])
local keysOutput = assert(onlyKeys.initialize(assert(onlyKeys.capture(old)),fresh))
assert(keysOutput[special].number["21069"]==1 and keysOutput[area]==fresh[area])
local invalid = save(1)
invalid[area] = false
rejected("invalid-source-level",session.begin(slot,invalid,2))
local pending = assert(session.begin(slot,old,2))
rejected("unsupported-transition",session.begin(slot,save(2),3))
rejected("stale-attempt",session.finish(pending,slot,fresh))
-- A key does not unlock an unused door. A used door does not imply owning a key.
local keyOnly = save(1)
keyOnly[special] = bag({21069}, {["21069"]=1})
local closed = save(2)
closed[area] = {[door]="closed"}
local retained = assert(run(keyOnly,closed))
assert(retained[special].number["21069"] == 1 and retained[area][door]=="closed")
assert(not run(keyOnly,save(2))[area])
local previouslyOpen = save(1)
previouslyOpen[area] = {[door]="used"}
local noGrant = assert(run(previouslyOpen,save(2)))
assert(noGrant[area][door]=="used" and not noGrant[special])
local history = {slot=slot, cycle=1, acquiredKeys={[21069]=true,[21065]=true,[21190]=false}}
local attempt = assert(session.begin(slot, save(1), 2, history))
local earned = assert(session.finish(attempt,slot,save(2)))
assert(#earned[special].targetarray==1 and earned[special].number["21069"]==1)
assert(not earned[area])
history.slot = "other"
rejected("invalid-history",session.begin(slot,save(1),2,history))
history.slot, history.cycle = slot, 2
rejected("invalid-history",session.begin(slot,save(1),2,history))
print("PASS: isolated routes, lifecycle, Chapter 1 merge, exclusions, invalid input, doors-only, keys-only")

-- Exercise every listed field, including the platform absent from the local example.
local fields=require("shortcut_fields")
local src,dst=save("1"),save("2")
local counts={ladders=0,lifts=0,controls=0}
for _,f in ipairs(fields) do
    if counts[f.kind] then
        src[f.slot]=src[f.slot] or {}
        dst[f.slot]=dst[f.slot] or {}
        assert(not src[f.slot][f.key])
        src[f.slot][f.key]=({ladders="true",lifts="up",controls="open"})[f.kind]
        dst[f.slot][f.key]="native"
        counts[f.kind]=counts[f.kind]+1
    end
end
assert(counts.ladders==1 and counts.lifts==3 and counts.controls==6)
local dg="levelsave_chapter1_dgong_logic$persist"
src[dg]["bp_elevatorbox1.bp_elevatorbox1"]="up"
src[dg]["bp_ladder_child.badpath"]="true"
local id=assert(session.begin(slot,src,2))
local out=assert(session.finish(id,slot,dst))
assert(not out[dg]["bp_elevatorbox1.bp_elevatorbox1"] and not out[dg]["bp_ladder_child.badpath"])
for _,f in ipairs(fields) do
    if counts[f.kind] then
        assert(out[f.slot][f.key]==src[f.slot][f.key] and dst[f.slot][f.key]=="native")
        src[f.slot][f.key]=({ladders=true,lifts="moving",controls="closed"})[f.kind]
    end
end
local second=assert(session.begin(slot,src,2))
local defaults=assert(session.finish(second,slot,dst))
for _,f in ipairs(fields) do
    if counts[f.kind] then assert(defaults[f.slot][f.key]=="native") end
end
print("PASS: all 39 traversal fields, exact paths, invalid values and native defaults")

local town="levelsave_chapter1_foyuanz_logic$persist"
local field="bp_jgq_01.statu_use"
local other="levelsave_chapter2_shujing_logic$persist"
for _,v in ipairs({"used","unused","",true,"open"}) do
    local before,after=save("1"),save("2")
    before[town]={[field]=v}
    before[other]={["bp_bridgetierod_1.statu_use"]="used"}
    before.mark={mark_fht_bridge="1",mark_hbhjs_bridge="1"}
    after[town]={[field]="unused"}
    local attempt=assert(session.begin(slot,before,2))
    local merged=assert(session.finish(attempt,slot,after))
    assert(merged[town][field]=="unused")
    assert(not merged[other] and not merged.mark)
    assert(onlyDoors.initialize(onlyDoors.capture(before),after)[town][field]=="unused")
end
print("PASS: excluded Foyuan kick-down bridge, invalid values, no chapter 2 or story flags")
