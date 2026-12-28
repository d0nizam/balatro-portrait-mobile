-- Readabletro switched on and off in Settings > Accessibility, on the title and in a run.
wait_title()
unlock_all()
G.SETTINGS.portrait_layout = tonumber(os.getenv('BPM_HL_LAYOUT') or 2)
local function font_line()
    return G.LANGUAGES['en-us'].font.FONT:getHeight()
end
check(love.filesystem.getInfo('portrait_readable.zip') ~= nil, 'the zip is there')
check(not G.SETTINGS.readabletro, 'off to start with')
local pixel = font_line()
G.FUNCS.settings()
settle_ui()
local _, tabs = find({ button = 'change_tab' })
tap_node(tabs[4])
settle_ui()
screen_check('access_pixel')
local function toggle() -- the toggle whose ref_value is readabletro
    local hit
    local function walk(n)
        if
            n.config
            and n.config.ref_table
            and n.config.button == 'toggle_button'
            and n.config.ref_table.ref_value == 'readabletro'
        then
            hit = n
        end
        for _, c in pairs(n.children or {}) do
            walk(c)
        end
        if n.config and n.config.object and n.config.object.UIRoot then
            walk(n.config.object.UIRoot)
        end
    end
    walk(G.OVERLAY_MENU.UIRoot)
    return hit
end
check(toggle() ~= nil, 'the toggle is on the page')
tap_node(toggle())
wait(1)
settle_ui()
check(G.SETTINGS.readabletro == true, 'a tap turns it on')
check(font_line() ~= pixel, 'the font changed: ' .. pixel .. ' -> ' .. font_line())
screen_check('access_clear')
G.FUNCS.exit_overlay_menu()
settle_ui()
screen_check('title_clear')
G.FUNCS.start_run(nil, { stake = 1, seed = 'BPMTEST1' })
wait_state('BLIND_SELECT', 60)
wait_until(function()
    dismiss_popups()
    return find({ button = 'select_blind' })
end, 30, 'blinds')
wait(3)
screen_check('blind_clear')
select_blind()
wait_state('SELECTING_HAND', 40)
wait(1.5)
add_joker('j_blueprint')
add_joker('j_banner', 'foil')
wait(1)
tap_node(G.jokers.cards[1])
wait(2)
screen_check('joker_clear')
tap_node(G.jokers.cards[1])
wait(0.5)
G.FUNCS.settings()
settle_ui()
_, tabs = find({ button = 'change_tab' })
tap_node(tabs[4])
settle_ui()
tap_node(toggle())
wait(1)
settle_ui()
check(not G.SETTINGS.readabletro and font_line() == pixel, 'off again in a run, with the pixel font back')
G.FUNCS.exit_overlay_menu()
settle_ui()
wait(1)
screen_check('hand_pixel')
tap_node(G.jokers.cards[1])
wait(2)
screen_check('joker_pixel')
done()
