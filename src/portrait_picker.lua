--Cards chosen and put in order with buttons (Settings > Accessibility): a card to the left, a card
--to the right, choose it or put it back, and move it, when the arrows carry it along. With many
--cards in a row each one shows only a strip of its edge, too narrow for a finger. The one the
--buttons are on is drawn whole, over the others, in a frame.
--They are for the hand, or for the jokers or the consumables while one of many there is chosen.
--In landscape they are in the empty strip to the right of the table, or, on a tablet, which has no
--such strip, over the hand. Upright they are at the bottom of the screen, under Play and Discard.
--The jokers' are under their row, but for that strip.

local FRAME = 0.1 -- its width, in tiles
local LEAST, GAP = 0.9, 0.25 -- the buttons' height on a short screen, and how far from Play they are
local HOLD, AGAIN = 0.45, 0.14 -- seconds an arrow is held until it repeats, and between two steps

local picker, made_for -- the buttons, and what they were made for
local index -- where in the hand the card they are on was, for when it is played
local moving = false

local function place_of(card, area)
  for k, other in ipairs(area.cards) do if other == card then return k end end
end

local function crowded(area)
  local n = #area.cards
  return n > 1 and (area.cards[n].T.x - area.cards[1].T.x) / (n - 1) < 0.75 * area.card_w
end

--The row the buttons are for, and the card they are on.
local function current()
  if not (G.SETTINGS.portrait_picker and G.STAGE == G.STAGES.RUN and G.hand and G.jokers) then return end
  for _, area in ipairs({G.jokers, G.consumeables}) do
    local card = area.highlighted[#area.highlighted]
    if card and #G.play.cards == 0 and crowded(area) then return area, card end
  end
  if G.STATE ~= G.STATES.SELECTING_HAND or #G.hand.cards == 0 or not G.buttons then return end
  -- Once the card is gone, the one that has come in its place.
  index = place_of(G.hand.portrait_picked, G.hand) or math.max(1, math.min(index or math.ceil(#G.hand.cards / 2), #G.hand.cards))
  G.hand.portrait_picked = G.hand.cards[index]
  return G.hand, G.hand.portrait_picked
end

--A tap leaves a joker's description open, and so do the buttons.
local function describe(area, card)
  if area == G.hand or not G.SETTINGS.tap_descriptions then return end
  G.CONTROLLER.portrait_open_card, G.CONTROLLER.portrait_open_while_up = card, true
end

local function step(by)
  local area, card = current()
  if not area then return end
  local at = place_of(card, area)
  local to = (at - 1 + by) % #area.cards + 1
  if moving then
    table.insert(area.cards, to, table.remove(area.cards, at))
    area:align_cards()
  else
    card = area.cards[to]
    if area == G.hand then
      G.hand.portrait_picked = card
    else
      area:unhighlight_all()
      area:add_to_highlighted(card, true)
    end
    card:juice_up(0.05, 0.03)
  end
  describe(area, card)
  play_sound('paper1', math.random() * 0.2 + 0.9, 0.35)
  trigger_haptic('LIGHT')
end
G.FUNCS.portrait_pick_left = function() step(-1) end
G.FUNCS.portrait_pick_right = function() step(1) end

G.FUNCS.portrait_pick = function()
  local _, card = current()
  if card then card:click() end
end

G.FUNCS.portrait_pick_move = function()
  moving = not moving
  describe(current())
end

--The two in the middle say what they would do.
local says = {}
local function read_labels(card)
  says.pick = card.highlighted and portrait_text('put_back') or localize('b_select')
  says.move = portrait_text(moving and 'moved' or 'move')
end

G.FUNCS.portrait_pick_colour = function(e)
  local _, card = current()
  e.config.colour = card and card.highlighted and G.C.GREY or G.C.ORANGE
end
G.FUNCS.portrait_move_colour = function(e) e.config.colour = moving and G.C.GREEN or G.C.BLUE end

--Over the hand: past its card that is chosen.
local function over_hand()
  local card = G.hand.cards[1].T.h
  return (card - G.hand.T.h) / 2 + 0.35 + G.HIGHLIGHT_H
end

--The edges of the screen, inside a camera or a phone's own line, in the room's units.
function portrait_screen_edges()
  local x, y, w, h = love.window.getSafeArea()
  local unit = G.TILESCALE * G.TILESIZE
  return (x + w) / unit - G.ROOM.T.x, (y + h) / unit - G.ROOM.T.y
end

--Upright, the height under the bar.
local function room_under_bar()
  local _, bottom = portrait_screen_edges()
  local bar = portrait_hand_rest_y() + G.buttons.T.y + G.buttons.T.h - G.hand.T.y -- once it has come in
  return bottom - bar - GAP - 0.15
end

--Lying down, the strip between the table and the edge: under the consumables' own buttons, down
--to the tags.
local function strip()
  if G.F_PORTRAIT then return end
  local right, bottom = portrait_screen_edges()
  local x, y = G.consumeables.T.x + G.consumeables.T.w + 0.25, G.consumeables.T.y + G.consumeables.T.h + 0.6
  for _, tag in ipairs(G.HUD_tags or {}) do bottom = math.min(bottom, tag.T.y) end
  local w = math.min(3.6, right - x - 0.15)
  if w >= 2.6 then return {x = x, y = y, w = w, h = bottom - y - 0.2} end
end

--w wide, in one row or, in the strip, in three.
local function buttons(w, h, stacked)
  local gap = 0.12
  local side = stacked and (w - gap) / 2 or math.floor((w - 3 * gap) * 0.18 * 100) / 100
  local middle = stacked and w or (w - 3 * gap) / 2 - side
  local scale, widest = 0.52 * h, 0
  for _, text in ipairs({localize('b_select'), portrait_text('put_back'), portrait_text('move'), portrait_text('moved')}) do
    widest = math.max(widest, portrait_text_width(text, scale))
  end
  scale = scale * math.min(1, (middle - 0.25) / widest)
  local function button(func, width, colour, text, colour_func)
    text.colour, text.shadow = G.C.UI.TEXT_LIGHT, true
    return {n=G.UIT.C, config={align = "cm", id = func, minw = width, maxw = width, minh = h, r = 0.14, hover = true, shadow = true, colour = colour, button = func, func = colour_func}, nodes={
      {n=G.UIT.T, config=text},
    }}
  end
  local left = button('portrait_pick_left', side, G.C.RED, {text = '<', scale = 0.86 * h})
  local right = button('portrait_pick_right', side, G.C.RED, {text = '>', scale = 0.86 * h})
  local pick = button('portrait_pick', middle, G.C.ORANGE, {ref_table = says, ref_value = 'pick', scale = scale}, 'portrait_pick_colour')
  local move = button('portrait_pick_move', middle, G.C.BLUE, {ref_table = says, ref_value = 'move', scale = scale}, 'portrait_move_colour')
  local function space() return {n=G.UIT.C, config={minw = gap, minh = gap}, nodes={}} end
  local function row(nodes) return {n=G.UIT.R, config={align = "cm"}, nodes=nodes} end
  return {n=G.UIT.ROOT, config={align = "cm", colour = G.C.CLEAR}, nodes=
    stacked and {row({move}), row({space()}), row({pick}), row({space()}), row({left, space(), right})}
      or {row({left, space(), pick, space(), move, space(), right})}
  }
end

--There while a row needs them, and made anew for another row, layout, size or language.
local function keep_up()
  local area, card = current()
  local beside = area and strip()
  local by = beside and G.ROOM_ATTACH or area ~= G.hand and G.jokers or G.F_PORTRAIT and G.buttons or G.hand
  local wanted = area and table.concat({tostring(area), tostring(by), portrait_button_size(), G.ROOM.T.w, G.ROOM.T.h,
    #(G.HUD_tags or {}), G.SETTINGS.language}, ' ')
  if picker and (picker.REMOVED or wanted ~= made_for) then
    picker:remove()
    picker, moving = nil, false
  end
  if not wanted then return end
  read_labels(card)
  if picker then return end
  made_for = wanted
  local h = 1.05 * portrait_button_size()
  local _, frame = portrait_frame()
  local w = G.F_PORTRAIT and frame or 9
  -- Under the number of jokers, over whatever is there while one is chosen.
  local align, x, y = 'bm', 0, 0.45
  if beside then
    w, h = beside.w, math.max(LEAST, math.min(1.4 * h, (beside.h - 0.24) / 3))
    align, x, y = 'tli', beside.x, beside.y
  elseif by == G.hand then
    align, y = 'tm', -over_hand()
  elseif by == G.buttons then
    y, h = GAP, math.max(LEAST, math.min(h, room_under_bar()))
  end
  picker = UIBox{definition = buttons(w, h, beside), config = {align = align, offset = {x = x, y = y}, major = by, bond = 'Weak'}}
  G.hand.children.portrait_picker = picker -- goes with the run
end

--A description under its joker starts below them.
function portrait_picker_clear(card)
  if not picker or picker.REMOVED or picker.config.major ~= G.jokers or card.area ~= current() then return 0 end
  return picker.T.y + picker.T.h + 0.15 - card.T.y - card.T.h
end

--An arrow held goes on by itself.
local held, next_step
local function repeat_held(now)
  local at = G.CONTROLLER.is_cursor_down and G.CONTROLLER.cursor_down.target
  local func = at and at.config and at.config.button
  if func ~= 'portrait_pick_left' and func ~= 'portrait_pick_right' then
    if held then describe(current()) end
    held = nil
  elseif held ~= at then
    held, next_step = at, now + HOLD
  elseif now >= next_step then
    next_step = now + AGAIN
    G.FUNCS[func]()
  end
end

local update = Game.update
function Game:update(dt)
  update(self, dt)
  if not (G.hand and G.CONTROLLER) then return end
  keep_up()
  if picker then repeat_held(G.TIMERS.REAL) end
end

--Drawn once more, over the others. The sway every card has, and the lean to a finger on it,
--bend its picture and not the frame around it, so this one is held still.
local draw = CardArea.draw
function CardArea:draw()
  local area, card = current()
  if area ~= self or card == G.CONTROLLER.dragging.target then return draw(self) end
  local sway, hover = card.ambient_tilt, card.states.hover.is
  card.ambient_tilt, card.states.hover.is = 0, false
  draw(self)
  card:draw('card')
  card.ambient_tilt, card.states.hover.is = sway, hover
  prep_draw(card, 1)
  love.graphics.setColor(moving and G.C.GREEN or G.C.ORANGE)
  love.graphics.setLineWidth(FRAME)
  love.graphics.rectangle('line', 0, 0, card.VT.w, card.VT.h, 0.15)
  love.graphics.pop()
end
