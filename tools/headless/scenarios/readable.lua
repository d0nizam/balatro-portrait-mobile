-- Readabletro switched on and off in Settings > Accessibility, on the title and in a run:
-- its font, its pictures (which mods can draw over) and the game's own after it. Then the
-- font of Bulgarian, which a mod brings with the game's font for Russian.
wait_title()
unlock_all()
G.SETTINGS.portrait_layout = tonumber(os.getenv('BPM_HL_LAYOUT') or 2)
local function font_line()
    return G.LANGUAGES['en-us'].font.FONT:getHeight()
end
-- What a sheet looks like, in one number.
local function sheet(atlas)
    local image = atlas.image
    local w, h = image:getPixelDimensions()
    local canvas = love.graphics.newCanvas(w, h, { dpiscale = 1 })
    love.graphics.push('all')
    love.graphics.reset()
    love.graphics.setCanvas(canvas)
    love.graphics.draw(image, 0, 0, 0, w / image:getWidth(), h / image:getHeight())
    love.graphics.pop()
    local sum = love.data.hash('md5', canvas:newImageData():getString())
    canvas:release()
    return sum
end
local function sheets()
    local out = {}
    for _, name in ipairs({ 'Joker', 'Tarot', 'Voucher', 'Booster', 'centers', 'cards_1', 'tags', 'chips' }) do
        out[name] = sheet(G.ASSET_ATLAS[name])
    end
    out.blind_chips = sheet(G.ANIMATION_ATLAS.blind_chips)
    return out
end
local function check_sheets(before, same, when)
    for name, now in pairs(sheets()) do
        check((now == before[name]) == same, name .. (same and ' is as before ' or ' is another one ') .. when)
    end
    local old = 0
    for _, sprite in pairs(G.I.SPRITE) do
        local atlases = sprite:is(AnimatedSprite) and G.ANIMATION_ATLAS or G.ASSET_ATLAS
        local atlas = atlases[sprite.atlas.name]
        if atlas and atlas.image ~= sprite.atlas.image then
            old = old + 1
        end
    end
    check(old == 0, 'no picture on the screen is from an old sheet ' .. when .. ': ' .. old)
    check(not SMODS or G.ASSET_ATLAS.mod_tags ~= nil, "mods' sheets are there " .. when)
end
check(love.filesystem.getInfo('portrait_readable.zip') ~= nil, 'the zip is there')
check(not G.SETTINGS.readabletro, 'off to start with')
local pixel, pictures = font_line(), sheets()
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
check_sheets(pictures, false, 'with Readabletro')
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
check_sheets(pictures, true, 'after it')
G.FUNCS.exit_overlay_menu()
settle_ui()
wait(1)
screen_check('hand_pixel')
tap_node(G.jokers.cards[1])
wait(2)
screen_check('joker_pixel')
tap_node(G.jokers.cards[1])
wait(0.5)

local russian = G.LANGUAGES.ru
local function width()
    return russian.font.FONT:getWidth('Каменни карти')
end
local function switch(on)
    G.SETTINGS.readabletro = on
    G.FUNCS.portrait_readable_changed(on)
    wait(1)
end
local noto = width()
G.LANG = russian
switch(true)
check(width() == noto, 'Russian keeps its font')
switch(false)
G.LANG = setmetatable({ key = 'bg' }, { __index = russian })
switch(true)
check(width() < noto, 'Bulgarian has a smooth one: ' .. noto .. ' -> ' .. width())
check(russian.font.FONT:hasGlyphs('„Ъгъл“ №'), 'with every sign')
screen_check('bulgarian_clear')
switch(false)
check(width() == noto, 'and the old one after it')
done()
