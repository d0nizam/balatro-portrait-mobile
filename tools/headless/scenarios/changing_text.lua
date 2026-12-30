-- A text that keeps changing (Misprint's description) does so at every size of the descriptions,
-- upright and lying down.
wait_title()
unlock_all()

local function each_text(box, fn)
    local function walk(node)
        local object = node.config and node.config.object
        if object and object.is and object:is(DynaText) then fn(object) elseif object and object.UIRoot then walk(object.UIRoot) end
        for _, child in pairs(node.children or {}) do walk(child) end
    end
    walk(box.UIRoot)
end

local function watch(card, where)
    card:hover()
    wait_until(function() return card.children.h_popup end, 10, 'the description')
    wait(0.5)
    local count, still = 0, 0
    local texts = {}
    each_text(card.children.h_popup, function(text) if #text.strings > 1 then texts[#texts + 1] = {text = text, at = text.focused_string, n = 0} end end)
    local from = G.TIMERS.REAL
    while G.TIMERS.REAL - from < 3 do
        frames(1)
        for _, t in ipairs(texts) do
            if t.at ~= t.text.focused_string then t.at, t.n = t.text.focused_string, t.n + 1 end
        end
    end
    for _, t in ipairs(texts) do
        count = count + 1
        if t.n < 3 then still = still + 1 end
    end
    if os.getenv('BPM_HL_SHOTS') then shot('changing_' .. where) end
    check(count == 2 and still == 0, ('%s: %d changing texts, %d of them stood still'):format(where, count, still))
    card:stop_hover()
end

G.FUNCS.start_run(nil, {stake = 1, seed = 'CHANGING'})
wait_state('BLIND_SELECT', 40)
local card = create_card('Joker', G.jokers, nil, nil, true, true, 'j_misprint')
card:add_to_deck()
G.jokers:emplace(card)
wait(1)
for _, size in ipairs({80, 100, 130, 200}) do
    portrait_sizes().texts = size
    watch(card, 'at ' .. size)
end
portrait_sizes().texts = 130
done()
