-- The Continue page: its deck comes up with the page, not ahead of it, and what is saved is written
-- as large as its place allows.
wait_title()
unlock_all()
G.FUNCS.start_run(nil, { stake = 1, seed = 'BPMTEST1' })
select_blind()
wait(2)
G.GAME.round, G.GAME.dollars = 21, 1234
G.GAME.round_scores.hand.amt = 123456789012
save_run()
G.FILE_HANDLER.force = true
wait(2)
G.FUNCS.go_to_menu()
wait_title()
wait(1)
G.SAVED_GAME = nil

-- How far the deck is from its place on the page, frame by frame.
local function opening()
    local worst, seen = 0, 0
    G.FUNCS.setup_run({ config = {} })
    for _ = 1, 40 do
        frames(1)
        local card = G.sticker_card
        local area = card and card.area
        if area and area.role.major then
            seen = seen + 1
            worst = math.max(worst, math.abs((card.VT.y - area.VT.y) - (card.T.y - area.T.y)), math.abs((card.VT.x - area.VT.x) - (card.T.x - area.T.x)))
        end
    end
    return worst, seen
end
for _, page in ipairs({ 'Continue', 'New Run' }) do
    local worst, seen = opening()
    check(seen > 20 and worst < 0.2, ('%s: the deck comes with its page (%.2f)'):format(page, worst))
    settle_ui()
    screen_check(page)
    if page == 'Continue' then
        local smallest
        for _, text in ipairs({ localize('k_round'), localize('k_ante'), localize('k_money') }) do
            local _, found = find({ text = text })
            for _, e in ipairs(found or {}) do
                local h = e.T.h * G.TILESCALE * G.TILESIZE / math.min(love.graphics.getDimensions())
                smallest = math.min(smallest or 1, h)
            end
        end
        check(smallest ~= nil, 'what is saved is on the page')
        log('height of its lines, of the short side of the screen:', smallest)
        G.FUNCS.exit_overlay_menu()
        settle_ui()
        G.SAVED_GAME = nil
        G.FILE_HANDLER.run = nil
        love.filesystem.remove(G.SETTINGS.profile .. '/save.jkr')
    end
end
small_text_check()
done()
