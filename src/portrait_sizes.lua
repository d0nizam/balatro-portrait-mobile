--How large things are drawn, set by the player in Settings > Accessibility.
--
--  menus    every window: Options, Settings, Run Info, the collection, mods' own
--  texts    descriptions: a card's, a tag's, what an edition or a seal does
--  popups   the words over a card or a counter: Again!, +4 Mult, No Room!
--  buttons  Play, Discard and Sort, and a card's Buy, Use and Sell
--  table    the score panel, the blinds, the shop and the round's end
--
--Kept apart for upright and lying down, and under names the PC game does not
--have: a save shared with it stays as it was there. A size is a wish, not an
--order: what would leave the screen grows only as far as the screen has room.
--
--Menus, descriptions and buttons come from the game and from mods, so they are
--sized once they are built, by what they hold, and not one by one in the code.

PORTRAIT_SIZE_MIN, PORTRAIT_SIZE_MAX = 80, 200
local ON_A_PHONE = {menus = 150, texts = 130, popups = 130, buttons = 130, table = 120}

local function sizes()
  local both = G.SETTINGS.portrait_sizes or {}
  G.SETTINGS.portrait_sizes = both
  local way = G.F_PORTRAIT and 'upright' or 'lying'
  local own = both[way] or {}
  both[way] = own
  for name, size in pairs(ON_A_PHONE) do own[name] = own[name] or (G.F_MOBILE_UI and size or 100) end
  return own
end
portrait_sizes = sizes

function portrait_size(name)
  return sizes()[name] / 100
end

--The sizes are those of the English letters. Another font can have smaller ones at
--the same size (Bulgarian's and Russian's by a quarter): its text is made up for that.
local function line_height(font)
  return font.FONT:getHeight() * font.FONTSCALE * font.TEXT_HEIGHT_SCALE / G.TILESIZE
end
local function small_letters()
  local en, font = G.LANGUAGES and G.LANGUAGES['en-us'].font, G.LANG and G.LANG.font
  if not (en and en.FONT and font and font.FONT) then return 1 end
  return math.max(1, math.min(1.35, line_height(en) / line_height(font)))
end
portrait_small_letters = small_letters

--No line in what is sized is lower than this, whatever the game or a mod made it:
--on a phone a stake's name was a millimetre and a half high beside a large button.
--It follows the player's size like the rest.
local LOWEST_LINE = 0.34
local function lowest_line(name)
  return G.F_MOBILE_UI and LOWEST_LINE * portrait_size(name) * 100 / ON_A_PHONE[name] or 0
end

--Buttons in a row have their names in one size: a longer one, cut to its button,
--would come out smaller than those beside it.
function portrait_even_words(def)
  if def.n == G.UIT.T then def.config.portrait_even = true end
  for _, node in pairs(def.nodes or {}) do portrait_even_words(node) end
  return def
end

-- ===========================================================================
-- Sizing a box
-- ===========================================================================

--A card in an area that grows, and back to its own size in the next one. What lies over a card (a
--legendary joker's figure, a seal, a sticker, what mods add) is drawn by how large the card's own
--picture was when it was made, whoever's the card or the pack is: that changes with it.
function portrait_size_card(card, size)
  local made = card.portrait_made
  if size == 1 and not made then return end
  if not made then
    made = {w = card.T.w, h = card.T.h, size = 1}
    card.portrait_made = made
  end
  card.T.w, card.T.h = made.w * size, made.h * size
  for _, picture in pairs(card.children) do
    if picture.scale_mag and picture.role.role_type == 'Glued' then
      local mag = picture.portrait_mag or picture.scale_mag * made.size
      picture.portrait_mag, picture.scale_mag = size ~= 1 and mag or nil, mag / size
    end
  end
  made.size = size
  if size == 1 then card.portrait_made = nil end
end

--What each element measured when it was made. Every size is worked out from
--that, so one can be changed any number of times.
local MADE = setmetatable({}, {__mode = 'k'})
local LENGTHS = {'minw', 'minh', 'maxw', 'maxh', 'padding', 'w', 'h'}

local function remember(node)
  local c, made = node.config, {lengths = {}}
  for _, key in ipairs(LENGTHS) do
    if type(c[key]) == 'number' then made.lengths[key] = c[key] end
  end
  if node.UIT == G.UIT.T then made.text = c.scale or 1 end
  local object = node.UIT == G.UIT.O and c.object
  if object and object.is then
    if object:is(DynaText) then made.moving_text = object.scale
    elseif object:is(CardArea) then made.area = {w = object.T.w, h = object.T.h, card_w = object.card_w}
    elseif not object.UIRoot and object.T and object.T.w > 0 then made.picture = {object.T.w, object.T.h} end
  end
  -- A slider's bar is as long as its value, out of the length its table has.
  local slider = node.UIT == G.UIT.B and c.ref_table
  if type(slider) == 'table' and slider.ref_value and type(slider.w) == 'number' then made.slider_w = slider.w end
  MADE[node] = made
  return made
end

--size is for everything in the element; words, for its text, and wide, for what
--holds it, come on top of that. No text gets lower than `line`.
local function resize(node, size, words, wide, line)
  local c, made = node.config, MADE[node] or remember(node)
  if not c.lang then words = words * small_letters() end
  for key, length in pairs(made.lengths) do
    c[key] = length * size * ((key == 'minw' or key == 'maxw') and wide or 1)
  end
  local function text_scale(scale, font)
    scale = scale * size * (c.portrait_even and small_letters() or words)
    return line > 0 and font.FONT and not c.vert and math.max(scale, line / line_height(font)) or scale
  end
  if made.text then c.scale = text_scale(made.text, c.font or (c.lang or G.LANG).font) end
  local object = c.object
  if made.moving_text then
    local scale, room = text_scale(made.moving_text, object.font), c.portrait_room
    portrait_rescale_text(object, room and math.min(scale, room.w * size / room.widest) or scale)
  elseif made.area then
    object.T.w = made.area.w * size
    if object.portrait_grows then
      object.T.h, object.card_w = made.area.h * size, made.area.card_w * size
      object.portrait_card_size = size
      for _, card in ipairs(object.cards) do portrait_size_card(card, size) end
    end
  elseif made.picture then
    object.T.w, object.T.h = made.picture[1] * size, made.picture[2] * size
    object.VT.w, object.VT.h = object.T.w, object.T.h
  end
  if made.slider_w then
    local slider = c.ref_table
    slider.w = made.slider_w * size
    c.w = slider.w * (slider.ref_table[slider.ref_value] - slider.min) / (slider.max - slider.min)
  end
end

--Tab pages and other boxes hung inside a box are part of it; they go into
--`nested`, innermost first, to be measured before what they hang in.
local function each_node(node, fn, nested)
  if node.config.portrait_own_size then return end
  fn(node)
  for _, child in ipairs(node.children or {}) do each_node(child, fn, nested) end
  local inner = node.UIT == G.UIT.O and node.config.object
  if inner and inner.UIRoot and inner.recalculate then
    each_node(inner.UIRoot, fn, nested)
    if nested then nested[#nested + 1] = inner end
  end
end

local function measure_again(box, nested)
  for _, inner in ipairs(nested) do
    -- Measuring one can replace another that is in it.
    if not inner.REMOVED then UIBox.recalculate(inner) end
  end
  UIBox.recalculate(box)
end

--A page turned, a deck chosen, a row added: what comes into a sized box later
--gets the size of the rest, when the game measures the box again.
local function size_newcomers(box, owner)
  local nested, found, sized = {}, false, owner.portrait_sized
  each_node(box.UIRoot, function(node)
    if MADE[node] then return end
    found = true
    resize(node, sized.size, sized.words, sized.wide, sized.line)
  end, nested)
  if not found then return end
  for _, inner in ipairs(nested) do
    if not rawget(inner, 'portrait_owner') then
      inner.portrait_owner = owner
      inner.recalculate = box.recalculate
    end
    UIBox.recalculate(inner)
  end
end

local function recalculate_sized(self)
  local owner = self.portrait_owner
  if owner and owner.portrait_sized and self.UIRoot then size_newcomers(self, owner) end
  UIBox.recalculate(self)
end

--A box put into a sized one, as the stake's is when another deck is chosen. The
--game does not measure the menu again after that: it is done with the next frame.
local unmeasured = setmetatable({}, {__mode = 'k'})
local function size_inner(box, owner)
  box.portrait_owner, box.recalculate = owner, recalculate_sized
  box:recalculate()
  unmeasured[owner] = true
end

local function apply(box, size, words, wide, line)
  box.portrait_sized = {size = size, words = words, wide = wide or 1, line = line or 0}
  local nested = {}
  each_node(box.UIRoot, function(node) resize(node, size, words, wide or 1, line or 0) end, nested)
  for _, inner in ipairs(nested) do
    inner.portrait_owner, inner.recalculate = box, recalculate_sized
  end
  box.portrait_owner, box.recalculate = box, recalculate_sized
  measure_again(box, nested)
end

--A place in a menu has a width of its own, and the game shrinks what is wider than that into
--it, after the size is set: "Best Hand" of a saved run was a millimetre high beside an empty half
--of its page. The places whose words came out lower than the lowest line, with how much wider
--they have to be. Those of one width, one under another, are a column, and stay one.
local function narrow_places(box, line)
  local places, need = {}, {}
  local function walk(node, chain, depth)
    local c, made = node.config, MADE[node]
    if c.portrait_own_size then return end
    if made and made.lengths.maxw then
      local place = {node = node, up = chain, lengths = made.lengths,
        column = depth..' '..made.lengths.maxw..' '..(made.lengths.minw or 0)}
      places[#places + 1], chain = place, place
    end
    if made and made.text and not c.vert and type(c.text) == 'string' and c.text:find('%S') then
      local h = c.scale * line_height((c.lang or G.LANG).font)
      local place = h > 0 and h < 0.9 * line and chain
      while place do
        need[place.column] = math.max(need[place.column] or 1, math.min(line / h, 3))
        place = place.up
      end
    end
    for _, child in ipairs(node.children or {}) do walk(child, chain, depth + 1) end
    local inner = node.UIT == G.UIT.O and c.object
    if inner and inner.UIRoot and inner.recalculate then walk(inner.UIRoot, chain, depth + 1) end
  end
  walk(box.UIRoot, nil, 0)
  local narrow = {}
  for _, place in ipairs(places) do
    if need[place.column] then
      place.by, place.maxw, place.minw = need[place.column], place.lengths.maxw, place.lengths.minw
      narrow[#narrow + 1] = place
    end
  end
  return narrow
end

--Makes a box as large as asked, or as fits: over(box) says how many times it is
--past its room. First all of it; what is left of the wish goes to the text
--alone, which the space around it often takes. A panel that is only short of
--height is widened: its text grows, and what holds it, sideways. The lowest line
--is asked for last, and only as far as there is room. most: as large as it can get
--but for its words. least: how small it may be made, where it did not fit as it was.
local function size_box(box, want, over, widen, line, most, least)
  local size, words = widen and 1 or math.min(want, most or want), 1
  least = math.min(want, least or 1)
  for _ = 1, 4 do
    apply(box, size, 1)
    local past = over(box)
    if past <= 1.001 or size <= least then break end
    size = math.max(least, size / past * 0.995)
  end
  local past = over(box)
  if past > 1.001 and small_letters() > 1 then
    -- One long line can be what does not fit: it is not made up for its letters.
    words = math.max(1 / past * 0.995, 1 / small_letters())
    apply(box, size, words)
    if over(box) > past * 0.999 then words = 1 apply(box, size, words) end
  end
  -- A menu too wide as the game makes it (Steamodded's page of the deck) is made to
  -- fit after this, by its cards and gaps. Until then its words may use that width.
  local _, wide = over(box)
  wide = math.max(wide or 1, 1) + 0.001
  -- Larger words are worth a little smaller frame around them.
  local function fits(frame, words, line)
    local past = 1
    for _ = 1, widen and 1 or 2 do
      frame = frame / past * (past > 1 and 0.995 or 1)
      apply(box, frame, words, widen and words, line)
      local over_all, w, h = over(box)
      past = w and math.max(w / wide, h) or over_all
      if past <= 1.001 then return frame end
      if past > 1.1 then return end
    end
  end
  local more, fitted = want / size, size
  for _ = 1, 5 do
    if more < 1.02 then break end
    local frame = fits(size, more)
    if frame then size, words = frame, more break end
    more = 1 + (more - 1) * 0.6
  end
  for _, part in ipairs(line and line > 0 and {1, 0.9, 0.8} or {}) do
    if fits(size, words, line * part) then
      local narrow = narrow_places(box, line * part)
      for _, share in ipairs(narrow[1] and {1, 0.6, 0.3, 0} or {}) do
        for _, place in ipairs(narrow) do
          local by = 1 + (place.by - 1) * share
          place.lengths.maxw = place.maxw * by
          if place.minw and place.minw > 0.6 * place.maxw then place.lengths.minw = place.minw * by end
        end
        if fits(size, words, line * part) then break end
      end
      return fitted, words
    end
  end
  apply(box, size, words, widen and words)
  return fitted, words
end

local function units() return G.TILESCALE * G.TILESIZE end
local function screen_w() return love.graphics.getWidth() / units() end
local function screen_h() return love.graphics.getHeight() / units() end

-- ===========================================================================
-- Menus
-- ===========================================================================

local MENU_MARGIN = 0.25

--Steamodded hangs a menu it turns the pages of (the tags, the blinds) whole inside an
--empty one. That one stays as it is: the game cannot measure such a box again.
function portrait_menu_inside(box)
  local root = box and box.UIRoot
  local inner = root and root.UIT == G.UIT.O and root.config.object
  return inner and inner.UIRoot and inner or box
end

local function menu_past_room(box)
  local w, h = 0, 0
  for _, panel in ipairs(box.UIRoot.children) do
    w, h = math.max(w, panel.T.w), h + panel.T.h
  end
  -- What some say under the menu, which stays in the middle of the screen.
  local note = box:get_UIE_by_ID('overlay_menu_infotip')
  note = note and note.config.object
  if note and note.UIRoot then h = h + 2 * note.T.h end
  local top = G.F_PORTRAIT and G.ROOM.T.y or 0
  w, h = w / (screen_w() - 2 * MENU_MARGIN), h / (screen_h() - top - 2 * MENU_MARGIN)
  return math.max(w, h), w, h
end

--Runs when a menu opens and when one of its pages is turned. A page that needs
--more room makes the whole menu smaller, but a shorter one never larger again:
--the tabs must not move from under the finger that turns them.
function portrait_size_menu(box)
  box = portrait_menu_inside(box)
  if not (box and box.UIRoot and box.UIRoot.children and box.UIRoot.children[1]) then return end
  local want = portrait_size('menus')
  if want == 1 and small_letters() == 1 and not box.portrait_sized then return end
  -- The root is the dark sheet behind the menu, larger than the screen as it is.
  MADE[box.UIRoot] = MADE[box.UIRoot] or {lengths = {}}
  local most = box.portrait_sized and box.portrait_menu_size
  box.portrait_menu_size = size_box(box, want, menu_past_room, false, lowest_line('menus'), most)
end

--The boxes in the title's corners have what the menu between them leaves.
function portrait_size_corner(box)
  if not G.F_PORTRAIT then return end
  local room_w = (G.ROOM.T.w - G.MAIN_MENU_UI.T.w) / 2 - 0.3
  size_box(box, portrait_size('menus'), function(b) return b.T.w / room_w end)
end

--The notice of something unlocked, at the side of the screen.
function portrait_size_notice(box)
  if G.F_MOBILE_UI then apply(box, portrait_size('texts'), 1, 1, lowest_line('texts')) end
end

-- ===========================================================================
-- Descriptions
-- ===========================================================================

local function description_past_room(box)
  local above = G.F_PORTRAIT and G.ROOM.T.y or 0
  local room_h = (screen_h() - above) * 0.7
  local at = box.config.major
  if not G.F_PORTRAIT and at and at.T and at ~= G.ROOM_ATTACH then
    -- Lying down there is little height, and the description hangs above or below its card.
    local kind = box.alignment and box.alignment.type or ''
    local y = at.T.y + G.ROOM.T.y
    if kind:sub(1, 1) == 't' then room_h = y - 0.1
    elseif kind:sub(1, 1) == 'b' then room_h = screen_h() - y - at.T.h - 0.1 end
  end
  return math.max(box.T.w / (G.F_PORTRAIT and G.ROOM.T.w - 0.24 or screen_w() * 0.45), box.T.h / math.max(room_h, 0.1))
end

local function settle(box)
  box.portrait_width_fitted = nil
  if box.alignment then box.alignment.prev_type = nil end
  if box.align_to_major then box:align_to_major() end
  if prepare_portrait_popup_fit and box.config.snap_to_fit then prepare_portrait_popup_fit(box) end
end

local function size_description(box)
  local want = portrait_size('texts')
  if want == 1 and small_letters() == 1 then return end
  -- Over a card of the Collection there can be less room than the game's own size takes, lying down.
  size_box(box, want, description_past_room, false, lowest_line('texts'), nil, 0.8)
  settle(box)
end

local function has_button(node)
  if node.config.button or node.config.func then return true end
  for _, child in ipairs(node.children or {}) do
    if has_button(child) then return true end
  end
  return false
end

--What Jimbo says, in the tutorial and after a run, and the button under it.
local function size_speech(box)
  local name = has_button(box.UIRoot) and 'buttons' or 'texts'
  size_box(box, portrait_size(name), function(b)
    return math.max(b.T.w / (G.ROOM.T.w * 0.7), b.T.h / (screen_h() * 0.3))
  end, false, lowest_line(name))
  settle(box)
end

-- ===========================================================================
-- A card's buttons
-- ===========================================================================

--A button is as wide as its word. The game shrinks the word into a button made for
--"USE": in Bulgarian and German that left letters a millimetre high.
local function let_words_be(def)
  local c = def.config
  if c and type(c.maxw) == 'number' then c.maxw = math.max(c.maxw, 3) end
  for _, node in pairs(def.nodes or {}) do let_words_be(node) end
end

--Sell and Use beside a joker or an item: on its other side where the screen ends,
--and never past either edge.
local UNDER = 0.1 -- of a button goes under its card, which holds it
function portrait_side_buttons(box)
  local card, w = box.config.parent, box.T.w - UNDER
  local right = G.ROOM.T.w - 0.12 - (card.T.x + card.T.w)
  local left = card.T.x - 0.12
  if right < w and left > right then
    box:set_alignment({type = 'cl', offset = {x = UNDER + math.max(0, w - left), y = 0}})
  else
    box:set_alignment({type = 'cr', offset = {x = -UNDER - math.max(0, w - right), y = 0}})
  end
  settle(box)
end

--Buttons lie over whatever is next to their card, the deck and the packs too, which
--are drawn, and touched, after the cards before them. So they wait for all of it.
local areas_drawn = false
local function drawn_last(box)
  if areas_drawn then UIBox.draw(box) end
end
--What the tutorial points at is drawn once more over its dark sheet, a card's buttons with it:
--without them the sheet took the tap on Buy.
function portrait_buttons_with_cards(on) areas_drawn = on end

function portrait_draw_card_buttons()
  if not (G.F_PORTRAIT or G.F_MOBILE_UI) then return end
  areas_drawn = true
  for _, name in ipairs({'jokers', 'consumeables', 'shop_jokers', 'shop_vouchers', 'shop_booster', 'pack_cards'}) do
    for _, card in ipairs(G[name] and G[name].highlighted or {}) do
      for _, buttons in ipairs({'use_button', 'buy_button', 'buy_and_use_button'}) do
        local box = card.children[buttons]
        if box and card.states.visible and card ~= G.CONTROLLER.dragging.target then
          if not box.portrait_draw then
            box.portrait_draw = drawn_last
            box.draw = rawget(box, 'draw') or drawn_last
          end
          love.graphics.push()
          box:translate_container()
          box:draw()
          love.graphics.pop()
        end
      end
    end
  end
  areas_drawn = false
end

--What a card in the shop or a pack has under it stays on the screen. Asked for again with each
--card that is chosen: a button is made, and sized, also while the shop is still below the screen
--(a pack is open, a run goes on in the shop), and was then lifted by all of that way.
local function place_under(box)
  local card, offset = box.config.parent, box.alignment.offset
  box.portrait_made_at = box.portrait_made_at or {x = offset.x, y = offset.y}
  offset.x, offset.y = box.portrait_made_at.x, box.portrait_made_at.y
  if G.F_PORTRAIT then
    local x = card.T.x + (card.T.w - box.T.w) / 2 + offset.x
    offset.x = offset.x - math.max(0, x + box.T.w - G.ROOM.T.w + 0.12) - math.min(0, x - 0.12)
  end
  local area = card.area
  if area and area.config.type == 'shop' then -- the packs are the last thing above the screen's edge
    local lift = G.F_PORTRAIT and 0.45 * card.T.h or G.HIGHLIGHT_H
    local bottom = area.T.y + (area.T.h + card.T.h) / 2 - lift + offset.y + box.T.h
    offset.y = offset.y - math.max(0, bottom - (screen_h() - G.ROOM.T.y - 0.15))
  end
  settle(box)
end

function portrait_buttons_of_chosen(card)
  if not (G.F_PORTRAIT or G.F_MOBILE_UI) then return end
  if card.children.buy_and_use_button and G.F_PORTRAIT then portrait_side_buttons(card.children.buy_and_use_button) end
  if card.children.buy_button then place_under(card.children.buy_button) end
end

local function size_card_buttons(box)
  local want = portrait_size('buttons')
  if want == 1 and small_letters() == 1 or not has_button(box.UIRoot) then return end
  local h = box.T.h
  apply(box, want, 1)
  -- One hung inside its card's lower edge grows down, off the picture.
  if box.alignment.type:find('b') and box.alignment.type:find('i') then
    box.alignment.offset.y = box.alignment.offset.y + box.T.h - h
  end
  if box.alignment.type:find('b') and box.config.parent.area then place_under(box) else settle(box) end
end

--How long a line in a menu can be written, to be w wide once the menu is sized.
function portrait_menu_room(w)
  return w / portrait_size('menus') / small_letters()
end

--The game shrinks a text that is too wide for its place, and what another language
--needs more words for ends up too small to read. Upright there is height to spare:
--it goes on in a second line instead, at its full size. One a little too long is
--still shrunk a little. widest: the room of a row with no limit of its own, in a menu.
--One longer than the screen made the whole menu smaller.
local MOST_LINES = 3
local break_line
local function in_lines(row, widest)
  local c, nodes = row.config, row.nodes
  local most = c and (type(c.maxw) == 'number' and c.maxw or widest)
  if not (most and nodes and nodes[1]) then return end
  local room, w = most - 2 * (c.padding or 0), 0
  for _, node in pairs(nodes) do
    local t = node.config
    if node.n ~= G.UIT.T or type(t.text) ~= 'string' or t.ref_value or t.vert then return end
    w = w + portrait_text_width(t.text, t.scale or 1, t.lang)
  end
  room = room / small_letters()
  -- Lying down there is little height: only what would be hard to read.
  if w * (G.F_PORTRAIT and 0.87 or 0.8) <= room then return end
  if #nodes == 1 then
    -- One text stays one element, for the code that colours it by its place.
    local t = nodes[1].config
    local scale = t.scale or 1
    local lines = portrait_wrap_text(t.text, scale, room, t.lang)
    if #lines == 1 and w * 0.65 > room then lines = portrait_label_lines(t.text, room, scale) end
    -- One too long for that many lines gets smaller until it fits them. The game would
    -- put all of it in one.
    while #lines > MOST_LINES and scale > 0.5 * (t.scale or 1) do
      scale = 0.93 * scale
      lines = portrait_wrap_text(t.text, scale, room, t.lang)
    end
    if #lines == 1 or #lines > MOST_LINES then return end
    t.text, t.portrait_lines, t.scale = table.concat(lines, '\n'), #lines, scale
    return
  end
  if w > 0.85 * MOST_LINES * room then
    for _, node in ipairs(nodes) do node.config.scale = (node.config.scale or 1) * math.max(0.5, 0.85 * MOST_LINES * room / w) end
  end
  local lines = break_line(nodes, room)
  if #lines == 1 or #lines > MOST_LINES then return end
  row.nodes = {}
  for k, pieces in ipairs(lines) do
    row.nodes[k] = {n = G.UIT.R, config = {align = c.align or 'cm'}, nodes = pieces}
  end
end

--Texts in a row, broken at their spaces into lines no wider than the room.
break_line = function(nodes, room)
  local lines, line, line_w = {}, {}, 0
  for _, node in ipairs(nodes) do
    local t = node.config
    for word in t.text:gmatch('%s*%S+%s*') do
      local word_w = portrait_text_width(word:gsub('%s+$', ''), t.scale or 1, t.lang)
      if line[1] and line_w + word_w > room then
        lines[#lines + 1], line, line_w = line, {}, 0
        word = word:gsub('^%s+', '')
      end
      local last = line[#line]
      if last and last.of == t then
        last.config.text = last.config.text .. word
      else
        local piece = {}
        for key, value in pairs(t) do piece[key] = value end
        piece.text = word
        line[#line + 1] = {n = G.UIT.T, config = piece, of = t}
      end
      line_w = line_w + portrait_text_width(word, t.scale or 1, t.lang)
    end
  end
  lines[#lines + 1] = line
  for _, pieces in ipairs(lines) do
    for _, piece in ipairs(pieces) do piece.of = nil end
  end
  return lines
end

--A boss's rule is written in lines for a computer's column. Where one of them is too long for a
--phone's, all of it is broken anew: one by one they left a single word on a line of its own.
function portrait_flow_lines(rows)
  local all, long, room = {}, false, nil
  for k, row in ipairs(rows) do
    room = row.config.maxw / small_letters()
    local w = 0
    for _, node in pairs(row.nodes) do
      local t = node.config
      if node.n ~= G.UIT.T or type(t.text) ~= 'string' and not (k == 1 and t.func) then return rows end
      if t.text then
        w = w + portrait_text_width(t.text, t.scale or 1, t.lang)
        all[#all + 1] = node
      end
    end
    long = long or 0.87 * w > room
    local last = all[#all]
    if last and rows[k + 1] then last.config.text = last.config.text .. ' ' end
  end
  if not long then return rows end
  local prefix = rows[1].nodes[1].config.func and rows[1].nodes[1]
  local flowing = {}
  for k, pieces in ipairs(break_line(all, room)) do
    if k == 1 and prefix then table.insert(pieces, 1, prefix) end
    flowing[k] = {n = G.UIT.R, config = {align = 'cm', maxw = rows[1].config.maxw}, nodes = pieces}
  end
  return flowing
end

--Hands and Discards at the side have the same width, enough for one of them: "Изхвърляния" was
--on two lines, its number lower than the other, beside a "Ръце" with room to spare.
local function share_width(def)
  local hands, discards
  for _, node in ipairs(def.nodes or {}) do
    local c = node.config or {}
    if c.id == 'hud_hands' then hands = node elseif hands and not discards and c.minw == hands.config.minw then discards = node end
  end
  if not discards then return end
  local label, value, long = hands.nodes[1], hands.nodes[2], discards.nodes[1]
  local t, u = label and label.nodes and label.nodes[1].config, long and long.nodes and long.nodes[1].config
  if not (t and u and value and type(t.text) == 'string' and type(u.text) == 'string' and label.config.maxw and long.config.maxw) then return end
  local function needs(c) return portrait_text_width(c.text, c.scale or 1, c.lang) * small_letters() + 0.05 end
  local moves = math.min(needs(u) - long.config.maxw, label.config.maxw - math.max(needs(t), 0.8))
  if moves <= 0 then return end
  hands.config.minw, discards.config.minw = hands.config.minw - moves, discards.config.minw + moves
  label.config.maxw, long.config.maxw = label.config.maxw - moves, long.config.maxw + moves
  value.config.minw = (value.config.minw or 0) - moves
end

--Something in the open menu has been put in place of another: it gets its size with the rest.
function portrait_measure_menu()
  if type(G.OVERLAY_MENU) == 'table' then unmeasured[G.OVERLAY_MENU] = true end
end

--The lines a button's label is written in: each was shrunk into the button on its own, so that
--of "Постави / код" the first was half as large as the second. Those the game writes smaller stay so.
local function label_lines(node, lines)
  lines = lines or {}
  local t = node.nodes and #node.nodes == 1 and node.nodes[1].n == G.UIT.T and node.nodes[1].config
  if t and type(t.text) == 'string' and not t.ref_value then
    local w = portrait_text_width(t.text, t.scale or 1, t.lang) * small_letters()
    lines[#lines + 1] = {text = t, fits = node.config and node.config.maxw and w > 0 and node.config.maxw / w or 1}
  end
  for _, child in pairs(node.nodes or {}) do label_lines(child, lines) end
  return lines
end

local function even_lines(button)
  local fits, count = {}, {}
  local lines = label_lines(button)
  for _, line in ipairs(lines) do
    local scale = line.text.scale or 1
    fits[scale], count[scale] = math.min(fits[scale] or 1, line.fits), (count[scale] or 0) + 1
  end
  for _, line in ipairs(lines) do
    local scale = line.text.scale or 1
    if count[scale] > 1 and fits[scale] < 1 and fits[scale] > 0.6 then line.text.scale = scale * fits[scale] end
  end
end

--One whose words go on in a second line is high enough for both.
local function high_enough(button)
  local h, broken = 0.22, false
  for _, line in ipairs(label_lines(button)) do
    local t = line.text
    h = h + (t.portrait_lines or 1) * (t.scale or 1) * line_height(t.lang and t.lang.font or G.LANG.font) * small_letters()
    broken = broken or t.portrait_lines
  end
  if broken then button.config.minh = math.max(button.config.minh or 0, h) end
end

--What a box is made from, put right for a phone before it is made. The text of Play, Discard
--and a pack's Skip is at the top of the button, to leave room for a gamepad's sign under it.
local function put_right(def, widest)
  local swatch, note = def.nodes and def.nodes[1], def.nodes and def.nodes[2]
  if note and not def.nodes[3] and swatch and swatch.n == G.UIT.C and swatch.config.colour and not next(swatch.nodes or {}) and note.n == G.UIT.T then
    -- What a colour stands for, beside a patch of it: one line, however long.
    def.nodes[2] = {n = G.UIT.C, config = {minw = 0.2}, nodes = {}}
    def.nodes[3] = {n = G.UIT.C, config = {align = 'cm', maxw = (widest or 9.4) - 1}, nodes = {note}}
  end
  local c = def.config
  if c and c.button and c.align == 'tm' then c.align = 'cm' end
  -- A mod's switch can be a third of the game's own (the one of Cartomancer over Rank and Suit).
  if c and c.button == 'toggle_button' and c.minw < 0.4 then portrait_size_switch(def, 0.4) end
  if not G.F_PORTRAIT then
    share_width(def)
    if c and c.id == 'hand_level' then c.scale = 1.25 * c.scale end
  end
  if c and c.button then even_lines(def) end
  in_lines(def, widest)
  for _, node in pairs(def.nodes or {}) do put_right(node, widest) end
  if c and c.button then high_enough(def) end
end

-- ===========================================================================
-- What mods lay out for a wide screen
-- ===========================================================================

--Upright there is no room for a page beside a column of its tabs (Cartomancer has its settings
--so, and its pages of blinds). They go in rows over it, and names written up the side across.
local function tabs_above(def, room)
  local column, page = def.nodes and def.nodes[1], def.nodes and def.nodes[2]
  if not (column and page) or def.nodes[3] or column.n ~= G.UIT.C or page.n ~= G.UIT.C then return end
  local tabs, widest = {}, 0
  for k, row in ipairs(column.nodes or {}) do
    local tab = row.n == G.UIT.R and row.nodes and not row.nodes[2] and row.nodes[1]
    local button = tab and tab.n == G.UIT.C and tab.nodes and tab.nodes[1]
    local c = button and button.config
    local label = button and button.nodes and button.nodes[1] and button.nodes[1].config
    if not (c and c.button and c.choice and c.minh and label and label.minw) then return end
    if c.minh > label.minw then
      local w = c.minh
      c.minh = label.minw
      for _, line in ipairs(button.nodes) do
        line.config.minw, line.config.maxw = w, w - 0.2
        for _, name in ipairs(line.nodes) do name.config.vert = nil end
      end
    end
    tabs[k], widest = tab, math.max(widest, label.minw)
  end
  if not tabs[2] then return end
  local beside, rows = math.max(2, math.floor(room / (widest + 0.4))), {}
  for k, tab in ipairs(tabs) do
    local at = math.ceil(k / beside)
    -- The mark of the open one is on its left.
    rows[at] = rows[at] or {n = G.UIT.R, config = {align = 'cm', padding = 0.05}, nodes = {}}
    table.insert(rows[at].nodes, {n = G.UIT.C, config = {minw = 0.25}, nodes = {}})
    table.insert(rows[at].nodes, tab)
  end
  page.n, page.config.align = G.UIT.R, 'tm'
  rows[#rows + 1] = page
  def.nodes = {{n = G.UIT.C, config = {align = 'cm'}, nodes = rows}}
end

--A page made for a wide screen asks for its width whatever is in it, and all of the menu was made
--smaller for that. What is in it still gets what it needs.
local function no_wider(def, room)
  tabs_above(def, room)
  local c, sum, flame = def.config, 0, 0
  -- The darkness behind a menu is five screens wide.
  if c and c.minw and not c.button and c.minw < 2 * G.ROOM.T.w then c.minw = math.min(c.minw, room) end
  for _, node in pairs(def.nodes or {}) do
    no_wider(node, room)
    if node.n == G.UIT.C and node.config and node.config.minw then sum = sum + node.config.minw end
    for _, part in pairs(node.nodes or {}) do
      if part.config and part.config.func == 'flame_handler' then flame = part.config._h end
    end
  end
  -- Its flames were over what is above, now that it is under it and not beside it.
  if flame > 0 then c.minh, c.align = (c.minh or 0) + flame / 2, 'bm' end
  if sum <= room then return end
  for _, node in pairs(def.nodes) do
    if node.n == G.UIT.C and node.config and node.config.minw then node.config.minw = node.config.minw * room / sum end
  end
end

--Buttons a mod hangs over the row of jokers (Hide and Zoom of Cartomancer, over many) were too
--small for a finger. Upright they are as large as the gap between the deck and the consumables, lying
--down as the strip beside the table. A slider among them gets a row of its own; upright that is
--under them, between the counts, and it is there for it with no slider too: they stay in one place.
local SLIDER_ROW = 1
local function slider_below(def)
  for _, row in ipairs(def.nodes or {}) do
    local kept, slider = {}, nil
    for k = 1, table.maxn(row.nodes or {}) do
      local node = row.nodes[k]
      local bar = node and node.nodes and node.nodes[1]
      if bar and bar.config and bar.config.func == 'slider' then slider = node else kept[#kept + 1] = node or nil end
    end
    if slider and kept[1] then
      row.nodes = kept
      table.insert(def.nodes, {n = G.UIT.R, config = {align = 'cm'}, nodes = {slider}})
      return
    end
  end
end

local function seat_controls(box)
  local x, room, long
  if G.F_PORTRAIT then
    local left, right = G.deck, G.consumeables
    if left.T.x > right.T.x then left, right = right, left end
    x = left.T.x + left.T.w + 0.1
    room, long = right.T.x - x, right.T.x + right.T.w - x
    each_node(right.children.area_uibox and right.children.area_uibox.UIRoot, function(node)
      if node.UIT == G.UIT.T then long = math.min(long, node.T.x - 0.15 - x) end
    end)
  else
    x = G.consumeables.T.x + G.consumeables.T.w + 0.25
    room = math.min(3.6, portrait_screen_edges() - x - 0.15)
    long = room
  end
  if room < 2.6 then return end
  local rows = box.UIRoot.children
  local from, to = math.huge, 0
  for _, button in ipairs(rows[1].children) do
    from, to = math.min(from, button.T.x), math.max(to, button.T.x + button.T.w)
  end
  local size = math.min(2, room / (to - from))
  rows[1].config.align = 'cl'
  local slider = rows[2] and rows[2].children[1]
  if slider then
    local bar, fill = slider.children[1], slider.children[1].children[1].config
    local w = long / size - 0.2
    fill.w = fill.w * w / fill.ref_table.w
    slider.config.minw, bar.config.minw, fill.ref_table.w = w, w, w
  end
  apply(box, size, 1, 1, lowest_line('buttons'))
  local y = G.jokers.T.h + 0.35
  if G.F_PORTRAIT then y = -box.T.h - (slider and 0 or SLIDER_ROW) end
  box:set_alignment({type = 'tli', offset = {x = x - G.jokers.T.x, y = y}})
  settle(box)
end

--Under them, lying down, is where the card buttons of the app begin.
function portrait_controls_bottom()
  local bottom = G.consumeables.T.y + G.consumeables.T.h
  for _, box in pairs(G.jokers.children) do
    if box.portrait_controls and not box.REMOVED then bottom = math.max(bottom, box.T.y + box.T.h - 0.3) end
  end
  return bottom
end

--The page a menu opens at is made before the menu.
local first_page = false
local tabs_of = create_tabs
function create_tabs(args)
  local before = first_page
  first_page = true
  local tabs = tabs_of(args)
  first_page = before
  return tabs
end

--The game does without a config in what a mod writes; what is above looks into all of them.
local function with_configs(def)
  def.config = def.config or {}
  for _, node in pairs(def.nodes or {}) do with_configs(node) end
end

local box_init = UIBox.init
function UIBox:init(args)
  local c = args.config
  if args.definition then with_configs(args.definition) end
  if G.F_PORTRAIT and G.ROOM and (first_page or G.OVERLAY_MENU == true or G.OVERLAY_MENU and c and not c.major) then
    no_wider(args.definition, (G.ROOM.T.w - 1.5) / portrait_size('menus'))
  end
  local on_jokers = (G.F_PORTRAIT or G.F_MOBILE_UI) and c and c.parent and c.parent == G.jokers and not c.major
  if on_jokers then slider_below(args.definition) end
  if (G.F_PORTRAIT or G.F_MOBILE_UI) and c and c.parent and c.parent.is and Card and c.parent:is(Card) and c.instance_type ~= 'POPUP' then
    let_words_be(args.definition)
  elseif (G.F_PORTRAIT or G.F_MOBILE_UI) and args.definition and G.LANG then
    -- G.OVERLAY_MENU is just true while a menu is being made.
    put_right(args.definition, G.F_PORTRAIT and G.OVERLAY_MENU == true and (G.ROOM.T.w - 1.5) / portrait_size('menus') or nil)
  end
  box_init(self, args)
  if not (c and G.SETTINGS and G.ROOM and G.ROOM.T and self.UIRoot) then return end
  local parent = c.parent
  if on_jokers and has_button(self.UIRoot) then
    self.portrait_controls = true
    seat_controls(self)
  elseif c.instance_type == 'POPUP' then
    size_description(self)
  elseif parent and parent.UIBox and parent.UIBox.portrait_sized and parent.UIBox.config and parent.UIBox.config.instance_type == 'POPUP' then
    -- What else a description explains, beside it.
    apply(self, parent.UIBox.portrait_sized.size, 1, 1, parent.UIBox.portrait_sized.line)
    settle(self)
  elseif parent and parent.is and Card and parent:is(Card) then
    size_card_buttons(self)
  elseif parent and parent.is and Card_Character and parent:is(Card_Character) then
    size_speech(self)
  elseif parent and parent.UIBox and parent.UIBox.portrait_owner and parent.UIBox.portrait_owner.portrait_sized then
    size_inner(self, parent.UIBox.portrait_owner)
  elseif parent and type(G.OVERLAY_MENU) == 'table' and parent == G.OVERLAY_MENU.UIRoot then
    unmeasured[G.OVERLAY_MENU] = true
  end
end

-- ===========================================================================
-- The table
-- ===========================================================================

--The room taken by what is in a panel: the blinds' own box is as wide as the hand,
--and their columns, like the score panel lying down, run on past the screen.
local function extent(box)
  local left, right, top, bottom = math.huge, 0, math.huge, 0
  each_node(box.UIRoot, function(node)
    -- What is in it, not the place itself: a column of the blinds goes on under the screen.
    local held = node.config.object
    if #node.children > 0 and not node.config.button or held and held.UIRoot then return end
    left, right = math.min(left, node.T.x), math.max(right, node.T.x + node.T.w)
    top, bottom = math.min(top, node.T.y), math.max(bottom, node.T.y + node.T.h)
  end)
  return right - left + 0.5, bottom - math.min(top, bottom), bottom
end
--From the top of the panel to the end of what is in it.
function portrait_panel_height(box) return select(3, extent(box)) - box.UIRoot.T.y end

--The cards in a pack are what there is to read there, and upright they were the
--size of those on the shelves, with half the screen empty: they take its width,
--a full pack overlapping a little like the hand. The words under them grow too.
function portrait_size_pack(area)
  if not (G.F_PORTRAIT and area == G.pack_cards) or area.portrait_card_size then return end
  local place = area.role and area.role.major
  local box = place and place.UIBox
  if not box then return end
  local _, frame_w = portrait_frame()
  local cards = math.max(area.config.card_limit, 1)
  local size = math.max(1, math.min(1.4, 1.12 * frame_w / (cards * area.card_w)))
  area.portrait_card_size = size
  area.T.w = math.min(frame_w, cards * area.card_w * size)
  area.T.h, area.card_w = area.T.h * size, area.card_w * size
  place.config.portrait_own_size = true
  size_box(box, portrait_size('table'), function(b) return extent(b) / frame_w end, false, lowest_line('table'))
  settle(box)
end

--Blind select and the shop. Upright they take the whole width even at 100, for
--there is nothing beside them.
function portrait_size_panel(box, top)
  local want = portrait_size('table')
  local _, frame_w = portrait_frame()
  -- Lying down, from the score panel to the deck.
  local room_w = G.F_PORTRAIT and frame_w or G.hand.T.w + 0.4
  box.portrait_top = top or box.portrait_top
  local room_h = G.F_PORTRAIT and portrait_screen_bottom() - 0.1 - portrait_shelf_floor()
    or screen_h() - G.ROOM.T.y - box.portrait_top - 0.8
  box.portrait_made_w = box.portrait_made_w or extent(box)
  if G.F_PORTRAIT then want = math.max(want, room_w / box.portrait_made_w) end
  if want == 1 and not box.portrait_sized then return end
  size_box(box, want, function(b)
    local w, h = extent(b)
    return math.max(w / room_w, (G.F_PORTRAIT and portrait_panel_height(b) or h) / room_h)
  end, false, lowest_line('table'), nil, 0.8)
end

--Lying down the bar has the width of the hand, and what is left under it.
function portrait_size_bar(box)
  local want = portrait_size('buttons')
  if want == 1 and not box.portrait_sized then return end
  -- As far as the deck on one side, and as much on the other.
  local room_w = 2 * (G.deck.T.x - 0.8 - G.hand.T.x - G.hand.T.w / 2)
  local room_h = screen_h() - G.ROOM.T.y - (G.TILE_H - 1.9 + portrait_bar_gap())
  size_box(box, want, function(b) return math.max(b.T.w / room_w, b.T.h / room_h) end)
end

--What is left in the deck, while a finger is on it: numbers a millimetre and a half high in
--thirteen columns. Upright it takes the whole width, its numbers more of their columns, and its
--rows are as high as the suits' beside them.
function portrait_deck_preview(def)
  if not (G.F_PORTRAIT or G.F_MOBILE_UI) then return def end
  local panel = def.nodes[1]
  local function larger(node, by)
    local c = node.config
    if node.n == G.UIT.T and c.scale < 0.45 then c.scale = math.min(by * c.scale, 0.54) end
    for _, child in pairs(node.nodes or {}) do larger(child, by) end
  end
  for i, column in ipairs(panel.nodes[1].nodes) do
    column.config.padding = 0.04
    for k, row in ipairs(column.nodes) do
      larger(row, (i == 2) == (k > 1) and 1.8 or 1.45)
      row.config.minh = k == 1 and 1.1 or 0.68
    end
  end
  -- Under them, why the numbers can be other ones.
  for k = 2, 3 do
    local note = panel.nodes[k] and panel.nodes[k].nodes
    -- Lying down there is no height for a second line.
    if note then larger(note[2], G.F_PORTRAIT and 1.45 or 1.2) end
  end
  return def
end
function portrait_size_deck_preview(box)
  if not (G.F_PORTRAIT or G.F_MOBILE_UI) then return end
  local want, _, room_w = portrait_size('table'), portrait_frame()
  -- Between the jokers' count and the hand, which goes down for it.
  local over, hand_y, top = 0.6, G.TILE_H - G.hand.T.h, G.jokers.T.y + G.jokers.T.h + portrait_count_height() + 0.05
  if G.F_PORTRAIT then want, over, hand_y, top = 2, 0.35, portrait_hand_rest_y(), portrait_shelf_floor() end
  box.alignment.offset.y = -over
  apply(box, math.max(0.9, math.min(want, room_w / box.T.w, (hand_y - over - top) / box.T.h)), 1)
  settle(box)
end

--"5/5" under a row of cards. It grows as far as the score panel, and what is under the row
--keeps clear of it (portrait_count_height).
local function count_line() return lowest_line('table') * portrait_table_size() / portrait_size('table') end
function portrait_size_count(box)
  if G.F_MOBILE_UI then apply(box, 1, portrait_table_size(), 1, count_line()) end
end
function portrait_count_height()
  local font = G.LANG and G.LANG.font
  if not (font and font.FONT) then return 0.4 end
  local h = (G.F_PORTRAIT and 0.42 or 0.3) * line_height(font) -- as cardarea.lua has it
  return 0.08 + (G.F_MOBILE_UI and math.max(h * portrait_table_size() * small_letters(), count_line()) or h)
end

--The words over a card, "+7" the largest of them, in one line.
function portrait_popup_height()
  local font = G.LANG and G.LANG.font
  return portrait_size('popups') * (font and font.FONT and line_height(font) or 0.75) + 0.06
end

--A row of the round's end has its words on the left and its dollars on the right.
--Upright its panel has the whole width and more height than it needs.
function portrait_eval_size() return math.min(portrait_size('table') * (G.F_PORTRAIT and 1.2 or 1), 1.5) end

--Lying down the score panel is the game's own, as high as the screen, and grows
--into the empty strip on its left. Its numbers keep the sizes the game gives them.
--Upright the panels are built to the size (portrait_layouts.lua).
local function size_score_panel(box, room_w, room_h, want)
  each_node(box.UIRoot, function(node)
    local c = node.config
    if node.UIT == G.UIT.O or node.UIT == G.UIT.T and (c.func and c.func ~= 'set_button_pip' or c.ref_value) then c.portrait_own_size = true end
  end)
  return size_box(box, want, function(b)
    -- The panel itself is as high as the screen, whatever is in it.
    local h = b.T.h
    if b == G.HUD then h = select(2, extent(b)) end
    return math.max(b.T.w / room_w, h / room_h)
  end, true, lowest_line('table'))
end

function portrait_size_HUD()
  local hud, want = G.HUD, portrait_size('table')
  if want == 1 and not hud.portrait_sized then return end
  hud.portrait_made_w = hud.portrait_made_w or hud.T.w
  size_score_panel(hud, hud.portrait_made_w + math.max(0, G.ROOM.T.x - 0.9), screen_h() - 0.4, want)
  hud.alignment.offset.x = -0.7 - (hud.T.w - hud.portrait_made_w)
  hud:align_to_major()
  local sized = hud.portrait_sized
  G.HUD_blind.portrait_made_w = G.HUD_blind.portrait_made_w or G.HUD_blind.T.w
  local place = hud:get_UIE_by_ID('row_blind')
  size_score_panel(G.HUD_blind, G.HUD_blind.portrait_made_w * sized.size * sized.wide, place.T.h, sized.size * sized.words)
  -- The next blind's name can be longer, and made its panel wider than the one it is on.
  local name = G.HUD_blind:get_UIE_by_ID('HUD_blind_name')
  if name then name.config.func, name.config.fit_w = 'portrait_fit_text', place.T.w - 0.3 end
end

-- ===========================================================================
-- Settings > Accessibility
-- ===========================================================================

--A size was let go of, or something else that all sizes hang on has changed.
function portrait_sizes_changed()
  G:save_settings()
  if G.STAGE == G.STAGES.RUN and G.HUD then
    if G.F_PORTRAIT then portrait_rebuild_HUD() else portrait_size_HUD() end
    if G.buttons then rebuild_buttons_uibox() end
    if G.F_PORTRAIT then
      -- It puts the hand at rest; one held up for a choice would come up again only
      -- once the menu closes.
      local x, y = G.hand.VT.x, G.hand.VT.y
      pcall(set_screen_positions)
      G.hand.VT.x, G.hand.VT.y = x, y
    end
    for _, panel in pairs({shop = G.shop, blinds = G.blind_select}) do
      if not panel.REMOVED then portrait_size_panel(panel) end
    end
    portrait_reflow_panels()
    -- What is for sale has its buttons made already.
    for _, area in pairs({jokers = G.shop_jokers, vouchers = G.shop_vouchers, packs = G.shop_booster}) do
      for _, card in ipairs(area.cards or {}) do
        for _, child in pairs(card.children) do
          if child.UIRoot and child.config.instance_type ~= 'POPUP' then size_card_buttons(child) end
        end
      end
    end
  end
  portrait_refresh_settings()
end

--Builds the open Settings page again.
function portrait_refresh_settings()
  if not (G.OVERLAY_MENU and portrait_settings_tab) then return end
  G.E_MANAGER:add_event(Event({blockable = false, blocking = false, timer = 'REAL', func = function()
    if G.OVERLAY_MENU and G.OVERLAY_MENU:get_UIE_by_ID('tab_contents') then G.FUNCS.settings(nil, true) end
    return true
  end}))
end

--A foldable opened or closed: what is on the screen was built for the other room, and is
--built again once the new one has settled (the phone gets there in a few steps).
local room_was, room_changed
local function follow_the_room()
  local room, now = G.ROOM and G.ROOM.T, love.timer.getTime()
  if not (G.F_PORTRAIT and room) then room_was = nil return end
  if room_was and math.max(math.abs(room.w - room_was.w), math.abs(room.h - room_was.h)) > 0.3 then room_changed = now end
  if room_changed == now or not room_was then room_was = {w = room.w, h = room.h} end
  if not room_changed or now - room_changed < 0.25 or G.screenwipe then return end
  room_changed = nil
  if G.STAGE == G.STAGES.RUN and G.HUD then
    portrait_sizes_changed()
    if G.OVERLAY_MENU then unmeasured[G.OVERLAY_MENU] = true end
  elseif G.STAGE == G.STAGES.MAIN_MENU and G.MAIN_MENU_UI then
    G.E_MANAGER:clear_queue()
    G:delete_run()
    G:main_menu()
  end
end

--While the finger is on a slider its size goes in steps of five and only the
--sample follows it; the rest of the game is sized once, when it is let go.
local size_held = false
G.FUNCS.portrait_size_slides = function(slider)
  local sizes, name = slider.ref_table, slider.ref_value
  sizes[name] = math.floor(sizes[name] / 5 + 0.5) * 5
  slider.text = tostring(sizes[name])
  size_held = true
end

local update = Game.update
function Game:update(dt)
  update(self, dt)
  follow_the_room()
  if size_held and not G.CONTROLLER.is_cursor_down then
    size_held = false
    portrait_sizes_changed()
  end
  for box in pairs(unmeasured) do
    unmeasured[box] = nil
    if box == G.OVERLAY_MENU then
      portrait_size_menu(box)
      portrait_fit_overlay(box)
    elseif not box.REMOVED then
      box:recalculate()
    end
  end
end

--A line as large as a description's, whatever the size of the menu it is in.
local SAMPLE = 0.32
G.FUNCS.portrait_sample = function(e)
  local scale = SAMPLE * G.LANG.font.DESCSCALE * (G.F_MOBILE_UI and 1.5 or 1) * portrait_size('texts')
  if math.abs(e.config.scale - scale) < 0.001 then return end
  e.config.scale = scale
  if e.UIBox.UIRoot then e.UIBox:recalculate() end
end

function portrait_accessibility_tab()
  local own = sizes()
  local function size_slider(name)
    return create_slider({label = portrait_text(name), label_scale = 0.4, w = 5, h = 0.5, ref_table = own, ref_value = name,
      min = PORTRAIT_SIZE_MIN, max = PORTRAIT_SIZE_MAX, callback = 'portrait_size_slides'})
  end
  local sample = {n=G.UIT.R, config={align = "cm", minh = SAMPLE * 1.5 * PORTRAIT_SIZE_MAX / 100}, nodes={
    {n=G.UIT.C, config={align = "cm", padding = 0.08, r = 0.1, colour = G.C.UI.BACKGROUND_WHITE}, nodes={
      {n=G.UIT.T, config={text = '+4 ' .. localize('k_mult'), scale = 0.3, colour = G.C.UI.TEXT_DARK, func = 'portrait_sample', portrait_own_size = true}},
    }},
  }}
  local toggles = {
    create_toggle({label = portrait_text('readable'), ref_table = G.SETTINGS, ref_value = 'readabletro', callback = G.FUNCS.portrait_readable_changed}),
    create_toggle({label = portrait_text('picker'), ref_table = G.SETTINGS, ref_value = 'portrait_picker',
      callback = function() if G.F_PORTRAIT then portrait_sizes_changed() end end}), -- the hand makes room for them
    create_toggle({label = localize('b_high_contrast_cards'), ref_table = G.SETTINGS, ref_value = 'colourblind_option', callback = G.FUNCS.refresh_contrast_mode}),
    create_toggle({label = localize('b_reduced_motion'), ref_table = G.SETTINGS, ref_value = 'reduced_motion'}),
  }
  local rows = {size_slider('menus'), size_slider('texts'), size_slider('popups'), size_slider('buttons'), size_slider('table')}
  if G.F_PORTRAIT then
    table.insert(rows, 3, sample)
    for _, toggle in ipairs(toggles) do rows[#rows + 1] = toggle end
  else
    -- Lying down there is no height for all of them in one column.
    table.insert(toggles, 1, sample)
    rows = {
      {n=G.UIT.C, config={align = "cm", padding = 0.05}, nodes=rows},
      {n=G.UIT.C, config={align = "cm", padding = 0.05}, nodes=toggles},
    }
  end
  return {n=G.UIT.ROOT, config={align = "cm", padding = 0.05, colour = G.C.CLEAR}, nodes=rows}
end
