-- Where a description lies, with a finger held on every kind of card: close to its card, over
-- neither it nor its price, and upright over the card wherever there is room, under the hand
-- that holds it only at the top of the screen. From the first frame it is drawn in.
wait_title()
unlock_all()

local GAP = 0.2 -- the game's own is 0.13 above and 0.1 below

local function overlap(a, b)
    return math.min(a.x + a.w, b.x + b.w) - math.max(a.x, b.x) > 0.06 and math.min(a.y + a.h, b.y + b.h) - math.max(a.y, b.y) > 0.06
end

local function look(card, tag)
    local bubble = card.children.h_popup
    if not check(bubble, tag .. ': it has a description') then return end
    local c, b, price = card.VT, bubble.VT, card.children.price and card.children.price.VT
    local top = price and math.min(c.y, price.y) or c.y
    local over, under = top - b.y - b.h, b.y - c.y - c.h
    local beside = math.max(c.x - b.x - b.w, b.x - c.x - c.w)
    local text = ('%s, %.2f over, %.2f under, %.2f beside'):format(bubble.alignment.type, over, under, beside)
    check(math.max(over, under, beside) <= GAP, tag .. ': close to its card: ' .. text)
    check(not overlap(b, c), tag .. ': not over its card: ' .. text)
    if G.F_PORTRAIT then
        check(not price or not overlap(b, price), tag .. ': the price is in sight: ' .. text)
        local info = bubble.portrait_infotip
        local need = b.h + (info and info.VT.y + info.VT.h <= b.y and info.VT.h or 0)
        if need + 0.6 < top then check(over > -0.06, tag .. ': over the card, there is room: ' .. text) end
    end
end

local function hold(card, tag)
    local x, y, w, h = rect(card)
    x, y = x + w / 2, y + h / 2
    love.event.push('mousemoved', x, y, 0, 0, true)
    frames(2)
    love.event.push('touchpressed', 9, x, y, 0, 0, 1)
    for _ = 1, 60 do
        frames(1)
        if card.children.h_popup then break end
    end
    look(card, tag .. ', at once')
    frames(24)
    look(card, tag)
    text_audit(tag)
    shot(tag)
    love.event.push('touchreleased', 9, x, y, 0, 0, 1)
    frames(20)
    if card.highlighted and card.area then card.area:unhighlight_all() end
    frames(6)
end

step('Collection', function()
    G.FUNCS.overlay_menu({definition = create_UIBox_your_collection_jokers()})
    settle_ui()
    for row = 1, #G.your_collection do hold(G.your_collection[row].cards[1 + row % 2], 'collection_row_' .. row) end
    G.FUNCS.exit_overlay_menu()
    settle_ui()
end)

G.FUNCS.start_run(nil, {stake = 1, seed = os.getenv('BPM_HL_SEED') or 'BPMTEST1'})
wait_state('BLIND_SELECT', 30)
for _, key in ipairs({'j_crazy', 'j_blackboard', 'j_gros_michel', 'j_lucky_cat'}) do add_joker(key) end
local tarot = create_card('Tarot', G.consumeables, nil, nil, nil, nil, 'c_magician')
tarot:add_to_deck()
G.consumeables:emplace(tarot)
select_blind()
wait_until(function() return #G.hand.cards > 0 and input_ready() end, 20, 'cards in hand')

step('at the table', function()
    hold(G.jokers.cards[1], 'joker_first')
    hold(G.jokers.cards[4], 'joker_last') -- two bubbles
    hold(G.consumeables.cards[1], 'item')
    hold(G.hand.cards[1], 'hand_first')
    hold(G.hand.cards[#G.hand.cards], 'hand_last')
end)

step('carried about', function()
    G.SETTINGS.portrait_card_actions = 2 -- buttons only: the strips put the description away
    local card, W, H = G.jokers.cards[1], love.graphics.getDimensions()
    local x, y, w, h = rect(card)
    x, y = x + w / 2, y + h / 2
    love.event.push('touchpressed', 9, x, y, 0, 0, 1)
    frames(12)
    for _, to in ipairs({{0.5, 0.5}, {0.5, 0.75}, {0.12, 0.45}, {0.5, 0.12}}) do
        local from_x, from_y = x, y
        for i = 1, 14 do
            x, y = from_x + (to[1] * W - from_x) * i / 14, from_y + (to[2] * H - from_y) * i / 14
            love.event.push('touchmoved', 9, x, y, 0, 0, 1)
            frames(1)
        end
        frames(24)
        look(card, ('carried to %.2f, %.2f'):format(to[1], to[2]))
    end
    shot('carried')
    love.event.push('touchreleased', 9, x, y, 0, 0, 1)
    wait(1)
end)

G.GAME.chips = 1e6
G.STATE, G.STATE_COMPLETE = G.STATES.HAND_PLAYED, true
end_round()
wait_until(function() return G.STATE == G.STATES.ROUND_EVAL and find({button = 'cash_out'}) end, 40, 'cash out')
wait(3)
G.FUNCS.cash_out(find({button = 'cash_out'}))
wait_until(function() return G.STATE == G.STATES.SHOP and G.shop_booster and #G.shop_booster.cards > 0 and input_ready() end, 40, 'the shop')
wait(2)
step('in the shop', function()
    hold(G.jokers.cards[1], 'shop_joker')
    for i, card in ipairs(G.shop_jokers.cards) do hold(card, 'for_sale_' .. i) end
    if G.shop_vouchers.cards[1] then hold(G.shop_vouchers.cards[1], 'voucher') end
    for i, card in ipairs(G.shop_booster.cards) do hold(card, 'pack_' .. i) end
end)
