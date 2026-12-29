-- The game's tutorial, which a first run opens with (BPM_HL_TUTORIAL=1 keeps it), to its end:
-- every step of Jimbo's, with his bubble, the Skip beside him and what he points at. What a step
-- waits for (a hand, a discard, a card bought) is done for it.
wait_title(120)
G.FUNCS.start_run(nil, { stake = 1, seed = 'TUTORIAL' })
wait_state('BLIND_SELECT', 30)
wait(2)

local function box_of(m)
    local T = m.UIRoot and m.UIRoot.T or m.T
    return T and T.w > 0 and T
end
local function over(a, b)
    return a and b and math.min(a.x + a.w, b.x + b.w) - math.max(a.x, b.x) > 0.1 and math.min(a.y + a.h, b.y + b.h) - math.max(a.y, b.y) > 0.1
end
local function look(ot, name)
    local skip = find({ button = 'skip_tutorial_section' })
    if not skip then
        return check(false, name .. ': no Skip')
    end
    check_on_screen({ button = 'skip_tutorial_section' }, name .. ': Skip')
    local next_button = find({ button = 'tut_next' })
    check(not over(box_of(skip), next_button and box_of(next_button)), name .. ': Skip clear of Next')
    for _, at in ipairs(ot.highlights or {}) do
        if at ~= ot.Jimbo then
            check(not over(box_of(skip), box_of(at)), name .. ': Skip clear of what he points at')
        end
    end
    shot(name)
end

local function choose(cards)
    for _, card in ipairs(cards) do
        tap_node(card)
        wait(0.15)
    end
end
local waits_for = {
    select_blind = function()
        tap_ui({ button = 'select_blind' })
    end,
    run_info = function()
        tap_ui({ button = 'run_info' })
        settle_ui()
        back()
    end,
    play_cards_from_highlighted = function()
        choose(best_hand())
        tap_ui({ button = 'play_cards_from_highlighted' })
    end,
    discard_cards_from_highlighted = function()
        choose({ G.hand.cards[#G.hand.cards] })
        tap_ui({ button = 'discard_cards_from_highlighted' })
    end,
    buy_from_shop = function(ot)
        for _, card in ipairs(ot.highlights) do
            if card.area == G.shop_jokers then
                tap_node(card)
                wait(0.6)
                tap_ui({ button = 'buy_from_shop' })
                return
            end
        end
    end,
    use_card = function()
        choose({ G.hand.cards[1], G.hand.cards[2] })
        tap_node(G.consumeables.cards[1])
        wait(0.6)
        tap_ui({ button = 'use_card' })
    end,
    toggle_shop = function()
        tap_ui({ button = 'toggle_shop' })
    end,
}

local seen, steps = 0, {}
local deadline = love.timer.getTime() + 240
while love.timer.getTime() < deadline and not G.SETTINGS.tutorial_complete do
    local ot = G.OVERLAY_TUTORIAL
    local jimbo = ot and ot.Jimbo
    if ot and ot.step_complete and jimbo and not jimbo.talking and jimbo.children.speech_bubble and input_ready() then
        local step = tostring(G.SETTINGS.tutorial_progress.section) .. ' ' .. tostring(ot.step)
        if not steps[step] then
            steps[step], seen = true, seen + 1
            wait(0.6)
            look(ot, ('%02d_%s'):format(seen, step:gsub('%W', '_')))
        end
        local at = ot.step
        if ot.button_listen then
            log('step waits for', ot.button_listen)
            waits_for[ot.button_listen](ot)
        else
            tap_ui({ button = 'tut_next' })
        end
        wait_until(function()
            return ot.REMOVED or ot.step ~= at or not ot.step_complete
        end, 10, step .. ' to be done')
        wait(1)
    elseif not ot and G.STATE == G.STATES.SELECTING_HAND and G.STATE_COMPLETE and #G.hand.cards > 0 and input_ready() then
        wait(4)
        if not G.OVERLAY_TUTORIAL then
            waits_for.play_cards_from_highlighted()
        end
        wait(2)
    elseif not ot and find({ button = 'cash_out' }) then
        tap_ui({ button = 'cash_out' })
        wait(1)
    else
        dismiss_popups()
        wait(0.5)
    end
end
log('steps seen', seen)
check(G.SETTINGS.tutorial_complete == true, 'played to its end')
check(seen >= 27, 'every step of it was seen: ' .. seen)
clean_check({ 'small', 'offscreen' }) -- he and what he says lie over the table
done()
