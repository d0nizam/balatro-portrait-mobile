-- Android's Back does what Escape does on a computer: Options in a run and on the title,
-- out of a menu, but not out of Game Over. With Steamodded (--mods smods-26,<a mod>) it also
-- leaves a mod's page the way Steamodded expects, or the Collection shows that mod only.

wait_title(120)
wait(1)

local function press() key('escape') wait(1) end

step('title', function()
    press()
    check(G.OVERLAY_MENU ~= nil, 'Back opens Options on the title')
    press()
    check(not G.OVERLAY_MENU, 'and closes them')
end)

if SMODS and SMODS.mod_list[#SMODS.mod_list] then
    step('a page of a mod', function()
        G.FUNCS['openModUI_' .. SMODS.mod_list[#SMODS.mod_list].id]({config = {}})
        wait(1)
        press()
        check(not G.OVERLAY_MENU and G.ACTIVE_MOD_UI == nil, 'Back leaves the page, and Steamodded knows')
    end)
end

step('run', function()
    G.FUNCS.start_run(nil, {stake = 1, seed = 'BPMTEST1'})
    wait_state('BLIND_SELECT', 30)
    wait(1)
    select_blind()
    wait_state('SELECTING_HAND', 30)
    wait(2)
    press()
    check(G.OVERLAY_MENU ~= nil, 'Back opens Options in a run')
    press()
    check(not G.OVERLAY_MENU, 'and closes them')

    G.GAME.current_round.hands_left = 1
    tap_node(G.hand.cards[#G.hand.cards])
    wait(0.3)
    G.FUNCS.play_cards_from_highlighted()
    wait_state('GAME_OVER', 60)
    wait_until(function() return G.OVERLAY_MENU end, 30, 'Game Over')
    wait_real(3)
    press()
    check(G.OVERLAY_MENU ~= nil, 'Back does not close Game Over')
end)
