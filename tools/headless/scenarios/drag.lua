-- Buying, using and selling by dragging a card to a strip, with the finger, on the table, in
-- the shop and in a pack. BPM_HL_LAYOUT (1-3) and BPM_HL_ACTIONS (1 with the buttons, 3 without).
wait_title()
unlock_all()
G.SETTINGS.portrait_layout = tonumber(os.getenv('BPM_HL_LAYOUT') or 2)
G.SETTINGS.portrait_card_actions = tonumber(os.getenv('BPM_HL_ACTIONS') or 1)
G.FUNCS.start_run(nil, { stake = 1, seed = 'BPMTEST1' })
wait_state('BLIND_SELECT', 40)
wait_until(function()
    dismiss_popups()
    return find({ button = 'select_blind' })
end, 20, 'blinds')
wait(1)
select_blind()
wait_state('SELECTING_HAND', 30)
wait(1.5)
add_joker('j_blueprint')
add_joker('j_ride_the_bus')
add_joker('j_banner')
wait(1)
for _, k in ipairs({ 'c_pluto', 'c_hermit' }) do
    local c = create_card(k == 'c_pluto' and 'Planet' or 'Tarot', G.consumeables, nil, nil, nil, nil, k)
    c:add_to_deck()
    G.consumeables:emplace(c)
end
wait(1)
local id = 900
local function mid(node)
    local x, y, w, h = rect(node)
    return x + w / 2, y + h / 2
end
local function push(name, x, y, dx, dy)
    love.event.push(name, id, x, y, dx or 0, dy or 0, 1)
end
local function free()
    wait_until(function()
        return not G.CONTROLLER.locked and not G.CONTROLLER.interrupt.focus
    end, 10, 'unlocked')
    wait(2.5)
end
-- press, carry to (x, y) in steps, tell what lies there, let go
local function carry(card, tx, ty, name, stay)
    free()
    id = id + 1
    local x, y = mid(card)
    push('touchpressed', x, y)
    wait_real(0.12)
    local n = 12
    local px, py = x, y
    for i = 1, n do
        local nx, ny = x + (tx - x) * i / n, y + (ty - y) * i / n
        push('touchmoved', nx, ny, nx - px, ny - py)
        px, py = nx, ny
        frames(2)
    end
    wait_real(0.25)
    if name then
        shot(name)
    end
    if not stay then
        push('touchreleased', tx, ty)
        wait_real(0.2)
        wait(1)
    end
end
local s = G.TILESCALE * G.TILESIZE
local function strips()
    local out = {}
    for _, b in pairs(G.I.ALERT) do
        if b.portrait_strip and not b.REMOVED then
            local t = {}
            local function w(n)
                if n.config.text then
                    t[#t + 1] = n.config.text
                end
                for _, c in ipairs(n.children) do
                    w(c)
                end
            end
            w(b.UIRoot)
            out[#out + 1] = {
                name = table.concat(t, ' '),
                x = (b.T.x + b.T.w / 2 + G.ROOM.T.x) * s,
                y = (b.T.y + b.T.h / 2 + G.ROOM.T.y) * s,
                w = b.T.w * s,
                h = b.T.h * s,
                top = (b.T.y + G.ROOM.T.y) * s,
            }
        end
    end
    return out
end
local W, H = love.graphics.getDimensions()
-- where the strips are for a card: carry it a little, look, and bring it back
local function look(card, name)
    free()
    id = id + 1
    local x, y = mid(card)
    push('touchpressed', x, y)
    wait_real(0.12)
    for i = 1, 6 do
        push('touchmoved', x, y + i * 6, 0, 6)
        frames(2)
    end
    wait_real(0.2)
    local found = strips()
    local names = {}
    for _, f in ipairs(found) do
        names[#names + 1] = f.name
        check(
            f.x - f.w / 2 >= -1 and f.x + f.w / 2 <= W + 1 and f.top >= 0 and f.top + f.h <= H + 1,
            name .. ': strip on the screen: ' .. f.name
        )
    end
    log('STRIPS', name, table.concat(names, ' | '))
    shot('strips_' .. name)
    push('touchmoved', x, y, 0, -36)
    frames(2)
    push('touchreleased', x, y)
    wait_real(0.2)
    wait(0.6)
    check(#strips() == 0, name .. ': gone when let go')
    return found
end
local function named(list, what)
    for _, f in ipairs(list) do
        if f.name:upper():find(what, 1, true) then
            return f
        end
    end
    check(false, 'no strip ' .. what)
end
local money = G.GAME.dollars
local n = #G.jokers.cards
local f = look(G.jokers.cards[1], 'joker')
check(#G.jokers.cards == n and G.GAME.dollars == money, 'a joker brought back is not sold')
check(#G.jokers.highlighted == 0, 'nor left selected')
local sell = named(f, 'SELL')
carry(G.jokers.cards[2], sell.x, sell.y, 'joker_on_sell')
check(
    #G.jokers.cards == n - 1 and G.GAME.dollars > money,
    'dropped on SELL it is sold: ' .. #G.jokers.cards .. ' jokers, $' .. G.GAME.dollars
)
f = look(G.consumeables.cards[1], 'item')
local use = named(f, 'USE')
local lvl = G.GAME.hands['High Card'].level
carry(G.consumeables.cards[1], use.x, use.y, 'item_on_use')
wait(3)
check(G.GAME.hands['High Card'].level == lvl + 1, 'dropped on USE Pluto levels High Card up')
-- along the row: only the order changes
local a = G.jokers.cards[1]
local x2, y2 = mid(G.jokers.cards[2])
carry(a, x2 + 20, y2)
check(#G.jokers.cards == n - 1 and G.jokers.cards[2] == a, 'along the row it only changes places')
-- an item over a joker: no strip there, so a mod can have the drop
local item = G.consumeables.cards[1]
if item then
    local jx, jy = mid(G.jokers.cards[1])
    carry(item, jx, jy, 'item_over_joker', true)
    local on = false
    for _, st in ipairs(strips()) do
        if math.abs(jx - st.x) < st.w / 2 and jy > st.top and jy < st.top + st.h then
            on = true
        end
    end
    check(not on, 'no strip lies on the jokers')
    push('touchreleased', jx, jy)
    wait_real(0.2)
    wait(1)
end
-- the shop
G.GAME.chips = G.GAME.blind.chips - 1
tap_node(G.hand.cards[1])
wait(0.5)
tap_ui({ button = 'play_cards_from_highlighted' })
wait_state('ROUND_EVAL', 40)
wait_until(function()
    return find({ button = 'cash_out' })
end, 30, 'cash out')
wait(1.5)
tap_ui({ button = 'cash_out' })
wait_until(function()
    return G.STATE == G.STATES.SHOP
        and G.shop_jokers
        and #G.shop_jokers.cards > 0
        and find({ id = 'next_round_button' })
end, 30, 'shop')
wait(2.5)
ease_dollars(100)
wait(1)
local c = create_card('Planet', G.shop_jokers, nil, nil, nil, nil, 'c_mercury')
create_shop_card_ui(c, 'Planet', G.shop_jokers)
c.states.visible = true
G.shop_jokers:emplace(c)
wait(2)
f = look(G.shop_jokers.cards[1], 'for_sale')
local buy = named(f, 'BUY')
local first = G.shop_jokers.cards[1]
n = #G.jokers.cards
carry(first, buy.x, buy.y, 'for_sale_on_buy')
wait(1)
check(first.area == G.jokers and #G.jokers.cards == n + 1, 'dropped on BUY it is ours')
f = look(c, 'shop_item')
local both = named(f, 'BUY & USE')
lvl = G.GAME.hands['Pair'].level
carry(c, both.x, both.y, 'shop_item_on_buy_and_use')
wait(3)
check(G.GAME.hands['Pair'].level == lvl + 1, 'dropped on BUY & USE Mercury levels Pair up')
free()
f = look(G.shop_vouchers.cards[1], 'voucher')
local v = G.shop_vouchers.cards[1].config.center.key
local red = named(f, 'REDEEM')
carry(G.shop_vouchers.cards[1], red.x, red.y)
wait(3)
check(G.GAME.used_vouchers[v], 'dropped on REDEEM the voucher is redeemed')
f = look(G.shop_booster.cards[1], 'pack')
local open = named(f, 'OPEN')
carry(G.shop_booster.cards[1], open.x, open.y)
wait_until(function()
    return G.pack_cards and G.pack_cards.cards and #G.pack_cards.cards > 0
end, 20, 'pack')
wait(3)
check(true, 'dropped on OPEN the pack opens')
f = look(G.pack_cards.cards[1], 'in_pack')
local sel = f[1]
n = #G.jokers.cards
if sel then
    carry(G.pack_cards.cards[1], sel.x, sel.y, 'in_pack_on_select')
    wait(2)
    check(#G.jokers.cards == n + 1 or G.STATE == G.STATES.SHOP, 'dropped on SELECT it is taken')
end
done()
