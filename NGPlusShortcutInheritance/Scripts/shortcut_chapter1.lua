-- Local shortcuts only. Keep quest approaches and the kick-down bridge native.
return {
    keys={21069}, -- manual opt-in only
    doors={
        {"foyuanz","bp_doorzhong1"},{"foyuanz","bp_doorzhong2"},
        {"foyuanz","bp_doorzhong4"},{"foyuanz","bp_doorzhong5"},
    },
    mechanisms={
        {"dgong","lifts","bp_woodenelevator",{1,3}},
        {"dgong","controls","bp_woodenexternalpushrod",{1,2,5,6}},
    },
}
