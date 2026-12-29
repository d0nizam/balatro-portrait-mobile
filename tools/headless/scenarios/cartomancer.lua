-- Cartomancer on the phone (run with --mods smods-...,cartomancer): its tabs lie over their page
-- upright, Hide and Zoom and the slider over many jokers are for a finger, a joker can be picked
-- while zoomed, its sorting switch and score popup are in every layout. Without it: nothing to check.
wait_title(120)
if not Cartomancer then log('Cartomancer is not loaded: nothing to check') return end

local function page(tag) settle_ui() wait(0.3) screen_check(tag) end
local FINGER = 40 -- of 540 pixels across, or down when lying

step('settings', function()
    if not SMODS then return end
    G.FUNCS.openModUI_cartomancer({config = {}})
    settle_ui()
    for _, tab in ipairs(select(2, find({button = 'change_tab'}))) do
        if tab.config.id == 'tab_but_' .. localize('b_config') then tap_node(tab) break end
    end
    settle_ui()
    local _, tabs = find({button = 'cartomancer_settings_change_tab'})
    check(#tabs == 6, 'its six tabs: ' .. #tabs)
    for i = 1, 6 do
        local _, now = find({button = 'cartomancer_settings_change_tab'})
        tap_node(now[i])
        page('cartomancer_' .. i)
    end
    local first, last = tabs[1], tabs[2]
    if G.F_PORTRAIT then check(math.abs(first.T.y - last.T.y) < 0.1, 'tabs beside each other') end
    G.FUNCS.exit_overlay_menu()
    settle_ui()
end)

G.FUNCS.start_run(nil, {stake = 1, seed = os.getenv('BPM_HL_SEED') or 'BPMTEST1'})
select_blind()
wait_until(function() return #G.hand.cards > 0 and input_ready() end, 20, 'cards in hand')
for i = 1, 30 do
    local card = create_card('Joker', G.jokers, nil, nil, nil, nil, G.P_CENTER_POOLS.Joker[i].key)
    card:set_edition({negative = true}, true, true)
    card:add_to_deck()
    G.jokers:emplace(card)
end
wait(2)
wait_until(input_ready, 40, 'input')

step('zoom', function()
    local zoom = find({button = 'cartomancer_zoom_jokers'})
    local _, top, _, h = rect(zoom)
    check(h >= FINGER * 0.8, ('Zoom is %.0f pixels high'):format(h))
    tap_node(zoom)
    wait(1)
    check(G.jokers.cart_jokers_expanded, 'zoomed')
    check(math.abs(select(2, rect(find({button = 'cartomancer_zoom_jokers'}))) - top) < 6, 'Zoom stayed where it was')
    local x, y, w, bar_h = rect(G.jokers.children.cartomancer_controls:get_UIE_by_ID('joker_slider').parent)
    local function at(part) return x + w * part, y + bar_h / 2, 0, 0, 1 end
    love.event.push('touchpressed', 7, at(0.05))
    frames(4)
    for i = 1, 12 do love.event.push('touchmoved', 7, at(0.05 + 0.55 * i / 12)) frames(2) end
    love.event.push('touchreleased', 7, at(0.6))
    wait(1)
    check(math.abs(G.jokers.cart_zoom_slider - 60) < 8, 'the slider follows the finger: ' .. G.jokers.cart_zoom_slider)
    local middle
    for _, card in ipairs(G.jokers.cards) do
        local part = (card.VT.x + card.VT.w / 2) / G.ROOM.T.w
        if part > 0.35 and part < 0.6 then middle = card end
    end
    tap_node(middle)
    wait(1)
    check(middle.highlighted, 'a joker is picked while zoomed')
    screen_check('zoomed')
    tap_node(middle)
    wait(0.5)
    tap_node(find({button = 'cartomancer_zoom_jokers'}))
    wait(1)
    check(not G.jokers.cart_jokers_expanded, 'and back')
end)

step('deck', function()
    G.FUNCS.deck_info()
    page('deck')
    if G.F_PORTRAIT then
        local widest = 0
        for _, area in ipairs(G.I.CARDAREA) do if area.config.view_deck then widest = math.max(widest, area.T.w) end end
        check(widest > 0.8 * G.ROOM.T.w, ('the cards take the width: %.1f of %.1f'):format(widest, G.ROOM.T.w))
    end
    G.FUNCS.exit_overlay_menu()
    settle_ui()
end)

step('sorting and score', function()
    Cartomancer.SETTINGS.improved_hand_sorting = true
    for layout = 1, G.F_PORTRAIT and 3 or 1 do
        for _, actions in ipairs(G.F_PORTRAIT and {1, 3} or {1}) do
            local tag = ('layout %d, actions %d: '):format(layout, actions)
            if G.F_PORTRAIT then G.FUNCS.change_portrait_layout({to_key = layout}) end
            G.FUNCS.change_portrait_hand_actions({to_key = actions})
            wait(1.5)
            wait_until(input_ready, 20, 'input')
            for _, want in ipairs({false, true}) do
                tap_node(find({button = 'toggle_button'}))
                wait(0.6)
                check(G.hand.cart_sorting == want, tag .. 'the switch turns sorting ' .. (want and 'on' or 'off'))
            end
            local row = G.HUD:get_UIE_by_ID('row_dollars_chips')
            local x, y, w, h = rect(row)
            love.event.push('touchpressed', 9, x + w / 2, y + h / 2, 0, 0, 1)
            frames(25)
            check(row.children.h_popup, tag .. 'a touch of the score shows the best hand')
            screen_check(('score_%d_%d'):format(layout, actions))
            love.event.push('touchreleased', 9, x + w / 2, y + h / 2, 0, 0, 1)
            wait(0.6)
        end
    end
end)
clean_check({'small'})
