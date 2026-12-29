-- The shop saved and continued: what is for sale is drawn larger than on its shelf, and must
-- come back so, and become a card like the others when it is bought. Its button hangs under it
-- whenever it was made, also while the shop was still below the screen.
wait_title()
unlock_all()
G.SETTINGS.portrait_layout = tonumber(os.getenv('BPM_HL_LAYOUT') or 2)
G.FUNCS.start_run(nil, { stake = 1, seed = 'BPMTEST1' })
wait_state('BLIND_SELECT', 40)
wait_until(function()
    dismiss_popups()
    return find({ button = 'select_blind' })
end, 30, 'blinds')
wait(2)
select_blind()
wait_state('SELECTING_HAND', 40)
wait(1)
G.GAME.chips = G.GAME.blind.chips - 1
tap_node(G.hand.cards[1])
wait(0.5)
G.FUNCS.play_cards_from_highlighted()
wait_state('ROUND_EVAL', 60)
wait_until(function()
    return find({ button = 'cash_out' })
end, 40, 'cash out')
wait(1.5)
tap_ui({ button = 'cash_out' })
local function shop()
    wait_until(function()
        return G.STATE == G.STATES.SHOP
            and G.shop_jokers
            and #G.shop_jokers.cards > 0
            and find({ id = 'next_round_button' })
    end, 40, 'shop')
    wait(3)
end
shop()
G.GAME.dollars = 50
local function sizes()
    local o = {}
    for _, a in ipairs({ G.shop_jokers, G.shop_vouchers, G.shop_booster, G.jokers, G.consumeables, G.deck }) do
        o[#o + 1] = string.format('%.2fx%.2f %.2f', a.T.w, a.T.h, a.card_w or 0)
        for _, c in ipairs(a.cards) do
            if a ~= G.deck then
                o[#o + 1] = string.format('[%.2fx%.2f]', c.T.w, c.T.h)
            end
        end
    end
    return table.concat(o, ' ')
end
local function buttons_under(when)
    for _, area in ipairs({ G.shop_jokers, G.shop_vouchers, G.shop_booster }) do
        for _, card in ipairs(area.cards) do
            tap_node(card)
            wait(1)
            local button = card.children.buy_button.VT
            local gap = button.y - card.VT.y - card.VT.h
            check(card.highlighted and gap > -1.2 and gap < 0.1, when .. ', the button is under its card: ' .. gap)
            tap_node(card)
            wait(0.5)
        end
    end
end
local before = sizes()
log('BEFORE', before)
screen_check('shop')
buttons_under('at first')
save_run()
wait(2)
G.FUNCS.go_to_menu()
wait_title(60)
G.SAVED_GAME = nil
tap_ui({ id = 'main_menu_play' })
wait(1.2)
tap_ui({ button = 'start_setup_run' })
shop()
local after = sizes()
log('AFTER ', after)
screen_check('shop_again')
local same, was = true, {}
for n in before:gmatch('%d+%.%d+') do
    was[#was + 1] = tonumber(n)
end
local k = 0
for n in after:gmatch('%d+%.%d+') do
    k = k + 1
    same = same and was[k] and math.abs(was[k] - tonumber(n)) < 0.03
end
check(same and k == #was, 'the shop comes back with cards of the same size')
buttons_under('continued')
tap_node(G.shop_jokers.cards[1])
wait(1.5)
tap_ui({ button = 'buy_from_shop' })
wait(2)
local j = G.jokers.cards[1] or G.consumeables.cards[1]
check(
    j and math.abs(j.T.w - G.CARD_W) < 0.01,
    'a bought card is the size of the others on its shelf: ' .. tostring(j and j.T.w) .. ' / ' .. G.CARD_W
)
-- A consumable is offered with Buy and Use, which stays in the shop.
local tarot = create_card('Tarot', G.shop_jokers, nil, nil, nil, nil, 'c_high_priestess')
create_shop_card_ui(tarot, 'Tarot', G.shop_jokers)
G.shop_jokers:emplace(tarot)
wait(1)
tap_node(tarot)
wait(1)
check(tarot.children.buy_and_use_button ~= nil, 'a consumable can be bought and used')
G.FUNCS.buy_from_shop({ config = { ref_table = tarot, id = 'buy' } })
wait(2)
tap_node(tarot)
wait(1)
check(tarot.area == G.consumeables and tarot.children.use_button ~= nil, 'bought, it can be used and sold')
check(not (tarot.children.buy_button or tarot.children.buy_and_use_button), 'and no longer bought')
screen_check('bought')
tap_ui({ button = 'reroll_shop' })
wait(3)
log('REROLL', sizes())
screen_check('reroll')
tap_node(G.shop_booster.cards[1])
wait(1.5)
tap_ui({ button = 'use_card' })
wait_until(function()
    return G.pack_cards and #G.pack_cards.cards > 1
end, 30, 'pack')
wait(4)
screen_check('pack')
portrait_sizes_changed()
wait_until(function()
    return find({ button = 'skip_booster' })
end, 10, 'skip')
tap_ui({ button = 'skip_booster' })
shop()
log('BACK  ', sizes())
screen_check('shop_back')
buttons_under('back from a pack')
done()
