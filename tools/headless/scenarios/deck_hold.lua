-- What is left in the deck, which shows while a finger is held on the deck: in every layout, at
-- the sizes set and at the largest ones, with the lines it can have under its numbers. A tap opens
-- the whole deck, and that alone.
wait_title()
unlock_all()
G.FUNCS.start_run(nil, { stake = 1, seed = 'BPMTEST1' })
select_blind()
wait_until(function()
    return #G.hand.cards > 0 and input_ready()
end, 20, 'cards in hand')
G.jokers:unhighlight_all()
add_joker('j_smeared')
for k = 1, 3 do
    G.deck.cards[k]:set_ability(G.P_CENTERS.m_stone)
    G.deck.cards[k + 3].ability.wheel_flipped = true
end
wait(1)
local x, y, w, h
local function hold(name)
    x, y, w, h = rect(G.deck.cards[1])
    local px, py = x + w / 2, y + h / 2
    love.event.push('touchpressed', 991, px, py, 0, 0, 1)
    wait_until(function()
        return G.deck_preview
    end, 5, 'the deck window')
    wait(1)
    local box = G.deck_preview
    check(box and not box.REMOVED, name .. ': stays while the finger is there')
    local T, bottom = box.UIRoot.T, G.hand.T.y
    check(T.x >= 0 and T.x + T.w <= G.ROOM.T.w + 0.01, ('%s: on the screen (%.2f..%.2f of %.2f)'):format(name, T.x, T.x + T.w, G.ROOM.T.w))
    check(T.y + T.h <= bottom and (G.F_PORTRAIT or T.y > G.jokers.T.y + G.jokers.T.h + portrait_count_height()) and (not G.F_PORTRAIT or T.y > G.deck.T.y + G.deck.T.h), ('%s: between the deck and the hand (%.2f..%.2f)'):format(name, T.y, T.y + T.h))
    local columns = box.UIRoot.children[1].children[1].children
    for k = 2, #columns[1].children do
        local suit, row = columns[1].children[k].T, columns[2].children[k].T
        check(math.abs(suit.y + suit.h / 2 - row.y - row.h / 2) < 0.05, ('%s: suit %d in line with its numbers'):format(name, k - 1))
    end
    shot('deck_' .. name)
    love.event.push('touchreleased', 991, px, py, 0, 0, 1)
    wait_until(function()
        return not G.deck_preview
    end, 5, 'the deck window to close')
    wait(1)
end
local function each(note)
    for i = 1, G.F_PORTRAIT and 3 or 1 do
        if G.F_PORTRAIT then
            G.FUNCS.change_portrait_layout({ to_key = i })
        end
        wait(1.5)
        hold((G.F_PORTRAIT and portrait_layout() or 'lying') .. note)
    end
end
each('')
x, y, w, h = rect(G.deck.cards[1])
local px, py, small = x + w / 2, y + h / 2, false
love.event.push('touchpressed', 992, px, py, 0, 0, 1)
local pressed = G.TIMERS.TOTAL
wait_until(function()
    small = small or G.deck_preview ~= nil
    return G.TIMERS.TOTAL - pressed > 0.2 * G.SPEEDFACTOR
end, 5, 'the end of a slow tap')
love.event.push('touchreleased', 992, px, py, 0, 0, 1)
wait_until(function()
    small = small or G.deck_preview ~= nil
    return G.OVERLAY_MENU
end, 5, 'the whole deck')
check(not small, 'a tap on the deck opens the whole deck without the small window')
settle_ui()
G.FUNCS.exit_overlay_menu()
settle_ui()
portrait_sizes().table = 200
portrait_sizes_changed()
each('_large')
clean_check()
done()
