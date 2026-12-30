-- The words that pop up at the table (No Room!, Again!, +4 Mult, a boss's warning) stay on the
-- screen, whatever they come out of, how long they are in the language and how large they are set.
wait_title()
unlock_all()

local tag, worst, count = '', {}, 0

-- Every such box on the screen, on every frame, once it has its place.
local function watch(frames_)
    local unit, room = G.TILESCALE * G.TILESIZE, G.ROOM.T
    local w, h = love.graphics.getDimensions()
    for _ = 1, frames_ do
        frames(1)
        for _, box in pairs(G.I.UIBOX) do
            if box.attention_text and not box.REMOVED and box.UIRoot and box.UIRoot.children[1] then
                -- A box can be wider than its words (it covers a counter): the words count.
                local object = box.UIRoot.children[1].config.object
                local t = object and object.T or box.T
                local x, y = t.x + room.x, t.y + room.y
                local out = math.max(-x, -y, x + t.w - w / unit, y + t.h - h / unit)
                if out > (worst[tag] or {0.02})[1] then
                    worst[tag] = {out, object and object.string or '?', box.config.major and box.config.major.T.x or 0}
                end
            end
        end
    end
end

local function clear()
    local boxes = {}
    for _, box in pairs(G.I.UIBOX) do if box.attention_text and box ~= G.boss_warning_text then boxes[#boxes + 1] = box end end
    for _, box in ipairs(boxes) do box:remove() end
end

local function try(name, fn)
    tag = name
    fn()
    watch(6)
    count = count + 1
    local bad = worst[name]
    check(not bad, name .. ': on the screen' .. (bad and (', %.2f out'):format(bad[1]) or ''))
    if os.getenv('BPM_HL_SHOTS') or bad then shot(name:gsub('[^%w]+', '_')) end
    G.E_MANAGER:clear_queue()
    clear()
end

-- The longest of the game's short messages in this language, as wide as the font makes them.
local function longest(n)
    local all = {}
    for key, text in pairs(G.localization.misc.dictionary) do
        if type(text) == 'string' and key:find('_ex$') then all[#all + 1] = {key, G.LANG.font.FONT:getWidth(text)} end
    end
    table.sort(all, function(a, b) return a[2] > b[2] end)
    local keys = {}
    for i = 1, n do keys[i] = all[i][1] end
    return keys
end

local function table_with_cards()
    G.FUNCS.start_run(nil, {stake = 1, seed = os.getenv('BPM_HL_SEED') or 'BPMTEST1'})
    wait_state('BLIND_SELECT', 30)
    for _, key in ipairs({'j_crazy', 'j_blackboard', 'j_gros_michel', 'j_lucky_cat', 'j_baron'}) do add_joker(key) end
    for _, key in ipairs({'c_magician', 'c_world'}) do
        local tarot = create_card('Tarot', G.consumeables, nil, nil, nil, nil, key)
        tarot:add_to_deck()
        G.consumeables:emplace(tarot)
    end
    select_blind()
    wait_until(function() return #G.hand.cards > 0 and input_ready() end, 20, 'cards in hand')
    for _ = 1, 5 do G.play:emplace(G.hand:remove_card(G.hand.cards[1])) end
    wait(1)
end

local function everything(size)
    local label = G.SETTINGS.language .. ' ' .. size .. ' '
    try(label .. 'no room for a consumable', function() alert_no_space(G.consumeables.cards[1], G.consumeables) end)
    try(label .. 'no room for a joker', function() alert_no_space(G.jokers.cards[1], G.jokers) end)
    for i, key in ipairs(longest(size == 200 and 1 or 3)) do
        for place, area in pairs({joker = G.jokers, item = G.consumeables, played = G.play, hand = G.hand}) do
            for _, at in ipairs({1, #area.cards}) do
                try(('%s%s over %s %d'):format(label, key, place, at), function() card_eval_status_text(area.cards[at], 'extra', nil, nil, nil, {message = localize(key), instant = true}) end)
            end
        end
    end
    local last = G.jokers.cards[#G.jokers.cards]
    try(label .. 'X mult over the first joker', function() card_eval_status_text(G.jokers.cards[1], 'x_mult', 1000000, 1, nil, {instant = true}) end)
    try(label .. 'mult over the last joker', function() card_eval_status_text(last, 'mult', 1000000, 1, nil, {instant = true}) end)
    try(label .. 'chips over the last card', function() card_eval_status_text(G.play.cards[5], 'chips', 1000000, 1, nil, {instant = true}) end)
    try(label .. 'nope', function() attention_text({text = localize('k_nope_ex'), scale = 1.3, hold = 1.4, major = G.consumeables.cards[2], backdrop_colour = G.C.SECONDARY_SET.Tarot, align = 'cm', offset = {x = 0, y = 0}, silent = true}) end)
    try(label .. 'dollars', function() ease_dollars(1000000, true) end)
    try(label .. 'hands', function() ease_hands_played(1, true) end)
    try(label .. 'discards', function() ease_discard(1, true) end)
    try(label .. 'balanced', function() attention_text({scale = 1.4, text = localize('k_balanced'), hold = 2, align = 'cm', offset = {x = 0, y = -2.7}, major = G.play}) end)
    for key, hand in pairs(G.GAME.hands) do
        if key == 'Straight Flush' or key == 'Flush Five' then try(label .. 'play area: ' .. key, function() play_area_status_text(localize(key, 'poker_hands')) end) end
    end
    for _, boss in ipairs({'bl_eye', 'bl_mouth', 'bl_psychic', 'bl_final_acorn'}) do
        local rule = localize({type = 'raw_descriptions', key = boss, set = 'Blind', vars = {localize('Straight Flush', 'poker_hands')}})
        try(label .. boss, function() attention_text({scale = 0.7, text = table.concat(rule, ' '), maxw = 12, hold = 2, align = 'cm', offset = {x = 0, y = -1}, major = G.play}) end)
    end
end

local languages = {}
local wanted = os.getenv('BPM_HL_LANGS') or os.getenv('BPM_HL_LANG') or ''
for key in (wanted == '' and G.SETTINGS.language or wanted):gmatch('[^,]+') do languages[#languages + 1] = key end
for _, key in ipairs(languages) do
    set_language(key)
    table_with_cards()
    for _, size in ipairs({130, 200}) do
        if portrait_sizes then portrait_sizes().popups = size end
        everything(size)
        -- The warning over a hand a boss will not count: all of it, over the hand and off the played cards.
        G.GAME.blind:set_blind(G.P_BLINDS.bl_mouth) G.GAME.blind.only_hand = 'Straight Flush'
        wait_until(function() return portrait_table_is_clear() end, 30, 'the rule has been read')
        for i = #G.play.cards, 1, -1 do G.hand:emplace(G.play:remove_card(G.play.cards[i])) end
        G.hand:unhighlight_all()
        for i = 1, 3 do G.hand:add_to_highlighted(G.hand.cards[i], true) end
        G.boss_throw_hand = true
        try(key .. ' ' .. size .. ' the hand will not score', function() frames(20) end)
        local box = G.boss_warning_text
        if check(box, 'the warning is there') then
            for _, area in ipairs({G.jokers, G.hand}) do
                for i, c in ipairs(area.cards) do
                    local over = math.min(box.T.y + box.T.h, c.T.y + c.T.h) - math.max(box.T.y, c.T.y)
                    if over > 0.1 then check(false, ('the warning is not over card %d of the %s: %.2f'):format(i, area == G.hand and 'hand' or 'jokers', over)) break end
                end
            end
        end
        G.boss_throw_hand = nil
        G.hand:unhighlight_all()
        for _ = 1, 5 do G.play:emplace(G.hand:remove_card(G.hand.cards[1])) end
        G.GAME.blind:set_blind(G.P_BLINDS.bl_small) wait(1)
    end
end
check(count > 0, 'pop-ups looked at: ' .. count)
done()
