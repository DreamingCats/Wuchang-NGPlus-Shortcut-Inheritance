package.path="NGPlusShortcutInheritance/Scripts/?.lua;"..package.path
local fields=require("shortcut_fields")
local session=require("shortcut_session").new()
local src={newgameplus={count="1"}}
local dst={newgameplus={count="2"}}
local blocked={
    level1={"chapter1_pyuan","bp_doorzhong1.statu_use","bp_doorzhong2.statu_use"},
    town={"chapter1_foyuanz","bp_jgq_01.statu_use","bp_doorzhong10.statu_use"},
    shaft={"chapter2_shujing","bp_bridgetierod_1.statu_use","bp_doorsmall1.statu_use"},
    camp={"chapter3_nanminyd","bp_doorzhong2.statu_use"},
    temple={"chapter3_zhenwug","bp_cageexternalpushrod1.statu_use","bp_doorda_tangw01.statu_use"},
    ruin={"chapter4_puyuans","bp_doorda_temple.statu_use"},
    altar={"chapter5_yurenjt","bp_newfriepointdoor.statu_use","bp_chp5_jiguan1.statu_use"},
}
for _,row in pairs(blocked) do
    local slot="levelsave_"..row[1].."_logic$persist"
    src[slot],dst[slot]={},{}
    for i=2,#row do src[slot][row[i]]="used" end
end
local altar="levelsave_chapter5_yurenjt_logic$persist"
src[altar]["bp_cylinderelevator2.bp_cylinderelevator2"]="down"
src[altar]["bp_externalpushrodbase_qtjg3.bp_externalpushrodbase_qtjg3"]="open"
src.lockqueue={unlocked_firepoints={"temple02","bossdoor_tt"},ever_unlocked_firepoints={"temple02"}}
src.restart={firepoint="temple02"}
src.achievement={firepoints={"temple02"}}
src.mark={mark_fht_bridge="1",mark_hbhjs_bridge="1",mark_boss_bkl_d="1"}
for _,k in ipairs({"lockqueue","restart","achievement","mark"}) do dst[k]={native=true} end
local ids={21060,21061,21063,21064,21065,21068,21069,21190}
src.beibao_specialitem={targetarray=ids,number={}}
for _,id in ipairs(ids) do src.beibao_specialitem.number[tostring(id)]=1 end
local out=assert(session.finish(assert(session.begin("test",src,2)),"test",dst))
for k,v in pairs(dst) do assert(out[k]==v and (k=="newgameplus" or v.native or not next(v))) end
assert(out.beibao_specialitem==nil)
local policy=require("shortcut_policy").policy({keys=true,doors=true})
local temple="levelsave_chapter1_hanguang_logic$persist"
local lock="bp_doorzhong1.statu_use"
src[temple]={[lock]="used"}
dst[temple]={[lock]="unused"}
local test=assert(policy.initialize(policy.capture(src),dst))
assert(#test.beibao_specialitem.targetarray==1 and test.beibao_specialitem.targetarray[1]==21069)
assert(test[temple][lock]=="unused")
local again=assert(policy.initialize(policy.capture(src),test))
assert(#again.beibao_specialitem.targetarray==1 and again.beibao_specialitem.number["21069"]==1)
local counts={0,0,0,0,0}
for _,f in ipairs(fields) do
    assert(f.slot:match("^levelsave_chapter"..f.chapter.."_[a-z0-9]+_logic%$persist$"))
    assert(not f.key:find("firepoint") and not f.key:find("reborn") and not f.key:find("mark_"))
    assert((f.chapter==1 and (f.area=="foyuanz" or f.area=="dgong"))
        or (f.chapter==2 and f.area=="jisik"))
    if f.kind=="doors" then assert(f.area=="foyuanz" and f.name:match("^bp_doorzhong[1245]$")) end
    counts[f.chapter]=counts[f.chapter]+1
end
assert(table.concat(counts,",")=="10,4,0,0,0")
print("PASS: restricted routes, quest keys, shrine queues, achievement and story exclusions")
