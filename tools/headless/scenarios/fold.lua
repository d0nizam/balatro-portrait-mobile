-- A foldable opened and closed on every screen of a run: the outer screen is long and narrow,
-- the inner one nearly square. Afterwards everything has to stand as if it had been built there.
local OUTER, INNER = { 360, 840 }, { 720, 880 }
wait_title()
unlock_all()

local function turn(to)
    resize(to[1], to[2])
    wait_until(function()
        return love.graphics.getWidth() == to[1] and math.abs(G.CANVAS:getWidth() / G.CANV_SCALE - to[1]) <= 2
    end, 10, 'the screen to change')
    wait_real(0.6)
    wait_until(function()
        -- Under an open menu the table waits, and the title comes in slowly.
        local top = G.OVERLAY_MENU or G.STAGE == G.STAGES.MAIN_MENU and G.MAIN_MENU_UI
        return input_ready() and not (top and math.abs(top.VT.y - top.T.y) > 0.01) and (G.STAGE == G.STAGES.RUN or G.PROFILE_BUTTON)
    end, 20, 'the screen to stand still')
    wait(1.5)
end

-- Folds and unfolds, looks at both.
local function both(name, looks)
    for _, side in ipairs({ { 'open', INNER }, { 'closed', OUTER } }) do
        turn(side[2])
        local tag = name .. '_' .. side[1]
        screen_check(tag)
        looks(tag)
    end
end

local function table_stands(tag)
    frame_check(tag)
    overlap_check(tag)
    local room = G.ROOM.T
    local wide = math.min(room.w - 0.5, 11.4)
    check(math.abs(G.HUD.T.w - wide) < 0.3, string.format('%s: the panel is as wide as its frame (%.2f of %.2f)', tag, G.HUD.T.w, wide))
    for _, area in ipairs({ 'jokers', 'consumeables', 'deck', 'hand' }) do
        local T = G[area].T
        check(T.x > -0.05 and T.x + T.w < room.w + 0.05 and T.y >= G.HUD.T.y + G.HUD.T.h - 0.05, tag .. ': ' .. area .. ' in the room, under the panel')
    end
    check(G.jokers.T.y + G.jokers.T.h <= G.play.T.y + 0.05, string.format('%s: jokers end at %.2f, the table starts at %.2f', tag, G.jokers.T.y + G.jokers.T.h, G.play.T.y))
end

turn(OUTER)
both('title', function(tag)
    check_on_screen({ id = 'main_menu_play' }, tag .. ': Play')
    check_on_screen({ button = 'profile_select' }, tag .. ': Profile')
end)
G.FUNCS.start_run(nil, { stake = 1, seed = 'BPMTEST1' })
wait_state('BLIND_SELECT', 40)
wait_until(function()
    dismiss_popups()
    return find({ button = 'select_blind' })
end, 30, 'blinds')
wait(2)
both('blinds', function(tag)
    check_on_screen({ button = 'select_blind' }, tag .. ': Select')
end)
select_blind()
wait_until(function()
    return #G.hand.cards > 0 and input_ready()
end, 20, 'cards in hand')
wait(1.5)
for option, layout in ipairs(PORTRAIT_LAYOUTS) do
    G.FUNCS.change_portrait_layout({ to_key = option })
    wait(1)
    both(layout, function(tag)
        table_stands(tag)
        check_on_screen({ id = 'play_button' }, tag .. ': Play')
        check_on_screen({ id = 'discard_button' }, tag .. ': Discard')
    end)
end
G.FUNCS.change_portrait_layout({ to_key = 1 })
wait(1.5)
G.FUNCS.settings()
settle_ui()
both('settings', function(tag)
    check_on_screen({ id = 'overlay_menu_back_button' }, tag .. ': Back')
end)
G.FUNCS.exit_overlay_menu()
wait(1.5)
table_stands('after settings')
G.GAME.chips = G.GAME.blind.chips
for _, card in ipairs(best_hand()) do
    tap_node(card)
    wait(0.12)
end
tap_ui({ id = 'play_button' })
wait_state('ROUND_EVAL', 60)
wait_until(function()
    return find({ button = 'cash_out' })
end, 30, 'Cash Out')
wait(1)
both('cash_out', function(tag)
    check_on_screen({ button = 'cash_out' }, tag .. ': Cash Out')
end)
tap_ui({ button = 'cash_out' }, 30)
wait_state('SHOP', 30)
wait_until(function()
    return G.shop_jokers and #G.shop_jokers.cards > 0 and input_ready()
end, 20, 'the shop')
wait(1.5)
both('shop', function(tag)
    check_on_screen({ id = 'next_round_button' }, tag .. ': Next Round')
    for _, area in ipairs({ G.shop_jokers, G.shop_vouchers, G.shop_booster }) do
        for _, card in ipairs(area.cards) do
            local ok, where = on_screen(card, 4)
            check(ok, tag .. ': a card for sale on the screen ' .. where)
        end
    end
end)
done()
