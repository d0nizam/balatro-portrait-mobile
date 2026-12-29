-- The buttons that choose and move cards of a large hand (Settings > Accessibility): turned on on its
-- page, looked at in every layout, then every card reached, chosen, put back and played with them
-- alone.
wait_title()
unlock_all()
G.FUNCS.start_run(nil, { stake = 1, seed = 'BPMTEST1' })
select_blind()
wait_until(function()
    return #G.hand.cards > 0 and input_ready()
end, 20, 'cards in hand')
check(find({ id = 'portrait_pick' }) == nil, 'off: no buttons')
G.hand:change_size(8)
wait(3)
if #G.hand.cards < 16 then
    G.FUNCS.draw_from_deck_to_hand(8)
    wait(3)
end
local COUNT = #G.hand.cards
check(COUNT >= 16, 'a large hand: ' .. COUNT)

G.FUNCS.settings()
settle_ui()
local _, tabs = find({ button = 'change_tab' })
tap_node(tabs[#tabs])
settle_ui()
local _, boxes = find({ button = 'toggle_button' })
for _, box in ipairs(boxes) do
    if box.config.ref_table.ref_value == 'portrait_picker' then
        tap_node(box)
    end
end
wait(0.3)
check(G.SETTINGS.portrait_picker == true, 'a tap on its page turns it on')
screen_check('option')
G.FUNCS.exit_overlay_menu()
wait(1.5)

-- At the bottom in every layout, beside the table in landscape and over the hand where the screen
-- has no room there, at the sizes set and at the largest ones.
local function placed(where)
    for _, id in ipairs({ 'portrait_pick_left', 'portrait_pick', 'portrait_pick_move', 'portrait_pick_right' }) do
        check_on_screen({ id = id }, where .. ': ' .. id)
    end
    local box = find({ id = 'portrait_pick' }).UIBox
    if G.F_PORTRAIT then
        local bar = G.buttons.T.y + G.buttons.T.h
        check(box.T.y > bar + 0.2 and box.T.y < bar + 0.4, ('%s: under Play and Discard (%.2f)'):format(where, box.T.y - bar))
    elseif love.graphics.getWidth() / love.graphics.getHeight() > 2 then
        check(box.T.x > G.consumeables.T.x + G.consumeables.T.w and box.T.y > G.consumeables.T.y + G.consumeables.T.h, where .. ': beside the table')
    else
        check(box.T.y > G.jokers.T.y + G.jokers.T.h and box.T.y + box.T.h < G.hand.T.y - 0.3, where .. ': between the jokers and the hand')
    end
    check(box.T.h >= 0.9, ('%s: high enough for a finger (%.2f)'):format(where, box.T.h))
    screen_check('picker ' .. where)
end
local function each_layout(note)
    for i = 1, G.F_PORTRAIT and 3 or 1 do
        if G.F_PORTRAIT then
            G.FUNCS.change_portrait_layout({ to_key = i })
        end
        wait(1)
        tap_node(find({ id = 'portrait_pick' }))
        wait(0.6)
        placed((G.F_PORTRAIT and portrait_layout() or 'lying') .. note)
        check(#G.hand.highlighted == 1, 'the middle button chooses a card' .. note)
        tap_node(find({ id = 'portrait_pick' }))
        wait(0.3)
    end
end
each_layout('')
if G.F_PORTRAIT then
    G.SETTINGS.swipe_only_mode = true
    on_swipe_only_setting_changed(true)
    each_layout(', swipe only')
    G.SETTINGS.swipe_only_mode = false
    on_swipe_only_setting_changed(false)
end
local sizes = portrait_sizes()
local usual = { buttons = sizes.buttons, table = sizes.table }
sizes.buttons, sizes.table = 200, 200
portrait_sizes_changed()
each_layout(', large')
sizes.buttons, sizes.table = usual.buttons, usual.table
portrait_sizes_changed()
if G.F_PORTRAIT then
    G.FUNCS.change_portrait_layout({ to_key = 1 })
end
wait(1)

local function on()
    return G.hand.portrait_picked
end
-- Only choosing raises a card.
local function raised(card)
    local others, n = 0, 0
    for _, other in ipairs(G.hand.cards) do
        if other ~= card and not other.highlighted then
            others, n = others + other.T.y, n + 1
        end
    end
    return others / n - card.T.y > 0.3 * G.HIGHLIGHT_H
end
check(not raised(on()), 'the card the buttons are on lies in the row')
local seen, count = {}, 0
for _ = 1, COUNT do
    tap_node(find({ id = 'portrait_pick_right' }))
    wait(0.25)
    if not seen[on()] then
        seen[on()] = true
        count = count + 1
    end
end
check(count == COUNT, 'the right arrow reaches every card: ' .. count .. ' of ' .. COUNT)
local first = on()
tap_node(find({ id = 'portrait_pick' }))
wait(0.4)
check(first.highlighted, 'the middle button chooses the card')
screen_check('chosen')
tap_node(find({ id = 'portrait_pick' }))
wait(0.4)
check(not first.highlighted, 'and puts it back')
for _ = 1, 2 do
    tap_node(find({ id = 'portrait_pick' }))
    wait(0.3)
    tap_node(find({ id = 'portrait_pick_left' }))
    wait(0.3)
end
check(#G.hand.highlighted == 2, 'two cards chosen with the buttons: ' .. #G.hand.highlighted)

-- Held, an arrow goes on by itself.
local before = on()
local x, y, w, h = rect(find({ id = 'portrait_pick_left' }))
tap(x + w / 2, y + h / 2, 1.2)
wait(0.4)
local moved = 0
for k, card in ipairs(G.hand.cards) do
    if card == before then
        moved = moved + k
    elseif card == on() then
        moved = moved - k
    end
end
check(moved % COUNT >= 3, 'a held arrow goes on: ' .. moved % COUNT .. ' cards')

-- With Move on, the arrows carry the card.
local function place(card)
    for k, other in ipairs(G.hand.cards) do
        if other == card then
            return k
        end
    end
end
local carried = on()
local from = place(carried)
tap_node(find({ id = 'portrait_pick_move' }))
wait(0.3)
tap_node(find({ id = 'portrait_pick_right' }))
wait(0.6)
check(on() == carried and place(carried) == from % #G.hand.cards + 1, ('the right arrow carries the card: %d to %d'):format(from, place(carried)))
screen_check('moving')
tap_node(find({ id = 'portrait_pick_move' }))
wait(0.3)
tap_node(find({ id = 'portrait_pick_right' }))
wait(0.6)
check(on() ~= carried and place(carried) == from % #G.hand.cards + 1, 'and leaves it there once Move is off')

local hands = G.GAME.current_round.hands_left
tap_ui({ button = 'play_cards_from_highlighted' })
wait(0.6)
check(not find({ id = 'portrait_pick' }), 'out of the way while the hand is played')
wait_until(function()
    return G.GAME.current_round.hands_left < hands and (G.STATE == G.STATES.SELECTING_HAND or G.STATE == G.STATES.ROUND_EVAL)
end, 40, 'the hand to be scored')
wait(1)
if G.STATE == G.STATES.SELECTING_HAND then
    tap_node(find({ id = 'portrait_pick' }))
    wait(0.3)
    check(#G.hand.highlighted == 1, 'and there again for the next one')
end
screen_check('next')
done()
