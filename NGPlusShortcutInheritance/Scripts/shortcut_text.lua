-- Simplified Chinese only. Match the full localized line, never a partial subtitle.
local M = {}
local guideNotice = "（四周目轮回mod）已启用 NG+ 捷径继承。"
local templeNotice = "继承了前一世的轮回，普元寺左侧需要钥匙的门已打开"

-- Fingerprints of the zh resource after CRLF normalization. Avoid bundling game text.
local function signature(s)
    local h = 5381
    for i = 1, #s do h = (33 * h + s:byte(i)) & 0x7fffffff end
    return h
end

local function identify(text)
    if type(text) ~= "string" then return nil end
    if #text == 45 and signature(text) == 1092325826 then return "SEQ_CHP1_020" end
    if #text == 244 or #text == 245 then
        local line = text:gsub("\r\n", "\n"):gsub("\r", "\n")
        if #line == 244 and signature(line) == 1370133074 then
            return "Guide_duozhoumu_02"
        end
    end
end

-- Confirmation must come from the current live slot after applying the merge.
-- A preview, owning key 21061, or an old save's used flag cannot confirm passage.
function M.rewrite(text, state)
    if type(state) ~= "table" or state.enabled ~= true then return text end
    local key = identify(text)
    if key == "Guide_duozhoumu_02" and state.cycle == 1 then
        local newline = text:find("\r\n", 1, true) and "\r\n" or "\n"
        return text .. newline .. guideNotice
    end
    local proof = state.puyuan
    if key == "SEQ_CHP1_020" and state.cycle == 2
        and type(state.slot) == "string" and state.slot:match("%S")
        and type(proof) == "table" and proof.slot == state.slot
        and proof.from == 1 and proof.to == 2 and proof.inherited == true
        and proof.open == true and proof.level == "Chapter1_PYuan_logic"
        and proof.actor == "BP_DoorZhong_C_1" then
        return templeNotice
    end
    return text
end

-- Optional UE4SS UI adapter. No registration on require; no save or NG+ hooks.
local installed = {}
function M.install(getState)
    if type(getState) ~= "function" or type(RegisterHook) ~= "function"
        or type(FText) ~= "function" then return nil, "missing-ui-adapter" end
    local function before(_, parameter)
        local ok, err = pcall(function()
            local original = parameter:get():ToString()
            if not identify(original) then return end
            local updated = M.rewrite(original, getState())
            if updated ~= original then parameter:set(FText(updated)) end
        end)
        if not ok and not installed.warned then
            installed.warned = true
            print("[NGPlusShortcutInheritance] UI text skipped: " .. tostring(err))
        end
    end
    local count = 0
    for _, path in ipairs({"/Script/UMG.TextBlock:SetText", "/Script/UMG.RichTextBlock:SetText"}) do
        if not installed[path] then
            local ok, pre = pcall(RegisterHook, path, before)
            installed[path] = ok and type(pre) == "number" and pre >= 0
        end
        if installed[path] then count = count + 1 end
    end
    return count
end
return M
