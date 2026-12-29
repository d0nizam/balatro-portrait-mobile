--Buy, use and sell by dragging: a card is carried to a strip, one for each thing
--that can be done with it. An option beside the buttons, or instead of them
--(Settings > Game).
--
--The strips are read off the buttons the card has. A mod that gives a card a
--button of its own gets a strip for it, with its text, its colour and its own
--word on when it can be pressed, and has nothing to do for that.
--
--They lie where nothing can be dropped, under the jokers' row: an item that a
--mod uses by dropping it on a joker still finds the joker. Lying down there is
--no room between that row and the shop, so what is for sale goes up onto the
--row, as in the game's own phone version.

local BOTH, BUTTONS, DRAGGING = 1, 2, 3
function portrait_card_action_names()
  return {portrait_text('both'), portrait_text('only_buttons'), portrait_text('dragging')}
end

function portrait_card_actions()
  return G.SETTINGS.portrait_card_actions or (G.F_MOBILE_UI and BOTH or BUTTONS)
end

local FOR_SALE = {shop_jokers = true, shop_vouchers = true, shop_booster = true}
local function for_sale(card)
  for name in pairs(FOR_SALE) do if card.area == G[name] then return true end end
  return false
end

--Cards with something to do: not the hand's, which are played, nor the deck's.
local function can_carry(card)
  local area = card and card.area
  if not area or G.STAGE ~= G.STAGES.RUN or G.OVERLAY_MENU or area == G.hand or area == G.deck or area == G.play or area == G.discard then return false end
  return area.config.type == 'joker' or area == G.pack_cards or for_sale(card)
end

--The game keeps cards for sale where they are.
function portrait_can_drag(card)
  return portrait_card_actions() ~= BUTTONS and (for_sale(card) or card.area == G.pack_cards)
end

-- ===========================================================================
-- What can be done with a card
-- ===========================================================================

--A button switched off loses its config.button, but keeps the func that decides it.
local function is_action(node)
  local c = node.config
  return c.button or (c.func and c.one_press)
end

local function words(node, lines)
  local line = ''
  for _, child in ipairs(node.children) do
    local c = child.config
    if child.UIT == G.UIT.T then
      line = line .. tostring(c.ref_table and c.ref_value and c.ref_table[c.ref_value] or c.text or '')
    elseif child.UIT == G.UIT.O and c.object and type(c.object.string) == 'string' then
      line = line .. c.object.string
    elseif #child.children > 0 then
      words(child, lines)
    end
  end
  if line:find('%S') then lines[#lines + 1] = line end
  return lines
end

local function find_actions(card)
  local found = {}
  local function look(node)
    if is_action(node) then
      found[#found + 1] = {node = node, lines = words(node, {})}
      return
    end
    for _, child in ipairs(node.children) do look(child) end
  end
  for name, child in pairs(card.children) do
    if type(child) == 'table' and child.UIRoot and name ~= 'h_popup' and name ~= 'price' then look(child.UIRoot) end
  end
  return found
end

--From the far side to the thumb's: what gives the card away, what is seldom
--wanted, what a card is dragged for.
local ORDER = {can_sell_card = 1, can_buy_and_use = 2, can_use_consumeable = 4, can_buy = 4}
local function order(action) return ORDER[action.node.config.func] or 3 end

-- ===========================================================================
-- The strips
-- ===========================================================================

local GAP = 0.2
local held -- the card being carried: its strips, and the one under the finger

local function top_of(box) return box and not box.REMOVED and box.states.visible ~= false and box.T.y end

--Where the strips lie, in the room.
local function strip_field(card)
  local x, w, row = G.jokers.T.x, nil, G.jokers.T
  if G.F_PORTRAIT then
    local x0, frame = portrait_frame()
    x, w = x0, frame
  else
    w = G.consumeables.T.x + G.consumeables.T.w - x
    if for_sale(card) or card.area == G.pack_cards then return x, row.y - 0.1, w, row.h + 0.5 end
  end
  local top = math.max(row.y + row.h, G.F_PORTRAIT and G.consumeables.T.y + G.consumeables.T.h or 0) + 0.55
  local bottom = top + 4
  for _, box in pairs({dock = G.HUD_dock, shop = G.shop, blinds = G.blind_select}) do
    local y = top_of(box)
    if y and y > top then bottom = math.min(bottom, y - GAP) end
  end
  if G.hand and #G.hand.cards > 0 and G.hand.T.y > top then bottom = math.min(bottom, G.hand.T.y - 0.6) end
  if G.pack_cards and not G.pack_cards.REMOVED and G.pack_cards.T.y > top then bottom = math.min(bottom, G.pack_cards.T.y - GAP) end
  -- A full screen leaves less: then they lie over what is below, for as long as the card is held.
  return x, top, w, math.max(2, bottom - top)
end

local function strip_label(action, card, h)
  local lines = {}
  for _, line in ipairs(action.lines) do lines[#lines + 1] = line end
  if #lines == 0 then lines[1] = '?' end
  if for_sale(card) then lines[#lines + 1] = localize('$') .. tostring(card.cost) end
  local rows = {}
  for _, line in ipairs(lines) do
    rows[#rows + 1] = {n=G.UIT.R, config={align = "cm"}, nodes={
      {n=G.UIT.T, config={text = line, scale = math.min(0.75 * math.max(1, portrait_size('buttons')), 0.75 * h / #lines), colour = G.C.UI.TEXT_LIGHT, shadow = true}}}}
  end
  return rows
end

local function build_strips(card, actions)
  local right_handed = (G.SETTINGS.play_main_hand or 2) == 2
  table.sort(actions, function(a, b)
    if order(a) ~= order(b) then return (order(a) < order(b)) == right_handed end
    return table.concat(a.lines) < table.concat(b.lines)
  end)
  local x, y, w, h = strip_field(card)
  local per_row = #actions > 4 and math.ceil(#actions / 2) or #actions
  local rows = math.ceil(#actions / per_row)
  local strip_w, strip_h = (w - GAP * (per_row - 1)) / per_row, (h - GAP * (rows - 1)) / rows
  for k, action in ipairs(actions) do
    local colour = {0, 0, 0, 0}
    action.x = x + ((k - 1) % per_row) * (strip_w + GAP)
    action.y = y + math.floor((k - 1) / per_row) * (strip_h + GAP)
    action.w, action.h, action.colour = strip_w, strip_h, colour
    action.box = UIBox{
      definition = {n=G.UIT.ROOT, config={align = "cm", minw = strip_w, minh = strip_h, maxw = strip_w, r = 0.15, colour = colour, outline = 1.5, outline_colour = {1, 1, 1, 0.4}}, nodes=strip_label(action, card, strip_h)},
      config = {align = 'tli', offset = {x = action.x - G.ROOM_ATTACH.T.x, y = action.y - G.ROOM_ATTACH.T.y}, major = G.ROOM_ATTACH, bond = 'Strong', can_collide = false, instance_type = 'ALERT'},
    }
    action.box.portrait_strip = true
  end
end

local function finger()
  local cursor = G.CONTROLLER.cursor_position
  return cursor.x / (G.TILESCALE * G.TILESIZE) - G.ROOM.T.x, cursor.y / (G.TILESCALE * G.TILESIZE) - G.ROOM.T.y
end

local function strip_at(x, y)
  for _, action in ipairs(held.actions) do
    if x > action.x and x < action.x + action.w and y > action.y and y < action.y + action.h then return action end
  end
end

--The strips say what the buttons say: whether one can be pressed, and in what colour.
local function refresh_strips()
  -- What it says has been read by now, and would lie over the strips.
  if held.card.children.h_popup then held.card:stop_hover() end
  local x, y = finger()
  local over = strip_at(x, y)
  for _, action in ipairs(held.actions) do
    local c = action.node.config
    if c.func then G.FUNCS[c.func](action.node) end
    action.button = c.button or action.button
    action.can = c.button and true or false
    local shown = c.colour or G.C.GREY
    for k = 1, 3 do action.colour[k] = shown[k] end
    action.colour[4] = action == over and 1 or 0.8
    action.box.UIRoot.config.outline_colour[4] = action == over and action.can and 1 or 0.4
  end
  if over ~= held.over then
    held.over = over
    if over and over.can then
      if trigger_haptic then trigger_haptic('LIGHT') end
      over.box:juice_up(0.03, 0.03)
    end
  end
end

--The buttons stay where they are for as long as the card is carried, but are not
--drawn, and what is not drawn cannot be touched either.
local function not_drawn() end
local function hide_buttons(card, hidden)
  for name, child in pairs(card.children) do
    if type(child) == 'table' and child.UIRoot and name ~= 'h_popup' and name ~= 'price' then child.draw = hidden and not_drawn or child.portrait_draw end
  end
end

local function pick_up(card)
  held = {card = card, actions = {}}
  -- The game makes a joker's or an item's buttons when it is selected.
  if not card.highlighted and card.area:can_highlight(card) then
    card.area:add_to_highlighted(card, true)
    held.selected = card.highlighted
  end
  held.actions = find_actions(card)
  hide_buttons(card, true)
  G.CONTROLLER.portrait_open_card = nil
  build_strips(card, held.actions)
end

local function put_down()
  local card, over = held.card, held.over
  for _, action in ipairs(held.actions) do action.box:remove() end
  local let_go = held
  held = nil
  if card.REMOVED or not card.area then return end
  hide_buttons(card, portrait_card_actions() == DRAGGING)
  if over and over.can and not over.node.REMOVED then
    over.node:click()
  elseif let_go.selected and card.highlighted then
    card.area:remove_from_highlighted(card)
  end
end

local FAR_ENOUGH = 0.35
local function carried()
  local card = G.CONTROLLER.dragging.target
  if not (card and card.is and card:is(Card) and portrait_card_actions() ~= BUTTONS and can_carry(card)) then return nil end
  if held and held.card == card then return card end
  local from = G.CONTROLLER.cursor_down.T
  local x, y = finger()
  if not from or math.abs(x + G.ROOM.T.x - from.x) + math.abs(y + G.ROOM.T.y - from.y) < FAR_ENOUGH then return nil end
  return card
end

local update = Game.update
function Game:update(dt)
  update(self, dt)
  local card = carried()
  if held and held.card ~= card then put_down() end
  if card and not held then pick_up(card) end
  if held then refresh_strips() end
end

--With dragging alone a tap still lifts a card and shows what it does, and mods
--that work on a selected joker have one; it only has no buttons.
local highlight = Card.highlight
function Card:highlight(is_highlighted)
  highlight(self, is_highlighted)
  if portrait_card_actions() == DRAGGING and self.area and self.area ~= G.hand then hide_buttons(self, true) end
end

G.FUNCS.change_portrait_card_actions = function(args)
  G.SETTINGS.portrait_card_actions = args.to_key
  G:save_settings()
  for _, card in pairs(G.I.CARD) do
    if card.area and card.area ~= G.hand then hide_buttons(card, args.to_key == DRAGGING) end
  end
end

-- ===========================================================================
-- Playing and discarding
-- ===========================================================================

--Upright the chosen cards are played by swiping them up and discarded by swiping them down
--(main.lua), beside the buttons or instead of them. With swiping alone the buttons go, the hand
--moves down and the card areas take the room.
local SWIPING = 3
function portrait_hand_action_names()
  return {portrait_text('buttons_swiping'), portrait_text('only_buttons'), portrait_text('swiping')}
end

function portrait_hand_actions() return G.SETTINGS.portrait_hand_actions or BOTH end
function portrait_swipes_hand() return portrait_hand_actions() ~= BUTTONS end
function portrait_swipe_only() return portrait_hand_actions() == SWIPING end

G.FUNCS.change_portrait_hand_actions = function(args)
  G.SETTINGS.portrait_hand_actions = args.to_key
  G:save_settings()
  G.F_SWIPE_ONLY = portrait_swipe_only()
  if G.hand then portrait_set_hand_height() end
  if G.buttons then rebuild_buttons_uibox() end
  pcall(set_screen_positions)
  if G.STAGE == G.STAGES.RUN then portrait_reflow_panels() end
end
