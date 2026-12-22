-- Every chapter must explicitly register each local field. No discovery by prefix.
local fields={keys={}}
local seen={}
local valid={doors={used=true}, ladders={["true"]=true}, lifts={up=true,down=true},
    controls={open=true}, bridges={used=true}}
for chapter=1,5 do
    local spec=require("shortcut_chapter"..chapter)
    for _,id in ipairs(spec.keys or {}) do
        assert(not seen[id] and id~=21190, "duplicate or quest key")
        seen[id]=true
        fields.keys[#fields.keys+1]=id
    end
    local function add(area,kind,name,key,values)
        assert(area:match("^[a-z0-9]+$") and name:match("^bp_[a-z0-9_]+$"))
        local slot="levelsave_chapter"..chapter.."_"..area.."_logic$persist"
        assert(not seen[slot.."/"..key], "duplicate shortcut")
        seen[slot.."/"..key]=true
        fields[#fields+1]={chapter=chapter,area=area,slot=slot,kind=kind,name=name,
            key=key,values=values or assert(valid[kind])}
    end
    for _,row in ipairs(spec.doors or {}) do
        add(row[1],"doors",row[2],row[2]..".statu_use")
    end
    for _,row in ipairs(spec.ladders or {}) do
        local area,name,index=table.unpack(row)
        local level="chapter"..chapter.."_"..area.."_logic"
        local path="/game/maps/chapter"..chapter.."_logic/"..level.."."..level..":persistentlevel.bp_ladder_child_c_"..index
        add(area,"ladders",name,name.."."..path)
    end
    for _,row in ipairs(spec.mechanisms or {}) do
        local area,kind,prefix,ids=table.unpack(row)
        for _,id in ipairs(ids) do
            local name=prefix..id
            assert(kind=="controls" or kind=="lifts")
            add(area,kind,name,name.."."..name)
        end
    end
end
return fields
