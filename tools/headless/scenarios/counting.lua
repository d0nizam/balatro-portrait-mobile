-- While a hand is counted no pop-up (+7, +10 Mult, X1.25) stands on a card, in all three layouts.
-- After it every row is back exactly where it was.
wait_title()
unlock_all()

local function overlap(a, b)
    local w = math.min(a.x + a.w, b.x + b.w) - math.max(a.x, b.x)
    local h = math.min(a.y + a.h, b.y + b.h) - math.max(a.y, b.y)
    return math.max(0, w) * math.max(0, h)
end

local function rows()
    local at = {}
    for _, name in ipairs({'jokers', 'play', 'hand', 'consumeables', 'deck'}) do
        at[#at + 1] = ('%s %.2f'):format(name, G[name].T.y)
    end
    return table.concat(at, ', ')
end

local function ready() return G.STATE == G.STATES.SELECTING_HAND and #G.hand.cards > 0 and not G.CONTROLLER.locked end

for layout, name in ipairs(PORTRAIT_LAYOUT_NAMES) do
    G.SETTINGS.portrait_layout = layout
    G.FUNCS.start_run(nil, {stake = 1, seed = 'COUNTING'})
    wait_state('BLIND_SELECT', 40)
    for _, key in ipairs({'j_smiley', 'j_gros_michel', 'j_ice_cream', 'j_popcorn', 'j_blueprint', 'j_photograph'}) do
        local card = create_card('Joker', G.jokers, nil, nil, nil, nil, key)
        card:add_to_deck()
        G.jokers:emplace(card)
    end
    select_blind()
    wait_until(ready, 20, 'cards in hand')
    wait(1.5)
    G.GAME.blind.chips = 1e9
    local before = rows()
    for _, card in ipairs(best_hand()) do G.hand:add_to_highlighted(card, true) end
    wait(0.5)
    G.FUNCS.play_cards_from_highlighted()
    wait_until(function() return G.STATE == G.STATES.HAND_PLAYED end, 20, 'a hand played')

    local seen, count, worst = {}, 0, 0
    wait_until(function()
        for _, box in pairs(G.I.UIBOX) do
            local card = box.attention_text and box.config.major
            if card and (card.area == G.play or card.area == G.jokers) and not seen[box] and box.UIRoot and box.VT.w > 0.5 then
                seen[box], count = true, count + 1
                local on = 0
                for _, area in ipairs({G.play, G.jokers}) do
                    for _, under in ipairs(area.cards) do on = on + overlap(box.T, under.T) end
                end
                worst = math.max(worst, on / (box.T.w * box.T.h))
                if os.getenv('BPM_HL_SHOTS') and count == 3 then shot('counting_' .. name) end
            end
        end
        return G.STATE ~= G.STATES.HAND_PLAYED
    end, 60, 'the hand counted')
    check(count > 5 and worst < 0.1, ('%s: %d pop-ups, at most %.0f%% of one on a card'):format(name, count, 100 * worst))

    wait_until(ready, 30, 'the next hand')
    wait(1.5)
    local after = rows()
    check(after == before, name .. ': the rows are back' .. (after == before and '' or ' at ' .. after .. ', not ' .. before))
    G.FUNCS.go_to_menu()
    wait_title()
end
done()
