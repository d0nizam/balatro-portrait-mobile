-- The same buttons for a row of many jokers, which Cryptid and negative ones make: a tap somewhere on
-- it, then the arrows to the joker wanted, moved along the row, put back and sold, in a round and in
-- the shop, in every layout.
wait_title(180) -- Cryptid is long about its start
unlock_all()
G.SETTINGS.portrait_layout = 1
G.SETTINGS.portrait_picker = true
G.FUNCS.start_run(nil, { stake = 1, seed = 'BPMTEST1' })
select_blind()
wait_until(function()
    return #G.hand.cards > 0 and input_ready()
end, 20, 'cards in hand')

local COUNT = tonumber(os.getenv('BPM_HL_JOKERS') or 20)
local function add(from, to, negative)
    for k = from, to do
        local card = create_card('Joker', G.jokers, nil, nil, nil, nil, G.P_CENTER_POOLS.Joker[k].key)
        if negative then
            card:set_edition({ negative = true }, true, true)
        end
        card:add_to_deck()
        G.jokers:emplace(card)
    end
end

local function touch(card)
    local unit = G.TILESCALE * G.TILESIZE
    local x, y = (card.T.x + 0.1 + G.ROOM.T.x) * unit, (card.T.y + card.T.h / 2 + G.ROOM.T.y) * unit
    love.event.push('mousemoved', x, y, 0, 0, true)
    frames(2)
    love.event.push('touchpressed', 901, x, y, 0, 0, 1)
    wait_real(0.08)
    love.event.push('touchreleased', 901, x, y, 0, 0, 1)
    frames(4)
    wait_real(0.4)
    wait(0.4)
end
local function finger(id)
    local x, y, w, h = rect(find({ id = id }))
    x, y = x + w / 2, y + h / 2
    love.event.push('mousemoved', x, y, 0, 0, true)
    frames(2)
    love.event.push('touchpressed', 901, x, y, 0, 0, 1)
    wait_real(0.08)
    love.event.push('touchreleased', 901, x, y, 0, 0, 1)
    frames(4)
    wait_real(0.4)
    wait(0.4)
end
local function chosen()
    local card = G.jokers.highlighted[1]
    for k, other in ipairs(G.jokers.cards) do
        if other == card then
            return card, k
        end
    end
end

add(1, 4)
wait(1)
touch(G.jokers.cards[2])
check(chosen() ~= nil, 'a tap chooses a joker')
local beside = not G.F_PORTRAIT and love.graphics.getWidth() / love.graphics.getHeight() > 2
check(find({ id = 'portrait_pick' }).UIBox.config.major ~= G.jokers, 'four jokers need no buttons')
G.jokers:unhighlight_all()
add(5, COUNT, true)
wait(5)

local function row(where)
    touch(G.jokers.cards[8])
    local card, k = chosen()
    if not card then
        check(false, where .. ': a tap chooses a joker')
        return
    end
    for _, id in ipairs({ 'portrait_pick_left', 'portrait_pick', 'portrait_pick_move', 'portrait_pick_right' }) do
        check_on_screen({ id = id }, where .. ': ' .. id)
    end
    local box = find({ id = 'portrait_pick' }).UIBox
    if beside then
        check(box.T.x > G.consumeables.T.x + G.consumeables.T.w, where .. ': beside the table')
    else
        check(box.config.major == G.jokers and box.T.y > G.jokers.T.y + G.jokers.T.h + 0.3, where .. ': under the jokers and their number')
    end
    finger('portrait_pick_right')
    local next_card, next_k = chosen()
    check(next_k == k + 1, ('%s: the right arrow goes to the next: %d to %s'):format(where, k, tostring(next_k)))
    check(#G.jokers.highlighted == 1, where .. ': one at a time')
    local popup = next_card and next_card.children.h_popup
    check(popup ~= nil, where .. ': with its description')
    if popup then
        box = find({ id = 'portrait_pick' }).UIBox
        local a, b = popup.T, box.T
        check(a.y >= b.y + b.h or a.y + a.h <= b.y or a.x >= b.x + b.w or a.x + a.w <= b.x, ('%s: clear of the buttons (%.2f to %.2f)'):format(where, a.y, b.y + b.h))
    end
    screen_check(where)
    finger('portrait_pick_move')
    finger('portrait_pick_left')
    local moved, moved_k = chosen()
    check(moved == next_card and moved_k == next_k - 1, ('%s: Move carries it to the left: %d to %d'):format(where, next_k, moved_k or 0))
    finger('portrait_pick_move')
    finger('portrait_pick')
    check(#G.jokers.highlighted == 0, where .. ': and it is put back')
end

local function every_layout(where)
    for i = 1, G.F_PORTRAIT and 3 or 1 do
        if G.F_PORTRAIT then
            G.FUNCS.change_portrait_layout({ to_key = i })
        end
        wait(1)
        row((G.F_PORTRAIT and portrait_layout() or 'lying') .. ', ' .. where)
    end
end
every_layout('round')
check(find({ id = 'portrait_pick' }).UIBox.config.major ~= G.jokers, 'then the buttons are for the hand again')

G.GAME.chips = G.GAME.blind.chips
G.STATE = G.STATES.NEW_ROUND
G.STATE_COMPLETE = false
wait_until(function()
    return G.STATE == G.STATES.ROUND_EVAL and find({ id = 'cash_out_button' })
end, 40, 'cash out')
wait(1)
G.FUNCS.cash_out(find({ id = 'cash_out_button' }))
wait_until(function()
    return G.STATE == G.STATES.SHOP and find({ id = 'next_round_button' })
end, 40, 'shop')
wait(3)
check(not find({ id = 'portrait_pick' }), 'not in the shop until a joker is chosen')
every_layout('shop')

touch(G.jokers.cards[8])
local count = #G.jokers.cards
finger('portrait_pick_right')
tap_ui({ button = 'sell_card' })
wait(2)
check(#G.jokers.cards == count - 1, 'the one chosen is sold')
check(not find({ id = 'portrait_pick' }), 'and the buttons are gone')
done()
