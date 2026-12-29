-- Every setting, pressed with a finger on its page, against what it changes in the game: the
-- places, sizes, pictures, speed and sound, not only the value it stores. In a run, then the
-- saved file. Readabletro has a scenario of its own (readable.lua), and so has a turn of the
-- screen. Run with --gamespeed 1, which leaves the game's speed to the setting.
wait_title()
unlock_all()
if not G.F_PORTRAIT then
    log('the settings are looked at upright')
    done()
end

local S = G.SETTINGS
local pulses = {}
love.system.vibrate = function(seconds)
    pulses[#pulses + 1] = seconds
end

---------------------------------------------------------------- the pages
local TAB = { game = 1, graphics = 2, audio = 3, accessibility = 4 }

-- The menu stands still. What lies under it does not move until the menu is gone.
local function settle()
    wait_until(function()
        local menu = G.OVERLAY_MENU
        return menu and menu.VT and math.abs(menu.VT.y - menu.T.y) < 0.01 and input_ready()
    end, 10, 'the menu to stand still')
    frames(4)
end

local function open(tab)
    G.FUNCS.settings()
    settle()
    if tab ~= 'game' then
        local _, tabs = find({ button = 'change_tab' })
        tap_node(tabs[TAB[tab]])
        settle()
    end
end

local function close()
    G.FUNCS.exit_overlay_menu()
    wait_until(function()
        return not G.OVERLAY_MENU and input_ready()
    end, 10, 'the menu closed')
    wait(0.6)
end

-- The first element of the page that says yes to a question about its config.
local function control(asks)
    local hit
    local function walk(node)
        if hit then
            return
        end
        if node.config and asks(node.config, node) then
            hit = node
        end
        for _, child in pairs(node.children or {}) do
            walk(child)
        end
        if node.config and node.config.object and node.config.object.UIRoot then
            walk(node.config.object.UIRoot)
        end
    end
    walk(G.OVERLAY_MENU.UIRoot)
    return hit
end

-- Presses the arrow of a list until it says option number to.
local function choose(callback, to)
    for _ = 1, 8 do
        local arrow = control(function(c)
            return c.button == 'option_cycle' and c.ref_value == 'r' and c.ref_table.opt_callback == callback
        end)
        check(arrow ~= nil, callback .. ' is on the page')
        if not arrow or arrow.config.ref_table.current_option == to then
            return
        end
        local ok, where = on_screen(arrow)
        check(ok, callback .. "'s arrow is on the screen " .. where)
        tap_node(arrow)
        wait(0.3)
        settle()
    end
end

local function toggle(name)
    local box = control(function(c)
        return c.button == 'toggle_button' and c.ref_table.ref_value == name
    end)
    check(box ~= nil, name .. ' is on the page')
    if box then
        tap_node(box)
        wait(0.3)
        settle()
    end
end

local function slide(name, to)
    local bar = control(function(c, node)
        local fill = c.func == 'slider' and node.children[1]
        return fill and fill.config.ref_table.ref_value == name
    end)
    check(bar ~= nil, name .. ' is on the page')
    if not bar then
        return
    end
    local args = bar.children[1].config.ref_table
    local x, y, w, h = rect(bar)
    local function at(value)
        return x + w * (value - args.min) / (args.max - args.min)
    end
    -- To an end of the bar the finger goes past it.
    local past = to == args.min and -20 or to == args.max and 20 or 0
    swipe(math.min(math.max(at(args.ref_table[name]), x + 4), x + w - 4), y + h / 2, at(to) + past, y + h / 2, 0.4)
    wait(0.5)
    settle()
    local now = args.ref_table[name]
    check(math.abs(now - to) <= 0.06 * (args.max - args.min), name .. ' follows the finger to ' .. to .. ': ' .. now)
end

local function with(tab, work)
    open(tab)
    work()
    close()
end

---------------------------------------------------------------- what can be measured
local function near(a, b, part)
    return math.abs(a - b) <= (part or 0.02) * math.max(math.abs(a), math.abs(b), 0.01)
end

local function node_of(id)
    return find({ id = id })
end

local function speed()
    local total, real = G.TIMERS.TOTAL, G.TIMERS.REAL
    wait_real(1.5)
    return (G.TIMERS.TOTAL - total) / (G.TIMERS.REAL - real)
end

-- The screen as the player sees it, in every fourth pixel.
local function picture()
    local out
    love.graphics.captureScreenshot(function(img)
        local w, h = img:getDimensions()
        out = {}
        for y = 0, h - 1, 4 do
            for x = 0, w - 1, 4 do
                local r, g, b = img:getPixel(x, y)
                out[#out + 1] = r + g + b
            end
        end
    end)
    wait_until(function()
        return out
    end, 10, 'a picture')
    return out
end
local function apart(a, b)
    local sum = 0
    for i = 1, #a do
        sum = sum + math.abs(a[i] - b[i])
    end
    return sum / #a
end

local function popup(card)
    tap_node(card)
    wait_real(0.5)
    frames(6)
    local box = card.children.h_popup
    local seen = box and { w = box.T.w, h = box.T.h }
    -- Dragging alone hides the buttons by not drawing them.
    local button = card.children.use_button
    local sell = button and rawget(button, 'draw') == button.portrait_draw
    if card.highlighted then
        tap_node(card)
        wait_real(0.5)
    end
    return seen, sell
end

local function strips_while_dragged(card)
    local x, y, w, h = rect(card)
    x, y = x + w / 2, y + h / 2
    love.event.push('touchpressed', 77, x, y, 0, 0, 1)
    wait_real(0.12)
    for i = 1, 10 do
        love.event.push('touchmoved', 77, x + 6 * i, y + 6 * i, 6, 6, 1)
        frames(2)
    end
    wait_real(0.3)
    local count = 0
    for _, box in pairs(G.I.ALERT) do
        if box.portrait_strip and not box.REMOVED then
            count = count + 1
        end
    end
    -- Back where it was taken from.
    love.event.push('touchmoved', 77, x, y, -60, -60, 1)
    frames(4)
    love.event.push('touchreleased', 77, x, y, 0, 0, 1)
    wait(1.2)
    return count
end

---------------------------------------------------------------- a table to look at
G.FUNCS.start_run(nil, { stake = 1, seed = 'BPMTEST1' })
select_blind()
wait_until(function()
    return #G.hand.cards > 0 and input_ready()
end, 20, 'cards in hand')
for _, key in ipairs({ 'j_joker', 'j_banner', 'j_blueprint' }) do
    local card = create_card('Joker', G.jokers, nil, nil, nil, nil, key)
    card:add_to_deck()
    G.jokers:emplace(card)
end
local tarot = create_card('Tarot', G.consumeables, nil, nil, nil, nil, 'c_fool')
tarot:add_to_deck()
G.consumeables:emplace(tarot)
add_tag(Tag('tag_uncommon'))
add_tag(Tag('tag_investment'))
wait(2)
local joker = G.jokers.cards[1]

---------------------------------------------------------------- Game
step('speed', function()
    for option, wanted in ipairs({ 0.5, 1, 2, 4 }) do
        with('game', function()
            choose('change_gamespeed', option)
        end)
        local now = speed()
        check(near(now, wanted, 0.1), string.format('speed %s runs the game %.2f times as fast', wanted, now))
    end
end)

step('layout', function()
    local seen = {}
    for option, layout in ipairs(PORTRAIT_LAYOUTS) do
        with('game', function()
            choose('change_portrait_layout', option)
        end)
        local play = node_of('play_button')
        local x, y, w, h = rect(play)
        local now = string.format('%.0f,%.0f %.0fx%.0f, panel %.1f', x, y, w, h, G.HUD.T.h)
        check(portrait_layout() == layout and not seen[now], layout .. ' puts Play and the panel its own way: ' .. now)
        seen[now] = true
        screen_check('layout_' .. layout)
    end
    with('game', function()
        choose('change_portrait_layout', 1)
    end)
end)

local function order(a, b)
    return node_of(a).T.x < node_of(b).T.x
end
for option, layout in ipairs(PORTRAIT_LAYOUTS) do
    step('sides ' .. layout, function()
        with('game', function()
            choose('change_portrait_layout', option)
            choose('change_play_main_hand', 1)
        end)
        local deck, tag = G.deck.T.x, G.HUD_tags[1].T.x
        local left_play = order('play_button', 'discard_button')
        check(G.consumeables.T.x < deck, layout .. ', left hand: consumables on the left, the deck on the right')
        with('game', function()
            choose('change_play_main_hand', 2)
        end)
        check(G.consumeables.T.x > G.deck.T.x, layout .. ', right hand: the other way round')
        check(G.HUD_tags[1].T.x > tag + 2, layout .. ', right hand: the tags on the other side')
        for _, box in ipairs(G.HUD_tags) do
            local ok, where = on_screen(box)
            check(ok, layout .. ': a tag on the screen ' .. where)
        end
        if layout == 'one_thumb' then
            check(left_play and not order('play_button', 'discard_button'), layout .. ': Play goes under the thumb')
            return
        end
        with('game', function()
            choose('change_play_discard_position', 1)
        end)
        local first = order('play_button', 'discard_button')
        with('game', function()
            choose('change_play_discard_position', 2)
        end)
        check(first ~= order('play_button', 'discard_button'), layout .. ': Play and Discard change places')
        with('game', function()
            choose('change_play_discard_position', 1)
        end)
        check(first == order('play_button', 'discard_button'), layout .. ': and back')
    end)
end

step('run info', function()
    with('game', function()
        choose('change_portrait_layout', 1)
    end)
    for option = 1, 6 do
        with('game', function()
            choose('change_runinfo_options_position', option)
        end)
        local info, options = find({ button = 'run_info' }), find({ button = 'options' })
        local middle = (math.min(info.T.x, options.T.x) + math.max(info.T.x + info.T.w, options.T.x + options.T.w)) / 2 - G.ROOM.T.w / 2
        local side = option <= 2 and 'middle' or option <= 4 and 'left' or 'right'
        local there = side == 'middle' and math.abs(middle) < 0.1 or side == 'left' and middle < -0.5 or side == 'right' and middle > 0.5
        check(there, string.format('option %d: the buttons are in the %s (%.2f off the middle)', option, side, middle))
        check((info.T.x < options.T.x) == (option % 2 == 1), 'option ' .. option .. ': in the order it says')
        screen_check('run_info_' .. option)
    end
    with('game', function()
        choose('change_runinfo_options_position', 1)
    end)
end)

step('buy, use, sell', function()
    for option, name in ipairs({ 'both', 'buttons', 'dragging' }) do
        with('game', function()
            choose('change_portrait_card_actions', option)
        end)
        local _, sell = popup(joker)
        local strips = strips_while_dragged(joker)
        check(not sell == (name == 'dragging'), name .. ': Sell under a raised joker: ' .. tostring(sell))
        check((strips > 0) == (name ~= 'buttons'), name .. ': strips while a joker is dragged: ' .. strips)
    end
    with('game', function()
        choose('change_portrait_card_actions', 1)
    end)
end)

step('swipe only', function()
    for option, layout in ipairs(PORTRAIT_LAYOUTS) do
        with('game', function()
            choose('change_portrait_layout', option)
        end)
        local hand_y = G.hand.T.y
        with('game', function()
            choose('change_portrait_hand_actions', 3)
        end)
        check(not node_of('play_button') and not node_of('discard_button'), layout .. ': no Play and Discard')
        check(G.hand.T.y > hand_y + 0.3, string.format('%s: the hand takes their place (%.1f to %.1f)', layout, hand_y, G.hand.T.y))
        screen_check('swipe_' .. layout)
        with('game', function()
            choose('change_portrait_hand_actions', 1)
        end)
        check(node_of('play_button') and near(G.hand.T.y, hand_y), layout .. ': and back')
    end
    with('game', function()
        choose('change_portrait_layout', 1)
    end)
end)

step('descriptions on a tap', function()
    check(popup(joker) ~= nil, 'on: a tap opens the description')
    with('game', function()
        toggle('tap_descriptions')
    end)
    check(popup(joker) == nil, 'off: it does not')
    with('game', function()
        toggle('tap_descriptions')
    end)
    check(popup(joker) ~= nil, 'on again: it does')
end)

step('haptics', function()
    if love.system.getOS() ~= 'Android' then
        return
    end
    local last = 0
    for _, option in ipairs({ 2, 3, 4, 1 }) do
        with('game', function()
            choose('change_haptic_level', option)
        end)
        wait(1)
        pulses = {}
        play_sound('tarot1')
        frames(3)
        local now = pulses[1]
        if option == 1 then
            check(now == nil, 'Off: no pulse')
        else
            check(now and now > last, HAPTIC_OPTIONS[option] .. ': a longer pulse: ' .. tostring(now))
            last = now or last
        end
    end
    with('game', function()
        choose('change_haptic_level', 3)
    end)
end)

step('screenshake', function()
    local last = -1
    for _, to in ipairs({ 0, 50, 100 }) do
        with('game', function()
            slide('screenshake', to)
        end)
        local farthest = 0
        G.ROOM.jiggle = 6
        for _ = 1, 15 do
            frames(1)
            farthest = math.max(farthest, math.abs(G.ROOM.T.r))
        end
        check(farthest > last and (to > 0 or farthest == 0), string.format('at %d the table shakes by %.4f', to, farthest))
        last = farthest
    end
    with('game', function()
        slide('screenshake', 50)
    end)
end)

step('stickers', function()
    local gold, drawn = G.shared_stickers.Gold, 0
    gold.draw_shader = function(self, ...)
        drawn = drawn + 1
        return Sprite.draw_shader(self, ...)
    end
    joker.sticker_run = 'Gold'
    frames(5)
    check(drawn == 0, 'off: no stake stickers on jokers')
    with('game', function()
        toggle('run_stake_stickers')
    end)
    drawn = 0
    frames(5)
    check(drawn > 0, 'on: they are drawn')
    with('game', function()
        toggle('run_stake_stickers')
    end)
    gold.draw_shader, joker.sticker_run = nil, 'NONE'
end)

---------------------------------------------------------------- Accessibility: motion first, so
-- the pictures after it do not differ by themselves
step('reduced motion', function()
    local function moves()
        local card, low, high = G.hand.cards[1], math.huge, -math.huge
        for _ = 1, 40 do
            frames(2)
            low, high = math.min(low, card.T.y), math.max(high, card.T.y)
        end
        return high - low
    end
    local before = moves()
    with('accessibility', function()
        toggle('reduced_motion')
    end)
    check(before > 0.01 and moves() < 0.001, string.format('cards stand still (they moved by %.3f)', before))
end)

local function still()
    wait(1.5)
    return picture()
end

step('CRT', function()
    with('graphics', function()
        slide('crt', 0)
    end)
    local none = still()
    local noise = apart(none, still())
    local last = noise
    for _, to in ipairs({ 50, 100 }) do
        with('graphics', function()
            slide('crt', to)
        end)
        local now = apart(none, still())
        check(now > last + 0.02, string.format('CRT %d changes the picture by %.3f (%.3f by itself)', to, now, noise))
        last = now
    end
    local plain = still()
    with('graphics', function()
        choose('change_crt_bloom', S.GRAPHICS.bloom == 1 and 2 or 1)
    end)
    local bloom = apart(plain, still())
    check(bloom > noise * 1.5 + 0.005, string.format('bloom changes it by %.3f', bloom))
    with('graphics', function()
        slide('crt', 0)
    end)
end)

step('shadows', function()
    local shadows, count = {}, 0
    local draw_shader = Sprite.draw_shader
    Sprite.draw_shader = function(self, shader, height, ...)
        if height then
            count = count + 1
        end
        return draw_shader(self, shader, height, ...)
    end
    for _, option in ipairs({ 2, 1 }) do
        with('graphics', function()
            choose('change_shadows', option)
        end)
        count = 0
        frames(5)
        shadows[option] = count / 5
    end
    Sprite.draw_shader = draw_shader
    -- The blind's chip and the tags keep theirs, as on a computer.
    check(shadows[1] >= shadows[2] + #G.hand.cards, string.format('off: %d shadows drawn, on: %d', shadows[2], shadows[1]))
end)

step('pixel smoothing', function()
    local seen = {}
    for _, option in ipairs({ 1, 2 }) do
        with('graphics', function()
            choose('change_pixel_smoothing', option)
        end)
        local image = joker.children.center.atlas.image
        seen[option] = image:getPixelDimensions()
        check(image == G.ASSET_ATLAS[joker.children.center.atlas.name].image, "a joker on the table has the new sheet's picture")
    end
    check(seen[2] == 2 * seen[1], string.format('the smooth sheet is twice as fine: %d and %d', seen[1], seen[2]))
end)

step('frame rate', function()
    for option, cap in ipairs(PORTRAIT_FPS_CAPS) do
        with('graphics', function()
            choose('change_portrait_fps', option)
        end)
        check(G.FPS_CAP and (not cap or G.FPS_CAP == cap), PORTRAIT_FPS_NAMES[option] .. ': the loop waits for ' .. tostring(G.FPS_CAP) .. ' a second')
    end
    with('graphics', function()
        choose('change_portrait_fps', 1)
    end)
end)

---------------------------------------------------------------- Audio: as loud as the engine is told
step('volume', function()
    local channel, heard = G.SOUND_MANAGER.channel, nil
    G.SOUND_MANAGER.channel = {
        push = function(_, message)
            if message.sound_settings then
                heard = { message.sound_settings.volume, message.sound_settings.music_volume, message.sound_settings.game_sounds_volume }
            end
            return channel:push(message)
        end,
    }
    for index, name in ipairs({ 'volume', 'music_volume', 'game_sounds_volume' }) do
        for _, to in ipairs({ 80, 20 }) do
            with('audio', function()
                slide(name, to)
            end)
            heard = nil
            play_sound('tarot1')
            frames(5)
            check(heard and near(heard[index], S.SOUND[name]) and near(heard[index], to, 0.3), string.format('%s at %d reaches the sounds: %s', name, to, heard and heard[index]))
        end
        with('audio', function()
            slide(name, 60)
        end)
    end
    G.SOUND_MANAGER.channel = channel
end)

---------------------------------------------------------------- Accessibility
local function page()
    local box = G.OVERLAY_MENU:get_UIE_by_ID('overlay_menu_back_button')
    return box.T.h
end
step('sizes', function()
    local first = {}
    for name, size in pairs(portrait_sizes()) do
        first[name] = size
    end
    local function all(to)
        with('accessibility', function()
            for _, name in ipairs({ 'menus', 'texts', 'buttons', 'table' }) do
                slide(name, to or first[name])
            end
        end)
    end
    local function measured()
        local text = popup(joker)
        return { descriptions = text.w * text.h, buttons = node_of('play_button').T.h, table = G.HUD.T.h }
    end
    local usual = measured()
    all(100)
    local small = measured()
    with('accessibility', function()
        local before = page()
        slide('menus', 130)
        check(page() > before * 1.1, string.format('menus at 130: the Back button %.2f to %.2f at once', before, page()))
    end)
    all(150)
    local large = measured()
    for name, size in pairs(small) do
        check(large[name] > size * 1.15, string.format('%s at 150: %.2f to %.2f', name, size, large[name]))
    end
    screen_check('sizes_150')
    all()
    for name, size in pairs(measured()) do
        check(near(size, usual[name]), name .. ': back where it was')
    end
end)

step('high contrast', function()
    local function faces()
        local out = {}
        for _, card in ipairs(G.hand.cards) do
            local front = card.children.front
            out[#out + 1] = front.atlas.name .. ':' .. tostring(front.atlas.image)
        end
        return table.concat(out, ' ')
    end
    local club = { unpack(G.C.SUITS.Clubs) }
    local before = faces()
    with('accessibility', function()
        toggle('colourblind_option')
    end)
    check(faces() ~= before, 'the cards in the hand are drawn from the other sheet')
    check(G.C.SUITS.Clubs[1] ~= club[1] or G.C.SUITS.Clubs[2] ~= club[2] or G.C.SUITS.Clubs[3] ~= club[3], "and the suits' names have its colours")
    screen_check('high_contrast')
    with('accessibility', function()
        toggle('colourblind_option')
    end)
    check(faces() == before and near(G.C.SUITS.Clubs[1], club[1]), 'and back')
end)

---------------------------------------------------------------- the next start of the game
step('saved', function()
    with('game', function()
        choose('change_gamespeed', 3)
        choose('change_portrait_layout', 3)
        choose('change_play_main_hand', 1)
        toggle('tap_descriptions')
    end)
    with('accessibility', function()
        slide('table', 120)
    end)
    G.FILE_HANDLER.force = true
    wait_real(2)
    local saved = STR_UNPACK(get_compressed('settings.jkr'))
    for _, name in ipairs({ 'GAMESPEED', 'portrait_layout', 'play_main_hand', 'tap_descriptions', 'reduced_motion' }) do
        check(saved[name] == S[name], name .. ' is in the saved file: ' .. tostring(saved[name]))
    end
    check(near(saved.portrait_sizes.upright.table, portrait_sizes().table), 'and the sizes')
end)
done()
