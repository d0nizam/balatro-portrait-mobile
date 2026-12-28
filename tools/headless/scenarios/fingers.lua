-- One finger plays: what a second one does while the first is down must not count, and
-- a finger the phone never reports as lifted must not leave the game deaf.

local function settle(extra)
    wait_until(input_ready, 20, 'input ready')
    wait(extra or 0.5)
end

wait_title()
G.FUNCS.start_run(nil, {stake = 1, seed = 'BPMTEST1'})
wait_state('BLIND_SELECT', 40)
wait_until(function() dismiss_popups() return find({button = 'select_blind'}) end, 20, 'blinds')
select_blind()
wait_state('SELECTING_HAND', 30)
settle(1.5)

local function at(card)
    local x, y, w, h = rect(card)
    return x + w * 0.3, y + h / 2
end
local function touch(what, id, x, y)
    love.event.push('touch' .. what, id, x, y, 0, 0, 1)
end
local function selected()
    local out = {}
    for i, card in ipairs(G.hand.cards) do if card.highlighted then out[#out + 1] = i end end
    return table.concat(out, ',')
end

local ax, ay = at(G.hand.cards[2])
local bx, by = at(G.hand.cards[6])
touch('pressed', 'one', ax, ay) wait_real(0.04)
touch('pressed', 'two', bx, by) wait_real(0.04)
touch('released', 'two', bx, by) wait_real(0.04)
check(selected() == '', 'a second finger selects nothing (' .. selected() .. ')')
touch('released', 'one', ax, ay) wait_real(0.4)
check(selected() == '2', 'the first one selects its card (' .. selected() .. ')')

-- The first finger drags a card along the hand while the palm touches the table.
G.hand:unhighlight_all() settle()
local card = G.hand.cards[2]
ax, ay = at(card)
bx, by = at(G.hand.cards[6])
touch('pressed', 'one', ax, ay) wait_real(0.1)
for i = 1, 10 do
    touch('moved', 'one', ax + (bx - ax) * i / 10, ay)
    if i == 4 then touch('pressed', 'palm', 20, love.graphics.getHeight() - 20) end
    if i == 7 then touch('released', 'palm', 20, love.graphics.getHeight() - 20) end
    wait_real(0.05)
end
touch('released', 'one', bx, ay) wait_real(0.5)
local place
for i, c in ipairs(G.hand.cards) do if c == card then place = i end end
check(place and place >= 5, 'a card dragged along the hand gets there with a palm on the screen (' .. tostring(place) .. ')')

-- A call comes in with the finger down, and its release goes to the other app.
G.hand:unhighlight_all() settle()
ax, ay = at(G.hand.cards[3])
touch('pressed', 'lost', ax, ay) wait_real(0.1)
love.event.push('focus', false) wait_real(0.2)
love.event.push('focus', true) wait_real(0.3)
G.hand:unhighlight_all() settle()
bx, by = at(G.hand.cards[5])
touch('pressed', 'new', bx, by) wait_real(0.1)
touch('released', 'new', bx, by) wait_real(0.4)
check(selected() == '5', 'after a finger that was never lifted the next one plays (' .. selected() .. ')')
done()
