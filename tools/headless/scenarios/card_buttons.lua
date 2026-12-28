-- The buttons of every kind of card in every place it can get to: for sale, bought, bought and used,
-- redeemed, in a pack, taken from it, used, sold, dragged, saved and continued. After each step
-- every card there is, chosen in turn, may have only the buttons of its place, whole on the screen and
-- none over another (card_buttons_check in the harness; what it finds is an issue of the run).
wait_title()
unlock_all()
G.SETTINGS.portrait_layout = tonumber(os.getenv('BPM_HL_LAYOUT') or 1)
G.FUNCS.start_run(nil, { stake = 1, seed = 'BPMTEST1' })
select_blind()
wait_until(function()
    return #G.hand.cards > 0 and input_ready()
end, 20, 'cards in hand')

local AREAS = { 'jokers', 'consumeables', 'shop_jokers', 'shop_vouchers', 'shop_booster', 'pack_cards' }
local function look(where)
    wait(0.8)
    card_buttons_check(where)
    for _, name in ipairs(AREAS) do
        local area = G[name]
        local there = area and area.T and area.T.y < G.ROOM.T.h
        for _, card in ipairs(there and area.cards or {}) do
            area:unhighlight_all()
            area:add_to_highlighted(card, true)
            wait(0.35)
            card_buttons_check(where .. ', ' .. name .. ' chosen')
        end
        if area and area.cards then
            area:unhighlight_all()
        end
    end
    wait(0.3)
    card_buttons_check(where .. ', none chosen')
end

local function to_shop()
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
end
to_shop()
G.GAME.dollars = 500
G.jokers.config.card_limit, G.consumeables.config.card_limit = 12, 12
look('shop')
shot('shop')

-- One of each kind for sale.
local function offer(set, key)
    local card = create_card(set, G.shop_jokers, nil, nil, nil, nil, key)
    create_shop_card_ui(card, set, G.shop_jokers)
    G.shop_jokers:emplace(card)
    wait(0.5)
    return card
end
local function bought(card, id)
    G.FUNCS.buy_from_shop({ config = { ref_table = card, id = id or 'buy' } })
    wait(2)
end
for _, kind in ipairs({ { 'Joker', 'j_joker' }, { 'Tarot', 'c_high_priestess' }, { 'Planet', 'c_pluto' }, { 'Spectral', 'c_black_hole' }, { 'Tarot', 'c_hermit' }, { 'Base', 'c_base' } }) do
    step(kind[2] .. ' bought', function()
        local card = offer(kind[1], kind[2])
        look(kind[2] .. ' offered')
        bought(card)
        check(card.area ~= G.shop_jokers, kind[2] .. ' is bought')
        look(kind[2] .. ' bought')
    end)
end
step('bought and used', function()
    local card = offer('Tarot', 'c_hermit')
    bought(card, 'buy_and_use')
    wait(3)
    look('bought and used')
end)
shot('bought')
step('used', function()
    local card = G.consumeables.cards[1]
    G.consumeables:add_to_highlighted(card, true)
    wait(0.5)
    G.FUNCS.use_card({ config = { ref_table = card } })
    wait(4)
    look('used')
end)
step('sold', function()
    local card = G.jokers.cards[1]
    G.jokers:add_to_highlighted(card, true)
    wait(0.5)
    G.FUNCS.sell_card({ config = { ref_table = card } })
    wait(2)
    look('sold')
end)
step('redeemed', function()
    local card = G.shop_vouchers.cards[1]
    G.shop_vouchers:add_to_highlighted(card, true)
    wait(0.5)
    G.FUNCS.use_card({ config = { ref_table = card } })
    wait(5)
    look('redeemed')
end)
step('rerolled', function()
    G.FUNCS.reroll_shop()
    wait(3)
    look('rerolled')
end)

-- Every kind of pack, and a card taken from it.
for _, key in ipairs({ 'p_arcana_mega_1', 'p_celestial_mega_1', 'p_spectral_mega_1', 'p_standard_mega_1', 'p_buffoon_mega_1' }) do
    step(key, function()
        local center = G.P_CENTERS[key]
        local pack = Card(G.shop_booster.T.x, G.shop_booster.T.y, G.CARD_W * 1.27, G.CARD_H * 1.27, G.P_CARDS.empty, center, { bypass_discovery_center = true, bypass_discovery_ui = true })
        create_shop_card_ui(pack, 'Booster', G.shop_booster)
        G.shop_booster:emplace(pack)
        wait(0.5)
        look(key .. ' offered')
        G.FUNCS.use_card({ config = { ref_table = pack } })
        wait_until(function()
            return G.pack_cards and G.pack_cards.cards and #G.pack_cards.cards > 1
        end, 20, 'its cards')
        wait(3)
        look(key .. ' opened')
        shot(key)
        local card = G.pack_cards.cards[1]
        if G.hand and G.hand.cards[1] and card.ability.consumeable and (card.ability.consumeable.max_highlighted or 0) > 0 then
            for k = 1, card.ability.consumeable.max_highlighted do
                G.hand:add_to_highlighted(G.hand.cards[k], true)
            end
        end
        G.pack_cards:add_to_highlighted(card, true)
        wait(0.6)
        if card.children.use_button and (not card.ability.consumeable or card:can_use_consumeable()) then
            G.FUNCS.use_card({ config = { ref_table = card } })
            wait(4)
        end
        if G.STATE ~= G.STATES.SHOP and G.pack_cards and G.pack_cards.cards then
            look(key .. ' one taken')
        end
        if G.STATE ~= G.STATES.SHOP then
            G.FUNCS.skip_booster()
        end
        wait_state('SHOP', 30)
        wait(2)
        look(key .. ' closed')
    end)
end

step('continued', function()
    save_run()
    G.FILE_HANDLER.force = true
    wait(2)
    G.FUNCS.go_to_menu()
    wait_title()
    wait(1)
    G.FUNCS.start_run(nil, { savetext = STR_UNPACK(get_compressed(G.SETTINGS.profile .. '/save.jkr')) })
    wait_state('SHOP', 40)
    wait(4)
    look('continued')
    shot('continued')
end)
step('next round', function()
    G.FUNCS.toggle_shop()
    wait_state('BLIND_SELECT', 40)
    wait(3)
    look('blinds')
    select_blind()
    wait_state('SELECTING_HAND', 40)
    wait(2)
    look('round')
    shot('round')
end)
small_text_check()
done()
