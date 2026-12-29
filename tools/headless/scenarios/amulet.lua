-- Amulet on the phone (run with --mods smods-...,amulet): the page it shows while it counts is in the
-- middle and a tap on Abort ends the count, and a huge ante leaves its tile's words as they are.
-- Without it: nothing to check.
wait_title(120)
if not (Talisman and Talisman.coroutine) then log('Amulet is not loaded: nothing to check') return end

G.FUNCS.start_run(nil, {stake = 1, seed = os.getenv('BPM_HL_SEED') or 'BPMTEST1'})
select_blind()
wait_until(function() return #G.hand.cards > 0 and input_ready() end, 20, 'cards in hand')
for _, key in ipairs({'j_blueprint', 'j_brainstorm', 'j_hanging_chad', 'j_joker'}) do add_joker(key) end
wait(1)

step('counting', function()
    -- No time passes within a frame here: it stops to draw after every joker.
    Talisman.coroutine.frametime, Talisman.coroutine.framecalc = -1, 1
    G.GAME.LAST_CALCS, G.GAME.LAST_CALC_TIME = 12345, 4.2
    for i = 1, 5 do tap_node(G.hand.cards[i]) wait(0.2) end
    G.FUNCS.play_cards_from_highlighted()
    wait_until(function() return Talisman.scoring_coroutine and G.OVERLAY_MENU end, 60, 'counting')
    frames(30)
    shot('counting')
    text_audit('counting')
    local abort = find({button = 'tal_abort'})
    local x, y, w, h = rect(abort)
    local width = love.graphics.getWidth()
    check(math.abs(x + w / 2 - width / 2) < 0.02 * width, ('Abort is in the middle: %.0f of %.0f'):format(x + w / 2, width))
    love.event.push('touchpressed', 5, x + w / 2, y + h / 2, 0, 0, 1)
    frames(5)
    love.event.push('touchreleased', 5, x + w / 2, y + h / 2, 0, 0, 1)
    frames(5)
    check(not Talisman.scoring_coroutine, 'Abort ends the count')
end)
wait_until(function() return G.STATE == G.STATES.SELECTING_HAND and input_ready() end, 60, 'the next hand')

step('a huge ante', function()
    if not G.F_PORTRAIT then return end
    local label
    local function walk(node)
        if node.config.text == localize('k_ante') then label = node end
        for _, child in ipairs(node.children) do walk(child) end
    end
    walk(G.HUD:get_UIE_by_ID('hud_ante'))
    local before = label.T.h
    G.GAME.round_resets.ante_disp = number_format(1e9, Talisman.ante_switch_point)
    G.GAME.round_resets.ante = 1e9
    G.HUD:recalculate()
    wait(1)
    check(math.abs(label.T.h - before) < 0.01, ('its label keeps its size: %.2f, %.2f'):format(before, label.T.h))
    screen_check('huge_ante')
end)
clean_check({'small'})
