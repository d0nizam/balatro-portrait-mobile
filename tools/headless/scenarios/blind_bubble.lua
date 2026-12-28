-- A finger on a blind's chip opens its bubble, above the chip and all of it on the screen, in
-- each layout. With Steamodded the bubble has a row for its root, and hung under the screen.
wait_title()
unlock_all()
if not G.F_PORTRAIT then
    done()
end
for i, name in ipairs(PORTRAIT_LAYOUT_NAMES) do
    step(name, function()
        G.SETTINGS.portrait_layout = i
        G.FUNCS.start_run(nil, { stake = 1, seed = 'BPMTEST1' })
        wait_state('BLIND_SELECT', 60)
        wait_until(function()
            dismiss_popups()
            return find({ button = 'select_blind' })
        end, 30, 'blinds')
        wait(3)
        for _, kind in ipairs({ 'Small', 'Big', 'Boss' }) do
            local blind, chip = G.P_BLINDS[G.GAME.round_resets.blind_choices[kind]], nil
            for _, sprite in pairs(G.I.SPRITE) do
                if sprite.config and sprite.config.force_focus and sprite.config.blind == blind and not sprite.REMOVED then
                    chip = sprite
                end
            end
            chip:hover()
            wait(0.5)
            local bubble = chip.children.h_popup
            check(bubble ~= nil, kind .. ' has a bubble')
            local ok, where = on_screen(bubble.UIRoot)
            check(ok, kind .. "'s bubble is on the screen " .. where)
            check(bubble.UIRoot.T.y + bubble.UIRoot.T.h <= chip.T.y + 0.3, kind .. "'s bubble is above the chip")
            screen_check(PORTRAIT_LAYOUTS[i] .. '_' .. kind)
            chip:stop_hover()
        end
        G.FUNCS.go_to_menu()
        wait_title()
    end)
end
done()
