--The layout styles (Options > Settings > Game > Layout, see portrait_layout in
--portrait_config.lua), applied on the spot, mid-run too.
--
--All of them follow the same rules, which is what keeps them tidy:
--  * One column. The HUD, both card shelves, the hand, the score line and the
--    buttons share one width W and one left edge (portrait_frame).
--  * Three text sizes: labels (L), values (V), and the large numbers the game
--    sizes itself (round score, chips x mult, the blind's target).
--  * One surface: dark rounded panels on the felt, tiles in the blind colour.
--  * The space a tall phone leaves over is shared out evenly between the card
--    shelves and the stage (portrait_place_areas), never left in one hole.
--
--  Classic    The game's own order. The blind on the left, the round score and
--             the hand on the right, what a run counts in a row under them,
--             and Run Info and Options below the panel, where the player puts
--             them. Play, Sort and Discard under the hand.
--  One-Thumb  A short HUD (blind, round score, ante, round, money). Above the
--             hand, a score line: hands left, the hand you are playing with
--             its chips x mult, discards left. Under the hand, Discard and
--             Play as the two biggest targets, Options and Sort below them.
--  Focus      A full-width HUD read top to bottom: the blind and its target,
--             the round score with a bar filling towards the target, the hand
--             with chips x mult, then the five run stats. Nothing repeats it
--             above the cards; one flat bar under the hand.
--
--Every builder keeps the element ids the game and Steamodded look up
--(hand_chips, chip_UI_count, row_blind, row_blind_bottom, run_info_button,
--HUD_blind_count, ...). Elements One-Thumb moves into its score line are found
--through G.HUD as before (see UIBox:get_UIE_by_ID below).

local L_BASE, V_BASE = 0.44, 0.62
local L, V = L_BASE, V_BASE
--The player's sizes (portrait_sizes.lua): T for the panels' text and what
--holds it, B the label size of the button bar. Widths stay the frame's.
local T, B = 1, L_BASE
local DOCK_H = 1.46 -- the hand's name over its chips x mult
local DOCK_COMPACT_H = 1.2 -- the same, no taller than the tiles (a short room)
local DOCK_GAP = 0.95 -- room for a selected card's lift between hand and score line

--Labels are sized for the English font. A language whose font draws a
--shorter line (Russian's Noto: a tenth shorter) gets its labels grown to
--match, never shrunk.

--A short room (a tablet, an opened foldable) has the width for larger text but
--not the height: there the panels and the bar stop growing earlier. From the height
--where a layout fits only as it is, to the one where it can grow whole.
--A language whose words need a second line can need more: what does not fit once it is
--placed gives up some of that growth (portrait_place_areas).
local GROWS_FROM, GROWS_WHOLE = {classic = 20, one_thumb = 22.3, focus = 20.8}, 26
local growth, growth_for = 1, nil
local function room_for(size, most)
  local h, least = G.ROOM and G.ROOM.T and G.ROOM.T.h or 27, GROWS_FROM[portrait_layout()]
  local sizes = portrait_sizes()
  local now = table.concat({portrait_layout(), h, G.SETTINGS.language, sizes.table, sizes.buttons, tostring(G.F_SWIPE_ONLY)}, ' ')
  if now ~= growth_for then growth_for, growth = now, 1 end
  return math.min(size, 1 + growth * (most - 1) * math.max(0, math.min(1, (h - least) / (GROWS_WHOLE - least))))
end

--Play and Discard of each bar, with the row under them in One-Thumb.
local BAR_H = {classic = 2.2, one_thumb = 1.7 + 0.72, focus = 1.55}
function portrait_button_size()
  return room_for(portrait_size('buttons'), 1.6)
end

--The panels' size, as far as the layout has height for it.
function portrait_table_size()
  return G.F_PORTRAIT and room_for(portrait_size('table'), 1.25) or math.min(portrait_size('table'), 1.25)
end

local function fit_label_scale()
  local en, font = G.LANGUAGES['en-us'].font, G.LANG and G.LANG.font
  if not (font and font.FONT and en and en.FONT) then return end
  local function line(f) return f.FONT:getHeight() * f.FONTSCALE * f.TEXT_HEIGHT_SCALE end
  local label = L_BASE * math.max(1, math.min(1.2, line(en) / line(font)))
  T = portrait_table_size()
  L, V = label * T, V_BASE * T
  B = label * portrait_button_size()
end

--How far under the hand its bar starts: past the count, "8/8". Swipe Only's row begins with
--its cue, level with the count.
local BAR_GAP = 0.3
function portrait_bar_gap()
  if G.F_PORTRAIT and G.F_SWIPE_ONLY then return 0.02 end
  return (G.F_PORTRAIT or G.F_MOBILE_UI) and math.max(BAR_GAP, portrait_count_height()) or BAR_GAP
end

--How much taller than normal the bar is, with the count over it. The hand moves up by that.
function portrait_bar_growth()
  local h = BAR_H[portrait_layout()]
  if G.F_SWIPE_ONLY then return 0.72 * (portrait_button_size() - 1) end
  return h * (portrait_button_size() - 1) + portrait_bar_gap() - BAR_GAP
end

--Where every builder starts: the frame, and the label size for the language.
function portrait_frame()
  fit_label_scale()
  local rw = (G.ROOM and G.ROOM.T and G.ROOM.T.w) or 11.6
  local W = math.min(rw - 0.5, 11.4)
  return (rw - W) / 2, W
end

--Re-lays out the box an element is in, once that box is built. The game
--runs element funcs during the box's first layout too; a relayout from there
--initialised its elements twice, so they stayed in G.MOVEABLES after the box
--was removed and kept moving (and crashed, once what they hung off was gone).
function portrait_relayout(e)
  if e.T and e.UIBox and e.UIBox.UIRoot and e.UIBox.UIRoot.T then e.UIBox:recalculate() end
end

local function en_font() return G.LANGUAGES['en-us'].font end
local function light() return G.C.UI.TEXT_LIGHT end

local function text(str, scale, colour)
  return {n=G.UIT.T, config={text = str, scale = scale, colour = colour or light(), shadow = true}}
end

--DynaText applies maxw once, when it is made. A counter that grows later
--(money in the billions, naneinf, a long boss name) would push its tile and
--the whole HUD past the frame, so the counters here shrink to fit_w as they
--grow and return to their size when they shorten.
local function fit_dynatext(e)
  local obj = e.config.object
  if not (obj and obj.config and obj.config.W and obj.scale and obj.scale > 0 and e.config.fit_w) then return end
  local base = e.config.fit_base or obj.scale
  e.config.fit_base = base
  local natural = obj.config.W * base / obj.scale
  local want = natural > e.config.fit_w and base * e.config.fit_w / natural or base
  if math.abs(want - obj.scale) > 0.002 then
    portrait_rescale_text(obj, want)
    -- Lay the box out again only when the text's width really moved: with
    -- Talisman's big numbers the game re-sets these counters every frame, and
    -- a relayout of the whole HUD each frame slowed play to a crawl.
    if not e.config.fit_last_w or math.abs(e.config.fit_last_w - obj.config.W) > 0.01 then
      e.config.fit_last_w = obj.config.W
      portrait_relayout(e)
    end
  end
end
G.FUNCS.portrait_fit_text = fit_dynatext

--A mod that changes a counter lays the panel out itself, before the counter is fitted (Amulet's
--ante of 1e9), and the game then made the whole tile smaller, for good.
local recalculate = UIBox.recalculate
function UIBox:recalculate()
  if self == G.HUD and G.F_PORTRAIT then
    local function fit(node)
      if node.config.fit_w then fit_dynatext(node) end
      for _, child in ipairs(node.children) do fit(child) end
    end
    fit(self.UIRoot)
  end
  local w, h = self.T.w, self.T.h
  recalculate(self)
  -- A menu is laid out from its corner. Amulet's, up while it counts, is made larger and then grows
  -- with its numbers: it was off to the right, and nothing else moves until the count is over.
  local x, y = (w - self.T.w) / 2, (h - self.T.h) / 2
  if self == G.OVERLAY_MENU and self.alignment.type == 'cm' and math.abs(x) + math.abs(y) > 0.01 then
    for _, at in ipairs({self.T, self.VT, self.role.offset}) do at.x, at.y = at.x + x, at.y + y end
    recalculate(self)
  end
end

--The game's own counter funcs size their text on every change; these run
--them first and fit what they made.
--With fixed, the text keeps its own size and only the fit shrinks it. The
--game shrinks these for its own narrow panel: chips and mult by their digits
--(99,999,999,999 to a third), a hand's name by its length in bytes, three per
--character in Japanese or Chinese ("ストレートフラッシュ" to a third too).
local function fitted(func, fixed)
  return function(e)
    local obj = e.config.object
    local before = obj and obj.scale
    if fixed and obj and not e.config.own_scale then e.config.own_scale = obj.scale end
    G.FUNCS[func](e)
    if obj and obj.scale ~= before then
      e.config.fit_base = fixed and e.config.own_scale or obj.scale
    end
    fit_dynatext(e)
  end
end
G.FUNCS.portrait_hand_chip_UI_set = fitted('hand_chip_UI_set', true)

--The round score is the number the whole round is about; these styles show
--it larger than chip_UI_set's size (config.scale_mult), sized the same way,
--and never wider than config.fit_w: the digit count alone did not hold it
--with Readabletro's wider digits (99,999,999,999 ran off the screen).
G.FUNCS.portrait_chip_UI_set = function(e)
  local before = G.GAME.chips_text
  G.FUNCS.chip_UI_set(e)
  if G.GAME.chips_text ~= before or not e.config.scaled then
    local scale = math.min(0.8, scale_number(G.GAME.chips, 1.1)) * (e.config.scale_mult or 1)
    if e.config.fit_w then
      local font = (e.config.lang or G.LANG).font
      local w = font.FONT:getWidth(tostring(G.GAME.chips_text)) * font.squish * font.FONTSCALE / G.TILESIZE
      if w > 0 then scale = math.min(scale, e.config.fit_w / w) end
    end
    e.config.scaled = true
    if math.abs(scale - (e.config.scale or 0)) > 0.002 then
      e.config.scale = scale
      portrait_relayout(e)
    else
      e.config.scale = scale
    end
  end
end
G.FUNCS.portrait_hand_mult_UI_set = fitted('hand_mult_UI_set', true)
G.FUNCS.portrait_hand_text_UI_set = fitted('hand_text_UI_set', true)
-- Fixed too: at the game's size the total grew the score line into the played cards.
G.FUNCS.portrait_hand_chip_total_UI_set = fitted('hand_chip_total_UI_set', true)

local function count_text(ref_table, ref_value, colour, scale, id, prefix, fit_w)
  return {n=G.UIT.O, config={id = id, func = 'portrait_fit_text', fit_w = fit_w or 1.3, object = DynaText({string = {{ref_table = ref_table, ref_value = ref_value, prefix = prefix}}, font = en_font(), colours = {colour}, shadow = true, scale = scale})}}
end

local function stake_icon(size)
  return {n=G.UIT.O, config={w = size, h = size, object = get_stake_sprite(G.GAME.stake or 1, size), hover = true, can_collide = false}}
end

local function hgap(w) return {n=G.UIT.C, config={minw = w}, nodes={}} end
local function vgap(h) return {n=G.UIT.R, config={minh = h}, nodes={}} end

--Width a label takes in the current language's font, in room units.
local function text_w(str, scale)
  local font = G.LANG.font
  return font.FONT:getWidth(str) * font.squish * scale * font.FONTSCALE / G.TILESIZE
end

portrait_text_w = text_w

--Where a word is cut in two: near its middle, before a consonant and the vowel after it, as
--syllables begin ("Изхвър-ляния").
local VOWEL = {}
for c in ('aeiouyäöüáéíóúàèùâêîôûãõąęаеиоуъюяыэёіАЕИОУЪЮЯ'):gmatch('[%z\1-\127\194-\244][\128-\191]*') do VOWEL[c] = true end
local function cut_at(chars)
  local half = math.floor(#chars / 2)
  for off = 0, 3 do
    for _, k in ipairs({half + off, half - off}) do
      if not VOWEL[chars[k + 1]] and VOWEL[chars[k + 2]] then return k end
    end
  end
  return half
end

--A label wider than w goes on two lines rather than shrinking to nothing:
--split at the space nearest its middle ("Mise initiale", "Сортировать
--руку"), or, for one long word ("Weggooimogelijkheden"), hyphenated near its
--middle. What still overflows a line is shrunk by the row's maxw.
function portrait_label_lines(str, w, scale)
  if text_w(str, scale) <= w then return {str} end
  local best, best_d
  for pos in str:gmatch('()%s') do
    local d = math.abs(pos - #str / 2)
    if not best_d or d < best_d then best, best_d = pos, d end
  end
  if best then return {str:sub(1, best - 1), str:sub(best + 1)} end
  -- One word a little too long only shrinks a little; a hyphen is for the
  -- really long ones.
  if text_w(str, scale) <= w * 1.35 then return {str} end
  local chars = {}
  for _, c in utf8.chars(str) do chars[#chars + 1] = c end
  if #chars < 8 then return {str} end
  local k = cut_at(chars)
  return {table.concat(chars, '', 1, k) .. '-', table.concat(chars, '', k + 1)}
end

--A plain line broken at its spaces to fit room: some tooltips are one long line.
function portrait_wrap_text(str, scale, room, lang)
  local function text_w(words, size) return portrait_text_width(words, size, lang) end
  if text_w(str, scale) <= room then return {str} end
  local lines, line = {}, ''
  for word in str:gmatch('%S+') do
    local longer = line == '' and word or line .. ' ' .. word
    if line ~= '' and text_w(longer, scale) > room then
      lines[#lines + 1] = line
      line = word
    else
      line = longer
    end
  end
  if line ~= '' then lines[#lines + 1] = line end
  return lines
end

--The Credits are laid out for a desktop's width. Shrunk to a phone's, names came
--out 3 px tall, so on a phone a page keeps its text size: its blocks go one under
--the other, and a line too long for the page breaks at its spaces.
function portrait_credits_w()
  return G.ROOM.T.w - 1.4
end

--The size for a set of lines the Collabs page must not break: its legal text.
function portrait_credits_line_scale(lines, scale)
  local room = portrait_credits_w() - 2.4
  local widest = 0
  for _, line in ipairs(lines) do widest = math.max(widest, text_w(line, scale)) end
  return widest > room and scale * room / widest or scale
end

local function wrapped_row(row, room)
  local words, total = {}, 0
  for _, node in ipairs(row.nodes) do
    local c = node.config
    if node.n ~= G.UIT.T or type(c.text) ~= 'string' then return nil end
    total = total + text_w(c.text, c.scale)
    for word in c.text:gmatch('%S+') do
      words[#words + 1] = {text = word, scale = c.scale, colour = c.colour, shadow = c.shadow}
    end
  end
  if total <= room or #words < 2 then return nil end

  local lines, line, used = {}, {}, 0
  for _, word in ipairs(words) do
    local w = text_w(word.text .. ' ', word.scale)
    if used + w > room and #line > 0 then
      lines[#lines + 1] = line
      line, used = {}, 0
    end
    line[#line + 1] = word
    used = used + w
  end
  lines[#lines + 1] = line

  local rows = {}
  for _, words_in_line in ipairs(lines) do
    local nodes = {}
    for i, word in ipairs(words_in_line) do
      nodes[i] = {n=G.UIT.T, config={text = word.text .. (i < #words_in_line and ' ' or ''), scale = word.scale, colour = word.colour, shadow = word.shadow}}
    end
    rows[#rows + 1] = {n=G.UIT.R, config={align = 'cm', padding = 0}, nodes = nodes}
  end
  return rows
end

--How wide a part of a page comes out, from its text.
local function node_w(node)
  local c = node.config or {}
  if node.n == G.UIT.T then return type(c.text) == 'string' and text_w(c.text, c.scale) or 0 end
  if node.n == G.UIT.B then return c.w or 0 end
  local w = 0
  for _, child in ipairs(node.nodes or {}) do
    local cw = node_w(child)
    w = node.n == G.UIT.C and math.max(w, cw) or w + cw
  end
  -- A row of rows is as wide as its widest.
  if node.n == G.UIT.R and node.nodes and node.nodes[1] and node.nodes[1].n == G.UIT.R then
    w = 0
    for _, child in ipairs(node.nodes) do w = math.max(w, node_w(child)) end
  end
  return math.max(w + 2*(c.padding or 0), c.minw or 0)
end

--Columns side by side, too wide together, go in rows of as many as fit. They come
--in twos, a column of names and a column of what each one did, and stay that way.
local function regrouped_columns(row, room)
  local total, columns = 0, 0
  for _, child in ipairs(row.nodes) do
    if child.n == G.UIT.C then columns = columns + 1 elseif child.n ~= G.UIT.B then return nil end
    total = total + node_w(child)
  end
  if columns < 2 then return nil end
  if total <= room or #row.nodes < 2 then return nil end
  local kept = {}
  for _, child in ipairs(row.nodes) do
    if child.n == G.UIT.C then kept[#kept + 1] = child end
  end
  local rows, group, used = {}, {}, 0
  for i = 1, #kept, 2 do
    local w = node_w(kept[i]) + (kept[i + 1] and node_w(kept[i + 1]) or 0)
    if used + w > room and #group > 0 then
      rows[#rows + 1] = {n=G.UIT.R, config={align = 'tm', padding = 0.05}, nodes = group}
      group, used = {}, 0
    end
    group[#group + 1] = kept[i]
    group[#group + 1] = kept[i + 1]
    used = used + w
  end
  rows[#rows + 1] = {n=G.UIT.R, config={align = 'tm', padding = 0.05}, nodes = group}
  return rows
end

local function wrap_rows(node, room)
  if type(node) ~= 'table' or not node.nodes then return end
  if node.n == G.UIT.R and node.nodes[1] then
    local rows = wrapped_row(node, room) or regrouped_columns(node, room)
    if rows then
      node.nodes = rows
      if rows[1].nodes[1].n == G.UIT.T then return end
    end
  end
  for _, child in ipairs(node.nodes) do wrap_rows(child, room) end
end

function portrait_credits_page(build)
  return function(...)
    local page = build(...)
    local room = portrait_credits_w()
    page.config.minw = room
    page.config.padding = 0.12
    for _, block in ipairs(page.nodes) do
      if block.n == G.UIT.C then block.n = G.UIT.R end
      block.config.minw = room - 0.3
    end
    wrap_rows(page, room - 0.8)
    return page
  end
end

--The label itself when it fits on one line, else its lines (create_toggle
--takes either).
function portrait_label_text(str, w, scale)
  local lines = portrait_label_lines(str, w, scale)
  return #lines > 1 and lines or str
end

local function label_rows(str, w, scale, colour)
  local rows = {}
  for _, line in ipairs(portrait_label_lines(str, w, scale)) do
    rows[#rows + 1] = {n=G.UIT.R, config={align = "cm", maxw = w}, nodes={text(line, scale, colour)}}
  end
  return rows
end

--The box of a switch, w wide, and the mark in it.
function portrait_size_switch(box, w)
  local mark = box.nodes[1].config.object
  box.config.minw, box.config.minh = w, w
  mark.T.w, mark.T.h = 1.1 * w, 1.1 * w
end

--The switch a mod may have put in place of "Sort Hand" (Cartomancer's), of a finger's size.
local function sort_switch()
  local function button_in(node)
    if node.config and node.config.button then return node end
    for _, child in pairs(node.nodes or {}) do
      local found = button_in(child)
      if found then return found end
    end
  end
  local switch = button_in(portrait_sort_label(L))
  if switch then portrait_size_switch(switch, 0.55) end
  return switch
end

--"Sort Hand", with that switch beside it.
local function sort_label(w, scale, switch)
  local words = localize('b_sort_hand')
  switch = switch or sort_switch()
  if not switch then return label_rows(words, w, scale) end
  return {{n=G.UIT.R, config={align = "cm"}, nodes={
    {n=G.UIT.C, config={align = "cm"}, nodes=label_rows(words, w - 0.75, scale)}, {n=G.UIT.C, config={minw = 0.1}, nodes={}}, switch,
  }}}
end

--With Cartomancer a touch of the round score shows the best hand and the last one.
local function score_row(config)
  config.cart_hover_func = Cartomancer and Cartomancer.score_hover
  config.hover_align, config.hover_offset = 'bm', {x = 0, y = 0.1}
  return config
end

local LINE_H = 0.4 -- x T

--Label over value, in the blind colour. A row of tiles shares one height:
--tiles_h gives the height that fits the tallest label in it.
local function tile_lines(label, w)
  return label and #portrait_label_lines(label, w - 0.2, L) or 0
end

--Width a tile needs for its label at full size (on its lines, as split for w).
local function label_need(label, w)
  local need = 0
  for _, line in ipairs(portrait_label_lines(label, w - 0.2, L)) do need = math.max(need, text_w(line, L)) end
  return need + 0.25
end

local function most_lines(specs)
  local lines = 1
  for _, sp in ipairs(specs) do lines = math.max(lines, tile_lines(sp[1], sp[2])) end
  return lines
end

--The height of a row of tiles, and how many lines its labels have.
local function tiles_h(specs)
  local lines = most_lines(specs)
  return (0.6 + lines * LINE_H) * T + 0.08, lines
end

--lines: how many the longest label of the row has. The others keep that room too, so the
--values stand level.
local function tile(id, label, value_nodes, w, h, value_id, lines)
  local rows = label and {{n=G.UIT.R, config={align = "cm", minh = (lines or 1) * LINE_H * T}, nodes={{n=G.UIT.C, config={align = "cm"}, nodes=label_rows(label, w - 0.2, L)}}}} or {}
  rows[#rows + 1] = {n=G.UIT.R, config={id = value_id, align = "cm", minh = 0.5 * T}, nodes=value_nodes}
  -- minw is the inside; the padding brings the tile to exactly w.
  return {n=G.UIT.C, config={id = id, align = "cm", minw = w - 0.08, maxw = w - 0.08, minh = (h or 0.95) - 0.08, padding = 0.04, r = 0.1, colour = G.C.DYN_UI.BOSS_MAIN}, nodes=rows}
end

local function money_text(scale, maxw)
  return {n=G.UIT.O, config={id = 'dollar_text_UI', func = 'portrait_fit_text', fit_w = maxw, object = DynaText({string = {{ref_table = G.GAME, ref_value = 'dollars', prefix = localize('$')}}, maxw = maxw, colours = {G.C.MONEY}, font = en_font(), shadow = true, spacing = 2, bump = true, scale = scale})}}
end

local function ante_nodes(w)
  return {
    count_text(G.GAME.round_resets, G.GAME.round_resets.ante_disp and 'ante_disp' or 'ante', G.C.IMPORTANT, V, 'ante_UI_count', nil, math.max(0.7, w - 0.3 - text_w('/'..G.GAME.win_ante, L))),
    {n=G.UIT.T, config={text = "/", scale = L, colour = light(), shadow = true}},
    {n=G.UIT.T, config={ref_table = G.GAME, ref_value = 'win_ante', scale = L, colour = light(), shadow = true}},
  }
end

--Round score: label, then the number (chip_UI_set sizes it).
local function round_score(w, align)
  local label = localize('k_round')..' '..localize('k_lower_score')
  local label_w = 0
  for _, line in ipairs(portrait_label_lines(label, w * 0.45, L)) do label_w = math.max(label_w, text_w(line, L)) end
  return {n=G.UIT.R, config=score_row({id = 'row_dollars_chips', align = align or "cm", minw = w}), nodes={
    {n=G.UIT.C, config={align = "cm", padding = 0.04}, nodes=label_rows(label, w * 0.45, L)},
    {n=G.UIT.C, config={align = "cm", minh = 0.75, padding = 0.04}, nodes={
      stake_icon(0.5),
      hgap(0.08),
      {n=G.UIT.T, config={ref_table = G.GAME, ref_value = 'chips_text', lang = G.LANGUAGES['en-us'], scale = 1.0, colour = light(), id = 'chip_UI_count', func = 'portrait_chip_UI_set', scale_mult = 1.25, fit_w = w - math.min(label_w, w * 0.45) - 0.9, shadow = true}},
    }},
  }}
end

--Hand name and chips x mult. The ids are what scoring animates and lights.
--Stacked puts the name over the meters, both the full name_w wide; compact
--makes the two rows no taller than the tiles beside them (a short room).
--large: the name has the whole line, and the level one of its own under it.
local function hand_row(meter_w, name_w, stacked, compact, large)
  local ch = G.GAME.current_round.current_hand
  local function meter(side, colour, ref_value, id, area_id, func, flame_id)
    local flame = {n=G.UIT.O, config={func = 'flame_handler', no_role = true, id = flame_id, object = Moveable(0,0,0,0), w = 0, h = 0, _w = 2.5, _h = 2.5}}
    local value = {n=G.UIT.O, config={id = id, func = func, fit_w = meter_w - 0.25, object = DynaText({string = {{ref_table = ch, ref_value = ref_value}}, colours = {light()}, font = en_font(), shadow = true, float = true, scale = (compact and 0.7 or 0.9) * T})}}
    local pad = {n=G.UIT.B, config={w = 0.1, h = 0.1}}
    return {n=G.UIT.C, config={align = side, minw = meter_w, minh = (compact and 0.6 or 0.8) * T, r = 0.1, colour = colour, id = area_id, emboss = 0.05}, nodes=
      side == "cr" and {flame, value, pad} or {flame, pad, value}}
  end
  -- The level ("lvl.99", "niveau 99") keeps its room beside the name.
  local name_fit = name_w - 0.2 - (large and 0 or text_w(' '..localize('k_lvl')..'99', L))
  local name_scale = (large and 0.8 or 0.6) * T
  local level = {n=G.UIT.T, config={ref_table = ch, ref_value = 'hand_level', scale = L, colour = light(), id = 'hand_level', shadow = true}}
  local name = {n=G.UIT.C, config={align = "cm", minw = name_w, maxw = name_w, minh = stacked and (compact and 0.42 or large and 0.68 or 0.5) * T or nil}, nodes={
    {n=G.UIT.O, config={id = 'hand_name', func = 'portrait_hand_text_UI_set', fit_w = name_fit, object = DynaText({string = {{ref_table = ch, ref_value = "handname_text"}}, colours = {light()}, shadow = true, float = true, scale = name_scale})}},
    {n=G.UIT.O, config={id = 'hand_chip_total', func = 'portrait_hand_chip_total_UI_set', fit_w = name_fit, object = DynaText({string = {{ref_table = ch, ref_value = "chip_total_text"}}, colours = {light()}, shadow = true, float = true, scale = name_scale})}},
    not large and level or nil,
  }}
  local meters = {
    meter("cr", G.C.UI_CHIPS, 'chip_text', 'hand_chips', 'hand_chip_area', 'portrait_hand_chip_UI_set', 'flame_chips'),
    {n=G.UIT.C, config={align = "cm", padding = 0.05}, nodes={
      {n=G.UIT.T, config={text = "X", lang = G.LANGUAGES['en-us'], scale = 0.8 * T, colour = G.C.UI_MULT, shadow = true}},
    }},
    meter("cl", G.C.UI_MULT, 'mult_text', 'hand_mult', 'hand_mult_area', 'portrait_hand_mult_UI_set', 'flame_mult'),
  }
  if stacked then
    table.insert(meters, 3, hgap(0.06))
    table.insert(meters, 2, hgap(0.06))
    local rows = {{n=G.UIT.R, config={align = "cm"}, nodes={name}}}
    if large then rows[2], rows[3] = {n=G.UIT.R, config={align = "cm", minh = LINE_H * T}, nodes={level}}, vgap(0.06) end
    rows[#rows + 1] = {n=G.UIT.R, config={align = "cm"}, nodes=meters}
    return {n=G.UIT.R, config={align = "cm"}, nodes={{n=G.UIT.C, config={align = "cm"}, nodes=rows}}}
  end
  table.insert(meters, 1, name)
  return {n=G.UIT.R, config={align = "cm"}, nodes=meters}
end

--Classic's strip over the cards: the hand they make, as in the panel at the top, where the eyes
--are while choosing. As large as the panel's text, so that it follows the same setting.
function create_UIBox_hand_preview()
  local ch = G.GAME.current_round.current_hand
  local _, W = portrait_frame()
  local number = 0.62 * T
  local function moving(id, value, scale, fit_w, font)
    return {n=G.UIT.O, config={id = id, func = 'portrait_fit_text', fit_w = fit_w, object = DynaText({string = {{ref_table = ch, ref_value = value}}, colours = {light()}, font = font, shadow = true, float = true, scale = scale})}}
  end
  local function meter(id, value, colour)
    return {n=G.UIT.C, config={align = "cm", r = 0.1, padding = 0.05, minw = 1.05 * T, colour = colour, emboss = 0.05}, nodes={moving(id, value, number, 1.6, en_font())}}
  end
  local name_w = W - 0.6 - text_w(localize('k_lvl')..'99', L) - 2 * 1.7 - text_w(' X ', number)
  return {n=G.UIT.ROOT, config={align = "cm", padding = 0.02, colour = G.C.CLEAR, func = 'hand_preview_visibility', id = 'hand_preview_root'}, nodes={
    {n=G.UIT.R, config={id = 'hand_preview_pill', align = "cm", padding = 0.07, r = 0.12, colour = darken(G.C.BLACK, 0.1), emboss = 0.05, outline = 1.2, outline_colour = adjust_alpha(G.C.WHITE, 0.12)}, nodes={
      moving('hand_preview_name', 'handname_text', 0.72 * T, name_w),
      hgap(0.12),
      {n=G.UIT.T, config={ref_table = ch, ref_value = 'hand_level', scale = L, colour = light(), shadow = true}},
      hgap(0.18),
      meter('hand_preview_chips', 'chip_text', G.C.UI_CHIPS),
      {n=G.UIT.T, config={text = ' X ', lang = G.LANGUAGES['en-us'], scale = number, colour = G.C.UI_MULT, shadow = true}},
      meter('hand_preview_mult', 'mult_text', G.C.UI_MULT),
    }}
  }}
end

--A text element's words in lines, one under another in its middle.
function portrait_set_lines(c)
  if not c.portrait_lines then return end
  local font = c.lang.font
  font.FONT:setLineHeight(font.TEXT_HEIGHT_SCALE)
  c.text_drawable:setf({G.C.WHITE, c.text}, font.FONT:getWidth(c.text), 'center')
end

--A boss's rule, in the panel's two lines. Where one is too long for its width ("the cards are
--drawn face down" was a millimetre high), the words go into three lower ones.
local THREE = 0.92
local rule, rule_of = {'', '', scale = 1}, nil
function portrait_blind_rule(room, scale)
  local lines = G.GAME.blind and G.GAME.blind.loc_debuff_lines or {}
  local first, second = portrait_flatten_blind_line(lines[1], lines.vars), portrait_flatten_blind_line(lines[2], lines.vars)
  local of = table.concat({first, second, tostring(room), scale, G.SETTINGS.language}, '|')
  if of ~= rule_of then
    rule_of, rule = of, {first, second, scale = 1}
    if room and THREE * math.max(text_w(first, scale), text_w(second, scale)) > room then
      -- As even as they go into three.
      for part = 0.6, 1, 0.05 do
        local three = portrait_wrap_text(first .. ' ' .. second, THREE * scale, part * room)
        if #three == 3 then
          rule = {three[1], three[2] .. '\n' .. three[3], scale = THREE, lines = 2}
          break
        end
      end
    end
  end
  return rule
end

--Plain-text mirror of the boss debuff lines, as in create_UIBox_HUD_blind.
local function debuff_rows(maxw)
  local lines = (G.GAME.blind and G.GAME.blind.loc_debuff_lines) or {}
  local mirror = {
    portrait_flatten_blind_line(lines[1], lines.vars),
    portrait_flatten_blind_line(lines[2], lines.vars),
  }
  return {n=G.UIT.R, config={align = "cm", id = 'HUD_blind_debuff'}, nodes={
    {n=G.UIT.R, config={align = "cm", minh = 0.3 * T, maxw = maxw}, nodes={
      {n=G.UIT.T, config={ref_table = {val = ''}, ref_value = 'val', scale = 0.36 * T, colour = light(), func = 'HUD_blind_debuff_prefix'}},
      {n=G.UIT.T, config={ref_table = mirror, ref_value = 1, scale = 0.36 * T, full_scale = 0.36 * T, colour = light(), id = 'HUD_blind_debuff_1'}},
    }},
    {n=G.UIT.R, config={align = "cm", minh = 0.3 * T, maxw = maxw}, nodes={
      {n=G.UIT.T, config={ref_table = mirror, ref_value = 2, scale = 0.36 * T, full_scale = 0.36 * T, colour = light(), id = 'HUD_blind_debuff_2'}},
    }},
  }}
end

--Steamodded's badge naming the mod a blind comes from. Its patch adds this
--row to the vanilla blind panel; the portrait panels add it themselves.
--Empty, and no height, until a modded blind fills it.
--Height the blind's slot in the HUD keeps for that badge (Steamodded only).
function portrait_badge_room()
  return (G.FUNCS and G.FUNCS.HUD_blind_badge) and 0.45 or 0
end

function portrait_blind_badge_row()
  if not (G.FUNCS and G.FUNCS.HUD_blind_badge) then return nil end
  if portrait_wrap_smods_badge then portrait_wrap_smods_badge() end
  return {n=G.UIT.R, config={align = "cm", r = 0.1, id = 'HUD_blind_badge', func = 'HUD_blind_badge'}, nodes={}}
end

--The blind's target and reward. HUD_blind_reward expects the reward row to
--hold its label first and the amount second.
local function blind_target(w)
  return {n=G.UIT.C, config={align = "cm", minw = w}, nodes={
    {n=G.UIT.R, config={align = "cm"}, nodes={{n=G.UIT.C, config={align = "cm"}, nodes=label_rows(localize('ph_blind_score_at_least'), w, L)}}},
    {n=G.UIT.R, config={align = "cm", minh = 0.6}, nodes={
      stake_icon(0.45),
      hgap(0.08),
      {n=G.UIT.T, config={ref_table = G.GAME.blind, ref_value = 'chip_text', scale = 0.001, colour = G.C.RED, shadow = true, id = 'HUD_blind_count', func = 'blind_chip_UI_scale'}},
    }},
    {n=G.UIT.R, config={align = "cm", minh = 0.45, maxw = w, func = 'HUD_blind_reward'}, nodes={
      {n=G.UIT.T, config={text = localize('ph_blind_reward'), scale = L, colour = light()}},
      -- A long reward shrinks itself, not the row with "Récompense :" in it.
      {n=G.UIT.O, config={func = 'portrait_fit_text', fit_w = math.max(1.6, w - text_w(localize('ph_blind_reward'), L) - 0.1), object = DynaText({string = {{ref_table = G.GAME.current_round, ref_value = 'dollars_to_be_earned'}}, colours = {G.C.MONEY}, shadow = true, rotate = true, bump = true, silent = true, scale = 0.5}), id = 'dollars_to_be_earned'}},
    }},
  }}
end

local function blind_name(maxw, scale)
  return {n=G.UIT.O, config={func = 'portrait_fit_text', fit_w = maxw, object = DynaText({string = {{ref_table = G.GAME.blind, ref_value = 'loc_name'}}, colours = {light()}, shadow = true, rotate = true, silent = true, float = true, scale = scale, y_offset = -4, maxw = maxw}), id = 'HUD_blind_name'}}
end

local function run_info_button(w, h)
  return {n=G.UIT.R, config={id = 'run_info_container', align = "cm"}, nodes={
    {n=G.UIT.C, config={id = 'run_info_button', align = "cm", minw = w, maxw = w, minh = h, padding = 0.04, r = 0.1, hover = true, colour = G.C.GREY, button = "run_info", shadow = true}, nodes={
      {n=G.UIT.C, config={align = "cm", focus_args = {button = G.F_GUIDE and 'guide' or 'back', orientation = 'bm'}, func = 'set_button_pip'}, nodes=
        label_rows(localize('b_run_info_1')..' '..localize('b_run_info_2'), w - 0.2, L)}
    }}
  }}
end

local function options_button(w, h)
  return {n=G.UIT.R, config={id = 'options_container', align = "cm"}, nodes={
    {n=G.UIT.C, config={align = "cm", minw = w, maxw = w, minh = h, padding = 0.04, r = 0.1, hover = true, colour = G.C.GREY, button = "options", shadow = true}, nodes={
      {n=G.UIT.C, config={align = "cm", focus_args = {button = 'start', orientation = 'bm'}, func = 'set_button_pip'}, nodes=
        label_rows(localize('b_options'), w - 0.2, L)}
    }}
  }}
end

--Hands, discards, money, ante and round. Each tile is as wide as its label needs ("Изхвърляния"
--three times "Ръце"), so that all stay on one line; what is left over is shared. A row too narrow
--for that breaks labels at a space, then shrinks them a little, and only then hyphenates them.
local COUNTER_MIN, MONEY_MIN = {1.3, 1.3, 1.7, 1.3}, 2.1
local function counter_widths(labels, room)
  local function fit(need)
    local ws, sum = {}, MONEY_MIN
    for k, label in ipairs(labels) do ws[k] = math.max(COUNTER_MIN[k], need(label) + 0.3) sum = sum + ws[k] end
    return ws, sum
  end
  local ws, sum = fit(function(label) return text_w(label, L) end)
  if sum > room then ws, sum = fit(function(label) return label:find(' ') and label_need(label, 1.5) - 0.25 or text_w(label, L) end) end
  local spare = (room - sum) / 5
  if spare < 0 then
    local less = (room - MONEY_MIN) / (sum - MONEY_MIN)
    local tw = room / 5.4
    for k, label in ipairs(labels) do ws[k] = less > 0.85 and ws[k] * less or math.max(tw, math.min(tw * 1.25, label_need(label, tw))) end
    return ws
  end
  for k in ipairs(ws) do ws[k] = ws[k] + spare end
  return ws
end

local function stats_row(inner)
  local labels = {localize('k_hud_hands'), localize('k_hud_discards'), localize('k_ante'), localize('k_round')}
  local ws = counter_widths(labels, inner - 4 * 0.08)
  local money_w = inner - 4 * 0.08 - ws[1] - ws[2] - ws[3] - ws[4]
  local h, lines = tiles_h({{labels[1], ws[1]}, {labels[2], ws[2]}, {labels[3], ws[3]}, {labels[4], ws[4]}})
  return {n=G.UIT.R, config={align = "cm"}, nodes={
    tile('hud_hands', labels[1], {count_text(G.GAME.current_round, 'hands_left', G.C.BLUE, V, 'hand_UI_count')}, ws[1], h, nil, lines), hgap(0.08),
    tile('hud_discards', labels[2], {count_text(G.GAME.current_round, 'discards_left', G.C.RED, V, 'discard_UI_count')}, ws[2], h, nil, lines), hgap(0.08),
    tile(nil, nil, {money_text(V, money_w - 0.2)}, money_w, h), hgap(0.08),
    tile('hud_ante', labels[3], ante_nodes(ws[3]), ws[3], h, nil, lines), hgap(0.08),
    tile('hud_round', labels[4], {count_text(G.GAME, 'round', G.C.IMPORTANT, V, 'round_UI_count')}, ws[4], h, 'row_round_text', lines),
  }}
end

--Classic's and One-Thumb's blind: its name, the chip beside its target, and under
--them the boss's debuff, the panel's full width ("Toutes les cartes perdent leurs
--bonus" beside the chip was 6 px).
local BLIND_H = 3.05 -- x T; room for a boss's two debuff lines, and for the hand's three

local function blind_slot(w)
  local h = BLIND_H * T + portrait_badge_room()
  return {n=G.UIT.C, config={align = "cm", id = 'row_blind', minw = w, minh = h}, nodes={
    {n=G.UIT.B, config={w = 0, h = h, id = 'row_blind_bottom'}, nodes={}}
  }}
end

local function blind_panel(w)
  G.GAME.blind:change_dim(1.3, 1.3)
  return {n=G.UIT.ROOT, config={align = "cm", minw = w, minh = BLIND_H * T, r = 0.1, colour = G.C.CLEAR, padding = 0, func = 'HUD_blind_visible', id = 'HUD_blind'}, nodes={
    {n=G.UIT.R, config={align = "cm", minw = w, minh = 0.6 * T, r = 0.1, emboss = 0.05, colour = G.C.DYN_UI.MAIN}, nodes={
      blind_name(w - 0.3, V),
    }},
    vgap(0.08),
    {n=G.UIT.R, config={align = "cm", minw = w, minh = BLIND_H * T - 0.6 * T - 0.08, r = 0.1, colour = G.C.DYN_UI.DARK, padding = 0.05}, nodes={
      {n=G.UIT.C, config={align = "cm"}, nodes={
        {n=G.UIT.R, config={align = "cm"}, nodes={
          {n=G.UIT.C, config={align = "cm"}, nodes={{n=G.UIT.O, config={object = G.GAME.blind, draw_layer = 1}}}},
          hgap(0.08),
          {n=G.UIT.C, config={align = "cm"}, nodes={blind_target(w - 1.6)}},
        }},
        debuff_rows(w - 0.3),
      }},
    }},
    portrait_blind_badge_row(),
  }}
end

--The HUD's outer panel: exactly W wide, so its edges are the frame's.
local function hud_panel(W, nodes)
  return {n=G.UIT.ROOT, config={align = "cm", padding = 0, colour = G.C.CLEAR}, nodes={
    {n=G.UIT.R, config={align = "cm", minw = W, padding = 0.1, r = 0.14, colour = G.C.DYN_UI.BOSS_DARK, emboss = 0.05}, nodes=nodes},
  }}
end

-- ===========================================================================
-- Classic
-- ===========================================================================

local SCORE_H = 1 -- x T; the round score over the hand, together as high as the blind

local function classic_blind_w()
  local _, W = portrait_frame()
  return math.floor((W - 0.2) * 0.49 * 100) / 100
end

local function create_UIBox_HUD_classic()
  local _, W = portrait_frame()
  local inner = W - 0.2
  local right_w = inner - classic_blind_w() - 0.1
  portrait_remove_dock()

  -- Run Info and Options, in the order and at the side the setting asks for.
  local place = G.SETTINGS.runinfo_options_button_pos or 1
  local button_w = math.max(2.6, math.min(3.4, math.max(label_need(localize('b_options'), 3.4), label_need(localize('b_run_info_1')..' '..localize('b_run_info_2'), 3.4))))
  local buttons = {
    {n=G.UIT.C, config={align = "cm"}, nodes={run_info_button(button_w, 0.95 * T)}},
    hgap(0.1),
    {n=G.UIT.C, config={align = "cm"}, nodes={options_button(button_w, 0.95 * T)}},
  }
  if place % 2 == 0 then buttons[1], buttons[3] = buttons[3], buttons[1] end

  local hud = hud_panel(W, {
    {n=G.UIT.R, config={align = "cm"}, nodes={
      blind_slot(classic_blind_w()),
      hgap(0.1),
      {n=G.UIT.C, config={align = "cm"}, nodes={
        {n=G.UIT.R, config={align = "cm", minw = right_w, minh = SCORE_H * T, r = 0.1, colour = G.C.DYN_UI.BOSS_MAIN}, nodes={round_score(right_w - 0.12)}},
        vgap(0.08),
        {n=G.UIT.R, config={id = 'hand_text_area', align = "cm", minw = right_w, minh = (BLIND_H - SCORE_H) * T - 0.08 + portrait_badge_room(), r = 0.1, colour = darken(G.C.BLACK, 0.1)}, nodes={
          hand_row((right_w - 0.12 - 0.12 - 0.1 - text_w('X', 0.8 * T)) / 2, right_w - 0.12, true, false, true),
        }},
      }},
    }},
    vgap(0.08),
    stats_row(inner),
  })
  hud.nodes[2] = vgap(0.1)
  hud.nodes[3] = {n=G.UIT.R, config={id = 'button_area', align = place <= 2 and "cm" or place <= 4 and "cl" or "cr", minw = W}, nodes=buttons}
  return hud
end

-- ===========================================================================
-- One-Thumb
-- ===========================================================================

local function thumb_blind_w()
  local _, W = portrait_frame()
  return math.floor((W - 0.2) * 0.55 * 100) / 100
end

local function create_UIBox_HUD_thumb()
  local _, W = portrait_frame()
  local inner = W - 0.2
  local blind_w = thumb_blind_w()
  local right_w = inner - blind_w - 0.1
  -- The stats get a full-width row of their own, so labels as long as
  -- "Mise initiale" or "Apuesta inicial" have room. Money is the widest
  -- tile: it is the number that grows longest.
  local row_w = inner - 3 * 0.08
  local tw = math.floor(row_w * 0.22 * 100) / 100
  local info_w = math.floor(row_w * 0.24 * 100) / 100
  local money_w = row_w - 2 * tw - info_w
  local stats_h, lines = tiles_h({{localize('k_ante'), tw}, {localize('k_round'), tw}})

  portrait_build_dock()

  return hud_panel(W, {
    {n=G.UIT.R, config={align = "cm"}, nodes={
      blind_slot(blind_w),
      hgap(0.1),
      {n=G.UIT.C, config={align = "cm", minw = right_w, minh = BLIND_H * T + portrait_badge_room(), r = 0.1, colour = G.C.DYN_UI.BOSS_MAIN}, nodes={
        {n=G.UIT.R, config={align = "cm"}, nodes={{n=G.UIT.C, config={align = "cm"}, nodes=label_rows(localize('k_round')..' '..localize('k_lower_score'), right_w - 0.2, L)}}},
        {n=G.UIT.R, config=score_row({id = 'row_dollars_chips', align = "cm", minh = 0.9}), nodes={
          stake_icon(0.55),
          hgap(0.08),
          {n=G.UIT.T, config={ref_table = G.GAME, ref_value = 'chips_text', lang = G.LANGUAGES['en-us'], scale = 1.15, colour = light(), id = 'chip_UI_count', func = 'portrait_chip_UI_set', scale_mult = 1.45, fit_w = right_w - 0.9, shadow = true}},
        }},
      }},
    }},
    vgap(0.08),
    {n=G.UIT.R, config={align = "cm"}, nodes={
      tile('hud_ante', localize('k_ante'), ante_nodes(tw), tw, stats_h, nil, lines), hgap(0.08),
      tile('hud_round', localize('k_round'), {count_text(G.GAME, 'round', G.C.IMPORTANT, V, 'round_UI_count')}, tw, stats_h, 'row_round_text', lines), hgap(0.08),
      tile(nil, nil, {money_text(V, money_w - 0.25)}, money_w, stats_h), hgap(0.08),
      {n=G.UIT.C, config={align = "cm"}, nodes={run_info_button(info_w, stats_h)}},
    }},
  })
end

local function create_UIBox_HUD_blind_thumb()
  return blind_panel(thumb_blind_w())
end

--Takes the score line down. Anything still bound to the box afterwards
--would keep moving it and, through it, the hand it hangs off, which crashes
--once that hand is gone (a new run): portrait_relayout fixed the one way that
--happened, and this sweep keeps any other from reaching the hand.
function portrait_remove_dock()
  local dock = G.HUD_dock
  if not dock then return end
  G.HUD_dock = nil
  dock:remove()
  for i = #G.MOVEABLES, 1, -1 do
    local m = G.MOVEABLES[i]
    if m.role and m.role.major == dock then table.remove(G.MOVEABLES, i) end
  end
end

--The score line above the hand. Its own box, so it stays up while the hand
--is played and scored (the button bar is taken down then).
function portrait_build_dock()
  portrait_remove_dock()
  if not G.hand then return end
  local _, W = portrait_frame()
  -- The side tiles grow (to 2.4) for a long label; the hand's name and its
  -- chips x mult, stacked, take the rest of the width. A short room (a
  -- tablet) has no height to spare, so there the two rows are compact: no
  -- taller than the tiles, its pixels large enough for the smaller text.
  local side = 1.55
  for _, label in ipairs({localize('k_hud_hands'), localize('k_hud_discards')}) do
    side = math.max(side, math.min(2.4, text_w(label, L) + 0.3, label_need(label, 2.4)))
  end
  local mid = W - 0.2 - 2 * side - 0.16
  local compact = G.ROOM.T.h < (PORTRAIT_CONFIG.short_room_h or 24)
  local dock_h = (compact and DOCK_COMPACT_H or DOCK_H) * T
  local meter_w = math.min(2.6, (mid - 0.1 - 0.75) / 2)
  local tall, lines = tiles_h({{localize('k_hud_hands'), side}, {localize('k_hud_discards'), side}})
  local tiles = math.max(dock_h - 0.16, tall)
  G.HUD_dock = UIBox{
    definition = {n=G.UIT.ROOT, config={align = "cm", padding = 0, colour = G.C.CLEAR, func = 'portrait_dock_visible'}, nodes={
      {n=G.UIT.R, config={id = 'thumb_dock', align = "cm", minw = W, minh = dock_h, padding = 0.08, r = 0.14, colour = G.C.DYN_UI.BOSS_DARK, emboss = 0.05}, nodes={
        tile('hud_hands', localize('k_hud_hands'), {count_text(G.GAME.current_round, 'hands_left', G.C.BLUE, V, 'hand_UI_count')}, side, tiles, nil, lines),
        hgap(0.08),
        {n=G.UIT.C, config={id = 'hand_text_area', align = "cm", minw = mid, maxw = mid, minh = tiles, r = 0.1, colour = darken(G.C.BLACK, 0.1)}, nodes={
          hand_row(meter_w, mid - 0.1, true, compact),
        }},
        hgap(0.08),
        tile('hud_discards', localize('k_hud_discards'), {count_text(G.GAME.current_round, 'discards_left', G.C.RED, V, 'discard_UI_count')}, side, tiles, nil, lines),
      }},
    }},
    config = {align = 'tm', offset = {x = 0, y = -DOCK_GAP}, major = G.hand, bond = 'Weak'}
  }
  G.HUD_dock.states.collide.can = false
end

--Shown while there is a hand to play; the shop, blind select and packs use
--that part of the screen.
local DOCK_STATES = {'SELECTING_HAND', 'HAND_PLAYED', 'DRAW_TO_HAND', 'NEW_ROUND', 'PLAY_TAROT'}
G.FUNCS.portrait_dock_visible = function(e)
  local show = false
  for _, s in ipairs(DOCK_STATES) do
    if G.STATE == G.STATES[s] then show = true break end
  end
  e.UIBox.states.visible = show
end

--Elements One-Thumb keeps in its score line (hands, discards, the hand's
--chips x mult) are still found through G.HUD, where the game looks for them.
local uibox_get_UIE_by_ID = UIBox.get_UIE_by_ID
function UIBox:get_UIE_by_ID(id, node)
  local found = uibox_get_UIE_by_ID(self, id, node)
  if found == nil and node == nil and self == G.HUD and G.HUD_dock and not G.HUD_dock.REMOVED then
    found = uibox_get_UIE_by_ID(G.HUD_dock, id)
  end
  return found
end

-- ===========================================================================
-- Focus
-- ===========================================================================

local FOCUS_BLIND_H = 2.3 -- x T; room for a boss's two debuff lines under the blind

--Run Info and Options beside the blind: 2.3 wide, up to 2.9 for a label that
--needs it ("Параметры"); the blind panel gives the width.
local function focus_side_w()
  local need = math.max(label_need(localize('b_options'), 2.9), label_need(localize('b_run_info_1')..' '..localize('b_run_info_2'), 2.9))
  return math.max(2.3, math.min(2.9, need))
end
local function focus_blind_w(W) return W - 0.2 - focus_side_w() - 0.1 end

local function create_UIBox_HUD_focus()
  local _, W = portrait_frame()
  local inner = W - 0.2
  portrait_remove_dock()

  return hud_panel(W, {
    {n=G.UIT.R, config={align = "cm"}, nodes={
      {n=G.UIT.C, config={align = "cm", id = 'row_blind', minw = focus_blind_w(W), minh = FOCUS_BLIND_H * T + portrait_badge_room()}, nodes={
        {n=G.UIT.B, config={w = 0, h = FOCUS_BLIND_H * T + portrait_badge_room(), id = 'row_blind_bottom'}, nodes={}}
      }},
      hgap(0.1),
      {n=G.UIT.C, config={align = "cm", minh = FOCUS_BLIND_H * T + portrait_badge_room()}, nodes={
        run_info_button(focus_side_w(), (FOCUS_BLIND_H * T - 0.1) / 2),
        vgap(0.1),
        options_button(focus_side_w(), (FOCUS_BLIND_H * T - 0.1) / 2),
      }},
    }},
    vgap(0.1),
    {n=G.UIT.R, config={align = "cm", minw = inner, padding = 0.06, r = 0.1, colour = G.C.DYN_UI.BOSS_MAIN}, nodes={
      {n=G.UIT.R, config={align = "cm", minw = inner - 0.12}, nodes={round_score(inner - 0.12)}},
      {n=G.UIT.R, config={align = "cl", minw = inner - 0.12, minh = 0.2, r = 0.1, colour = {0, 0, 0, 0.35}}, nodes={
        {n=G.UIT.C, config={id = 'portrait_progress', align = "cm", minw = 0.001, minh = 0.2, r = 0.1, colour = G.C.BLUE, func = 'portrait_progress', bar_w = inner - 0.12}, nodes={}},
      }},
    }},
    vgap(0.1),
    {n=G.UIT.R, config={id = 'hand_text_area', align = "cm", minw = inner, padding = 0.06, r = 0.1, colour = darken(G.C.BLACK, 0.1)}, nodes={
      hand_row(2.3, inner - 2 * 2.3 - 0.7),
    }},
    vgap(0.1),
    stats_row(inner),
  })
end

local function create_UIBox_HUD_blind_focus()
  local _, W = portrait_frame()
  local w = focus_blind_w(W)
  -- Wider for a long "Récompense :", so it and the reward both keep their size.
  local target_w = math.max(3.4, math.min(4.2, text_w(localize('ph_blind_reward'), L) + 1.8))
  G.GAME.blind:change_dim(1.2, 1.2)
  return {n=G.UIT.ROOT, config={align = "cm", minw = w, minh = FOCUS_BLIND_H * T, r = 0.1, colour = G.C.DYN_UI.DARK, padding = 0.05, func = 'HUD_blind_visible', id = 'HUD_blind'}, nodes={
    {n=G.UIT.R, config={align = "cm", minw = w - 0.1}, nodes={
      {n=G.UIT.C, config={align = "cm"}, nodes={{n=G.UIT.O, config={object = G.GAME.blind, draw_layer = 1}}}},
      hgap(0.1),
      {n=G.UIT.C, config={align = "cm", minw = w - 1.3 - target_w - 0.2}, nodes={
        {n=G.UIT.R, config={align = "cm", minh = 0.6}, nodes={blind_name(w - 1.3 - target_w - 0.3, V)}},
      }},
      hgap(0.1),
      blind_target(target_w),
    }},
    -- A boss's debuff gets the panel's full width ("Toutes les cartes
    -- perdent leurs bonus" was squeezed beside the name).
    debuff_rows(w - 0.3),
    portrait_blind_badge_row(),
  }}
end

local HUDS = {classic = create_UIBox_HUD_classic, one_thumb = create_UIBox_HUD_thumb, focus = create_UIBox_HUD_focus}
local BLINDS = {classic = function() return blind_panel(classic_blind_w()) end, one_thumb = create_UIBox_HUD_blind_thumb, focus = create_UIBox_HUD_blind_focus}
function create_UIBox_HUD_vertical() return HUDS[portrait_layout()]() end
function create_UIBox_HUD_blind_vertical() return BLINDS[portrait_layout()]() end

--The bar under Focus's round score fills towards the blind's target.
G.FUNCS.portrait_progress = function(e)
  local target = G.GAME.blind and G.GAME.blind.chips
  local chips = G.GAME.chips
  local frac = 0
  if type(target) == 'number' and target > 0 and type(chips) == 'number' then
    frac = math.max(0, math.min(1, chips / target))
  end
  local w = math.max(0.001, frac * (e.config.bar_w or 1))
  if math.abs((e.config.minw or 0) - w) > 0.02 then
    e.config.minw = w
    portrait_relayout(e)
  end
  e.config.colour = frac >= 1 and G.C.GOLD or G.C.BLUE
end

-- ===========================================================================
-- Button bars
-- ===========================================================================

--Steamodded's "Limit: 7" under Play / Discard when a mod changes how many
--cards they take. Its own patch looks for the vanilla button rows, which the
--portrait bars do not have, so every bar adds the row itself. nil without it.
--Until then the row has no height, for the button's name to stay in its middle.
local function hand_limit_scale(which, scale)
  return tostring(SMODS.hand_limit_strings[which] or '') ~= '' and scale or 0
end

G.FUNCS.portrait_hand_limit = function(e)
  local text = e.children[1].config
  local scale = hand_limit_scale(text.ref_value, e.config.text_scale)
  if text.scale ~= scale then
    text.scale = scale
    portrait_relayout(e)
  end
end

function portrait_hand_limit_row(which, scale)
  if not (SMODS and SMODS.hand_limit_strings) then return nil end
  return {n=G.UIT.R, config={align = "cm", padding = 0, func = 'portrait_hand_limit', text_scale = scale}, nodes={
    {n=G.UIT.T, config={ref_table = SMODS.hand_limit_strings, ref_value = which, scale = hand_limit_scale(which, scale), colour = G.C.UI.TEXT_LIGHT, shadow = true}}
  }}
end

local function action(id, button, func, colour, w, h, label, label_scale, pip, limit)
  return {n=G.UIT.C, config={id = id, align = "cm", minw = w, maxw = w, minh = h, padding = 0.08, r = 0.14, hover = true, colour = colour, button = button, one_press = true, shadow = true, func = func}, nodes={
    {n=G.UIT.R, config={align = "cm", maxw = w - 0.3}, nodes={
      {n=G.UIT.T, config={text = label, scale = label_scale, colour = light(), shadow = true, focus_args = {button = pip, orientation = 'bm'}, func = 'set_button_pip'}}
    }},
    portrait_hand_limit_row(limit, B),
  }}
end

local function pill(id, label, button, w, colour, h)
  return {n=G.UIT.C, config={id = id, align = "cm", minh = (h or 0.72) * portrait_button_size(), minw = w, maxw = w, padding = 0.06, r = 0.14, hover = true, colour = colour, button = button, shadow = true}, nodes={
    {n=G.UIT.T, config={text = label, scale = B, maxw = w - 0.2, colour = light(), shadow = true}}
  }}
end

--Swipe Only's cue: with cards selected, the directions fade in on either side
--of the hand's "8/8", where Play and Discard were and in their colours. They
--are not buttons, and are gone as soon as nothing is selected.
local swipe_arrow
local function arrow_node(size, up, colour)
  if not swipe_arrow then
    swipe_arrow = Moveable:extend()
    function swipe_arrow:init(s, is_up, c)
      Moveable.init(self, 0, 0, s, s)
      self.up, self.colour = is_up, c
      self.states.collide.can = false
    end
    function swipe_arrow:draw()
      local w, h = self.VT.w, self.VT.h
      prep_draw(self, 1)
      love.graphics.setColor(self.colour)
      if self.up then
        love.graphics.polygon('fill', 0, h, w / 2, 0, w, h)
      else
        love.graphics.polygon('fill', 0, 0, w / 2, h, w, 0)
      end
      love.graphics.pop()
    end
  end
  return {n=G.UIT.O, config={object = swipe_arrow(size, up, colour), can_collide = false}}
end

G.FUNCS.portrait_swipe_hint = function(e)
  local selected = (G.STATE == G.STATES.SELECTING_HAND and G.hand and #G.hand.highlighted) or 0
  local can
  if e.config.hint == 'play' then
    can = selected <= (G.hand and G.hand.config.highlighted_limit or 5) and not (G.GAME.blind and G.GAME.blind.block_play)
  else
    can = G.GAME.current_round.discards_left > 0
  end
  local target = selected > 0 and (can and 1 or 0.35) or 0
  local alpha = e.config.hint_alpha + (target - e.config.hint_alpha) * math.min(1, 12 * (G.real_dt or 0.016))
  e.config.hint_alpha = alpha
  e.config.colour[4] = 0.75 * alpha
  e.config.hint_colour[4] = alpha
end

--The cue's row: order as the bar's Play and Discard had it, empty in the middle
--for the card counter.
function portrait_swipe_hint_row(w, play_right)
  local function hint(kind, label, up, colour)
    local c = {colour[1], colour[2], colour[3], 0}
    return {n=G.UIT.C, config={align = "cm", padding = 0.07, r = 0.1, colour = {0, 0, 0, 0}, func = 'portrait_swipe_hint', hint = kind, hint_alpha = 0, hint_colour = c}, nodes={
      arrow_node(0.2, up, c),
      hgap(0.1),
      {n=G.UIT.T, config={text = label, scale = L, colour = c}},
    }}
  end
  local play = hint('play', localize('b_play_hand'), true, G.C.BLUE)
  local discard = hint('discard', localize('b_discard'), false, G.C.RED)
  local room = w - text_w(localize('b_play_hand'), L) - text_w(localize('b_discard'), L) - 1.1
  local middle = {n=G.UIT.C, config={minw = math.max(1.2, room)}, nodes={}}
  return {n=G.UIT.R, config={align = "cm", minw = w, minh = 0.46}, nodes=play_right and {discard, middle, play} or {play, middle, discard}}
end

--Swipe Only drops Play and Discard (swipe up plays, down discards) and keeps
--what each bar has besides them, in one thin row under the cue: One-Thumb's
--Options, Rank and Suit, Focus's sort toggle. The hand takes the room: its
--cards grow (hand_card_scale), it sits lower (swipe_hand_base_offset), and
--the shelves and stage share out the rest.
function create_UIBox_buttons_layout(layout, swipe)
  local _, W = portrait_frame()
  local inner = W - 0.1
  local K = portrait_button_size()
  if layout == 'one_thumb' then
    local h = 1.7 * K
    local play_w = math.floor((inner - 0.1) * 0.6 * 100) / 100
    local discard_w = inner - 0.1 - play_w
    local play = action('play_button', 'play_cards_from_highlighted', 'can_play', G.C.BLUE, play_w, h, localize('b_play_hand'), 0.7 * K, 'x', 'play')
    local discard = action('discard_button', 'discard_cards_from_highlighted', 'can_discard', G.C.RED, discard_w, h, localize('b_discard'), 0.6 * K, 'y', 'discard')
    -- Play sits under the thumb: the outer edge on the hand it is held in.
    local right_handed = (G.SETTINGS.play_main_hand or 2) == 2
    local switch = sort_switch()
    local pw = (inner - 0.2 - (switch and 0.85 or 0)) / 3
    local menu = pill('thumb_menu_button', localize('b_options'), 'options', pw, G.C.GREY)
    menu.config.focus_args = {button = 'start', orientation = 'bm'}
    local small_row = {n=G.UIT.R, config={align = "cm"}, nodes={
      menu, hgap(0.1),
      pill(nil, localize('k_rank'), 'sort_hand_value', pw, G.C.ORANGE), hgap(0.1),
      pill(nil, localize('k_suit'), 'sort_hand_suit', pw, G.C.ORANGE),
      switch and hgap(0.15), switch,
    }}
    local rows = swipe and {portrait_swipe_hint_row(inner, right_handed), small_row} or {
      {n=G.UIT.R, config={align = "cm"}, nodes=right_handed and {discard, hgap(0.1), play} or {play, hgap(0.1), discard}},
      vgap(0.1),
      small_row,
    }
    return {n=G.UIT.ROOT, config={align = "cm", padding = 0, colour = G.C.CLEAR}, nodes={
      {n=G.UIT.R, config={align = "cm", minw = W, padding = 0.05}, nodes=rows},
    }}
  end

  if layout == 'classic' then
    -- Discard | Sort, with Rank over Suit | Play, one row, one height.
    local pills = {pill(nil, localize('k_rank'), 'sort_hand_value', 2.4, G.C.ORANGE), pill(nil, localize('k_suit'), 'sort_hand_suit', 2.4, G.C.ORANGE)}
    if swipe then
      local label_w = math.min(text_w(localize('b_sort_hand'), B) + 0.75, inner - 5.1)
      return {n=G.UIT.ROOT, config={align = "cm", padding = 0, colour = G.C.CLEAR}, nodes={
        portrait_swipe_hint_row(inner, G.SETTINGS.play_button_pos == 1),
        {n=G.UIT.R, config={align = "cm", minw = W, padding = 0.05}, nodes={
          {n=G.UIT.C, config={align = "cm"}, nodes=sort_label(label_w, B)},
          hgap(0.15), pills[1], hgap(0.1), pills[2],
        }},
      }}
    end
    local h = BAR_H.classic * K
    local sort_w = math.max(2.5, math.min(3.2, math.max(text_w(localize('k_rank'), B), text_w(localize('k_suit'), B)) + 0.5))
    local side_w = (inner - sort_w - 0.2) / 2
    local play = action('play_button', 'play_cards_from_highlighted', 'can_play', G.C.BLUE, side_w, h, localize('b_play_hand'), 0.7 * K, 'x', 'play')
    local discard = action('discard_button', 'discard_cards_from_highlighted', 'can_discard', G.C.RED, side_w, h, localize('b_discard'), 0.7 * K, 'y', 'discard')
    local sort = {n=G.UIT.C, config={align = "cm", minw = sort_w, maxw = sort_w, minh = h, r = 0.14, colour = G.C.DYN_UI.BOSS_DARK, emboss = 0.05}, nodes={
      {n=G.UIT.R, config={align = "cm"}, nodes={{n=G.UIT.C, config={align = "cm"}, nodes=sort_label(sort_w - 0.2, B * 0.85)}}},
      vgap(0.05 * K),
      {n=G.UIT.R, config={align = "cm"}, nodes={pill(nil, localize('k_rank'), 'sort_hand_value', sort_w - 0.2, G.C.ORANGE, 0.6)}},
      vgap(0.08 * K),
      {n=G.UIT.R, config={align = "cm"}, nodes={pill(nil, localize('k_suit'), 'sort_hand_suit', sort_w - 0.2, G.C.ORANGE, 0.6)}},
    }}
    return {n=G.UIT.ROOT, config={align = "cm", padding = 0, colour = G.C.CLEAR}, nodes={
      {n=G.UIT.R, config={align = "cm", minw = W, padding = 0.05}, nodes=
        G.SETTINGS.play_button_pos == 1 and {discard, hgap(0.1), sort, hgap(0.1), play} or {play, hgap(0.1), sort, hgap(0.1), discard}},
    }}
  end

  -- Focus: Discard | sort toggle | Play, one row, one height.
  -- All of the middle is the button, unless a mod's switch is in it.
  PORTRAIT_SORT_STATE.label = PORTRAIT_SORT_STATE.next == 'suit' and localize('k_suit') or localize('k_rank')
  local switch = sort_switch()
  local function middle(w, h, nodes)
    return {n=G.UIT.C, config={id = 'focus_sort_button', align = "cm", minw = w, maxw = w, minh = h, padding = 0.06, r = 0.14, hover = not switch, colour = G.C.DYN_UI.BOSS_DARK, button = not switch and 'portrait_sort_toggle' or nil, shadow = true}, nodes=nodes}
  end
  local function by(w)
    local node = {n=G.UIT.T, config={ref_table = PORTRAIT_SORT_STATE, ref_value = 'label', scale = switch and B or V, colour = switch and light() or G.C.ORANGE, shadow = true}}
    return switch and {n=G.UIT.C, config={align = "cm", minw = w, minh = 0.65 * K, r = 0.1, hover = true, colour = G.C.ORANGE, button = 'portrait_sort_toggle', shadow = true}, nodes={node}} or node
  end
  if swipe then
    return {n=G.UIT.ROOT, config={align = "cm", padding = 0, colour = G.C.CLEAR}, nodes={
      portrait_swipe_hint_row(inner, G.SETTINGS.play_button_pos == 1),
      {n=G.UIT.R, config={align = "cm", minw = W, padding = 0.05}, nodes={
        middle(inner, 0.72 * K, {
          {n=G.UIT.C, config={align = "cm"}, nodes=sort_label(inner * 0.6, B, switch)},
          hgap(0.2),
          by(2.6),
        }),
      }},
    }}
  end
  local h = 1.55 * K
  -- Wider for a long label ("Сортировать"), up to 3.2; Play and Discard give it.
  local sort_w = math.max(2.5, math.min(3.2, label_need(localize('b_sort_hand'), 3.2)))
  local side_w = (inner - sort_w - 0.2) / 2
  local play = action('play_button', 'play_cards_from_highlighted', 'can_play', G.C.BLUE, side_w, h, localize('b_play_hand'), 0.65 * K, 'x', 'play')
  local discard = action('discard_button', 'discard_cards_from_highlighted', 'can_discard', G.C.RED, side_w, h, localize('b_discard'), 0.65 * K, 'y', 'discard')
  local sort = middle(sort_w, h, {
    {n=G.UIT.R, config={align = "cm"}, nodes={{n=G.UIT.C, config={align = "cm"}, nodes=sort_label(sort_w - 0.2, B, switch)}}},
    {n=G.UIT.R, config={align = "cm", maxw = sort_w - 0.15}, nodes={by(sort_w - 0.2)}},
  })
  local row = G.SETTINGS.play_button_pos == 1 and {discard, hgap(0.1), sort, hgap(0.1), play} or {play, hgap(0.1), sort, hgap(0.1), discard}
  return {n=G.UIT.ROOT, config={align = "cm", padding = 0, colour = G.C.CLEAR}, nodes={
    {n=G.UIT.R, config={align = "cm", minw = W, padding = 0.05}, nodes=row},
  }}
end

-- ===========================================================================
-- Placing the card areas
-- ===========================================================================

--Moveable:align_to_major works out a box's offset from its major once, when
--the alignment changes, not when the major is resized. After the areas
--change width, everything hung off them (button bar, score line, hand
--preview, shop, tags) is made to work it out again.
local function realign_area_boxes()
  local areas = {[G.hand] = true, [G.jokers] = true, [G.play] = true, [G.deck] = true, [G.consumeables] = true}
  for _, m in pairs(G.MOVEABLES) do
    if m.role and m.role.major and areas[m.role.major] and m.alignment then m.alignment.prev_type = nil end
  end
  -- A box centres on its area by where its contents are, and those stay where it
  -- last laid them out: each change of layout or hand took the deck's count and
  -- the card slots further off, until they left the screen. An area draws a new
  -- box when it has none.
  for area in pairs(areas) do
    local box = area.children and area.children.area_uibox
    local made_at = box and box.portrait_made_at
    if made_at and (math.abs(made_at.x - area.T.x) > 0.01 or math.abs(made_at.y - area.T.y) > 0.01
        or math.abs(made_at.w - area.T.w) > 0.01) then
      box:remove()
      area.children.area_uibox = nil
    end
  end
end

portrait_realign_area_boxes = realign_area_boxes

--Swipe Only's bigger cards need a taller hand area: the counter, the bar and
--the score line hang off its edges. Runs from CardArea:move, so a new run or a
--live toggle is picked up.
function portrait_set_hand_height()
  local hand = G.hand
  hand.portrait_base_h = hand.portrait_base_h or hand.T.h
  local h = hand.portrait_base_h * portrait_hand_scale()
  if math.abs(hand.T.h - h) > 0.001 then
    hand.T.h = h
    realign_area_boxes()
  end
end

--While cards are chosen the hand stands higher, by as much as is free over it. On a short screen
--it goes down further while they are scored, into the place of the buttons, which are away then:
--the played cards had no room between it and the jokers.
local RISES, rises, sinks = 3, 3, 0

--What each card and joker gives is written between the jokers and the played cards: it stood on
--them, where it could not be read. While a hand is counted the played cards and the hand are lower
--by what that takes, as far as the place of the buttons goes, and then back where they were.
local counts, lowered = 0, 0
function portrait_make_room_to_count()
  local lower = G.STATE == G.STATES.HAND_PLAYED and counts or 0
  G.play.T.y, lowered = G.play.T.y + lower - lowered, lower
end

--Card areas in the frame: consumables and deck on one shelf, jokers on the
--next, the stage for played cards, then the hand with what hangs off it. The
--spare height is shared evenly between the gaps.
function portrait_place_areas()
  local pc = PORTRAIT_CONFIG
  G.play.portrait_base_w = G.play.portrait_base_w or G.play.T.w

  local x0, W = portrait_frame()
  local room_h = G.ROOM.T.h
  G.jokers.T.w = W
  G.hand.T.w = W
  G.play.T.w = math.min(G.play.portrait_base_w, W)

  G.hand.T.x = x0
  G.hand.T.y = room_h - G.hand.T.h - pc.bottom_margin - get_hand_base_offset()

  -- Above the hand: a selected card's lift, and One-Thumb's score line. Classic's hand
  -- preview is gone once cards are played, and they may take its place.
  local above_hand = DOCK_GAP
  if portrait_layout() == 'one_thumb' then
    above_hand = above_hand + ((G.HUD_dock and not G.HUD_dock.REMOVED and G.HUD_dock.T.h) or DOCK_H)
  end
  local stage_bottom = G.hand.T.y - above_hand - 0.15
  local hud_bottom = (G.HUD and not G.HUD.REMOVED and G.HUD.T) and (G.HUD.T.y + G.HUD.T.h) or 4
  local count_h = math.max(0.4, portrait_count_height())
  local shelf_h = G.consumeables.T.h + count_h
  local jokers_h = G.jokers.T.h + count_h
  -- Even gaps, up to a point: past it the shelves stay with the HUD and the
  -- stage takes the middle of what is left, so the screen reads as two
  -- groups (what you have, what you play) rather than loose rows.
  local spare = stage_bottom - hud_bottom - shelf_h - jokers_h - G.play.T.h
  local under_hand = get_hand_base_offset() - count_h - 0.3
  sinks = G.F_SWIPE_ONLY and 0 or math.max(0, math.min(0.4 - spare, under_hand))
  stage_bottom, spare = stage_bottom + sinks, spare + sinks
  -- Over a hand that is up are One-Thumb's score line or Classic's strip; under it, its bar.
  local up = portrait_layout() == 'classic' and 1.9 or above_hand
  local over_hand = G.hand.T.y + pc.bottom_margin - up - hud_bottom - shelf_h - jokers_h - 0.2
  local K = portrait_button_size()
  local bar = portrait_bar_gap() + (G.F_SWIPE_ONLY and 0.46 + 0.72 * K or BAR_H[portrait_layout()] * K) + 0.1
  if G.SETTINGS.portrait_picker then bar = bar + 1.4 end
  local least = math.max(0.4, room_h - get_hand_base_offset() + bar + 0.15 - portrait_screen_bottom())
  rises = math.max(math.min(least, RISES), math.min(over_hand, RISES))
  if math.min(spare, over_hand - rises) < -0.02 and growth > 0 and G.STAGE == G.STAGES.RUN and G.HUD_blind and G.buttons and G.GAME.blind then
    growth = math.max(0, growth - 0.25)
    portrait_rebuild_HUD()
    rebuild_buttons_uibox()
    return portrait_place_areas()
  end
  local gap = math.max(0.1, math.min(0.75, spare / 4, 0.1 + (over_hand - rises) / 2))
  local stage_gap = math.max(gap, (spare - 2 * gap) / 2)

  local y = hud_bottom + gap
  local right_handed = (G.SETTINGS.play_main_hand or 2) == 2
  if right_handed then
    G.consumeables.T.x = x0 + W - G.consumeables.T.w
    G.deck.T.x = x0
  else
    G.consumeables.T.x = x0
    G.deck.T.x = x0 + W - G.deck.T.w
  end
  G.consumeables.T.y = y
  G.deck.T.y = y

  y = y + shelf_h + gap
  G.jokers.T.x = x0
  G.jokers.T.y = y

  y = y + jokers_h + stage_gap
  G.play.T.x = x0 + (W - G.play.T.w) / 2
  G.play.T.y = math.min(y, stage_bottom - G.play.T.h)
  -- A card that counts stands G.HIGHLIGHT_H over the others, and its words 0.05 of a card over it.
  local over_play = G.play.T.y - G.jokers.T.y - G.jokers.T.h - G.HIGHLIGHT_H
  counts = math.max(0, math.min(portrait_popup_height() + 0.12 * G.CARD_H - over_play, under_hand - sinks))

  G.discard.T.x = G.play.T.x + G.play.T.w + pc.discard_x_offset
  G.discard.T.y = G.play.T.y
  G.play.T.y = G.play.T.y + lowered
  realign_area_boxes()
  portrait_arrange_tags()
end

-- ===========================================================================
-- Switching styles in a run
-- ===========================================================================

--Rebuilds the HUD, blind panel, score line and hand preview in the current
--style, the way start_run builds them, so a style picked mid-run shows at
--once. Boxes anchored to the old HUD (blind prompt, shop sign) are moved to
--the new one.
function portrait_rebuild_HUD()
  if not (G.F_PORTRAIT and G.STAGE == G.STAGES.RUN and G.HUD and G.HUD_blind and G.GAME and G.GAME.blind) then return end

  --The blind sprite lives in the panel; removing the panel would remove it.
  local function detach(node)
    if node.config and node.config.object == G.GAME.blind then node.config.object = nil end
    for _, child in pairs(node.children or {}) do detach(child) end
  end
  detach(G.HUD_blind.UIRoot)

  local old_major = G.HUD_blind.role and G.HUD_blind.role.major
  local major_id = (old_major and old_major.config and old_major.config.id) or 'row_blind'
  local blind_offset_y = G.HUD_blind.alignment and G.HUD_blind.alignment.offset and G.HUD_blind.alignment.offset.y or 0

  G.HUD:remove()
  G.HUD_blind:remove()
  portrait_remove_dock()

  G.HUD = UIBox{
    definition = create_UIBox_HUD_vertical(),
    config = {align = 'tm', offset = {x = 0, y = 0}, major = G.ROOM}
  }
  G.HUD.T.y = 0.2
  G.HUD.T.x = (G.ROOM.T.w - G.HUD.T.w) / 2

  local row_blind = G.HUD:get_UIE_by_ID('row_blind')
  G.HUD_blind = UIBox{
    definition = create_UIBox_HUD_blind(),
    config = {major = G.HUD:get_UIE_by_ID(major_id) or row_blind, align = 'cm', offset = {x = 0, y = blind_offset_y}, bond = 'Weak'}
  }
  for _, id in ipairs({'HUD_blind_debuff_1', 'HUD_blind_debuff_2'}) do
    local node = G.HUD_blind:get_UIE_by_ID(id)
    if node then node.config.func = 'portrait_HUD_blind_debuff' end
  end

  G.hand_text_area = {
    chips = G.HUD:get_UIE_by_ID('hand_chips'),
    mult = G.HUD:get_UIE_by_ID('hand_mult'),
    ante = G.HUD:get_UIE_by_ID('ante_UI_count'),
    round = G.HUD:get_UIE_by_ID('round_UI_count'),
    chip_total = G.HUD:get_UIE_by_ID('hand_chip_total'),
    handname = G.HUD:get_UIE_by_ID('hand_name'),
    hand_level = G.HUD:get_UIE_by_ID('hand_level'),
    game_chips = G.HUD:get_UIE_by_ID('chip_UI_count'),
    blind_chips = G.HUD_blind:get_UIE_by_ID('HUD_blind_count'),
    blind_spacer = G.HUD:get_UIE_by_ID('blind_spacer'),
  }
  G.FUNCS.blind_chip_UI_scale(G.hand_text_area.blind_chips)
  G.HUD:recalculate()
  G.HUD_blind:recalculate()

  if G.hand_preview then
    G.hand_preview:remove()
    G.hand_preview = UIBox{
      definition = create_UIBox_hand_preview(),
      config = {align = 'tm', offset = {x = 0, y = PORTRAIT_CONFIG.hand_preview.y_offset or -0.65}, major = G.hand, bond = 'Weak'}
    }
    G.hand_preview.states.collide.can = false
    G.hand_preview.states.visible = false
  end

  --Boxes draw in the order they were made, so this goes back on top of the
  --new HUD as well. The shop's sign is as large as the blind's place.
  local prompt = G.blind_prompt_box
  if prompt and not prompt.REMOVED and row_blind then
    prompt:set_alignment({major = row_blind})
    for k, v in ipairs(G.I.UIBOX) do
      if v == prompt then table.remove(G.I.UIBOX, k) break end
    end
    table.insert(G.I.UIBOX, prompt)
  end
  if G.SHOP_SIGN and not G.SHOP_SIGN.REMOVED then
    G.SHOP_SIGN:remove()
    portrait_make_shop_sign()
    G.SHOP_SIGN.alignment.offset.y = 0
  end
end

--The round's end, blind select and shop panels hang off the hand. A style
--whose hand sits higher or lower than Classic's moves them by the
--difference, so they keep Classic's place at the bottom of the screen.
function portrait_panel_drop()
  if not G.F_PORTRAIT then return 0 end
  local grown = G.hand and G.hand.portrait_base_h and (G.hand.T.h - G.hand.portrait_base_h) or 0
  return get_hand_base_offset() - PORTRAIT_CONFIG.hand_base_offset + grown
end

--The bottom of the screen in room units. The room starts G.ROOM.T.y down
--the screen, so its own height runs past the bottom edge.
function portrait_screen_bottom()
  return love.graphics.getHeight() / (G.TILESCALE * G.TILESIZE) - G.ROOM.T.y
end

--The shop's place under the hand: at the bottom, its top under the joker shelf.
function portrait_shop_offset()
  if not G.F_PORTRAIT then return -5.3 end -- the game's own
  local floor_y = portrait_shelf_floor() - G.hand.T.y
  local y = math.max(-5.3 + portrait_panel_drop(), floor_y)
  if G.shop and G.shop.T then
    y = math.min(y, math.max(portrait_screen_bottom() - 0.05 - G.shop.T.h - G.hand.T.y, floor_y))
  end
  return y
end

--Blind select's place: its top a little under the joker shelf, so Select stays
--tappable, where its last line is still on the screen. It is bottom-aligned in the
--hand, and its columns run on under the screen.
function portrait_blind_select_offset()
  if not G.F_PORTRAIT then
    -- The game's own; on a phone the count under the jokers is larger.
    return 0.8 - (G.hand.T.y - G.jokers.T.y) + G.blind_select.T.h + (G.F_MOBILE_UI and math.max(0, portrait_count_height() - 0.3) or 0)
  end
  local box, floor_y = G.blind_select, portrait_shelf_floor()
  local top = math.min(floor_y + 0.3, math.max(floor_y, portrait_screen_bottom() - 0.1 - portrait_panel_height(box)))
  return top + box.T.h - G.hand.T.y - G.hand.T.h
end

--How tall a blind's column may be. Its background runs down off the bottom of the
--screen, and at the desktop's 10 it began above Focus's joker count.
function portrait_blind_choice_minh()
  local floor_y = portrait_shelf_floor()
  if not floor_y then return 10 end
  return math.min(10, portrait_screen_bottom() - 0.3 - floor_y)
end

--A row of the round's end: as wide as the rest, however long its text, so its
--dollars stay in line with theirs (a long hands or interest line pushed them out).
function portrait_line_up_eval_row(name, width)
  local dollars = G.round_eval:get_UIE_by_ID('dollar_' .. name)
  local column = dollars and dollars.parent
  local text = column and column.parent and column.parent.children[1]
  if not text then return end
  if text.T.w > width - 1.8 then
    portrait_shrink_text(text, (width - 1.8) / text.T.w)
    G.round_eval:recalculate()
  end
  column.config.minw = math.max(width - text.T.w, 0.5)
  G.round_eval:recalculate()
end

--Where the hand comes to rest in the current state.
function portrait_hand_rest_y()
  local room_h = (G.ROOM and G.ROOM.T and G.ROOM.T.h) or G.TILE_H or 10
  local slide_offset = rises*((not G.deck_preview and (G.STATE == G.STATES.SELECTING_HAND or G.STATE == G.STATES.DRAW_TO_HAND)) and 1 or 0)
  return room_h - G.hand.T.h - get_hand_base_offset() - slide_offset + (G.STATE == G.STATES.HAND_PLAYED and sinks + counts or 0)
end

--After a style switch the hand has moved; put an open shop or blind select
--back where their builders would have. set_screen_positions leaves the hand
--short of its rest, and a panel placed from there ended 0.35 too low.
function portrait_reflow_panels()
  if not G.hand then return end
  if G.F_PORTRAIT then G.hand.T.y = portrait_hand_rest_y() end
  if G.shop and not G.shop.REMOVED and G.STATE == G.STATES.SHOP then
    G.shop.alignment.offset.y = portrait_shop_offset()
  end
  if G.blind_select and not G.blind_select.REMOVED and G.STATE == G.STATES.BLIND_SELECT then
    G.blind_select.alignment.offset.y = portrait_blind_select_offset()
  end
end

--A tag of the round, larger than the game's own 0.8 on a phone held upright.
function portrait_tag_size()
  return G.F_PORTRAIT and 1.05 or 0.8
end

--Tags stack up from the corner under the joker shelf, on the side of the hand the phone
--is held in. Past the room left under the HUD (a short tablet room fits about seven) the
--rest go down from the first tag instead, so no tag ever sits on the HUD. Re-run whenever
--a tag comes or goes and when the shelves move.
function portrait_arrange_tags()
  if not (G.F_PORTRAIT and G.HUD_tags and G.HUD_tags[1] and G.jokers and G.jokers.T) then return end
  local left = G.SETTINGS.play_main_hand == 1
  local x0, W = portrait_frame()
  local tag_h = G.HUD_tags[1].T.h > 0 and G.HUD_tags[1].T.h or 0.9
  local first_top = G.jokers.T.y + G.jokers.T.h
  local limit = (G.HUD and not G.HUD.REMOVED and G.HUD.T) and (G.HUD.T.y + G.HUD.T.h + 0.1) or 0
  local up = math.max(1, math.floor((first_top + tag_h - limit) / tag_h))
  for k, box in ipairs(G.HUD_tags) do
    if k == 1 then
      -- Outside the shelf's corner, as far as the edge of the screen.
      local out = left and G.jokers.T.x - x0 or x0 + W - G.jokers.T.x - G.jokers.T.w
      box:set_alignment({type = left and 'bl' or 'br', offset = {x = (left and 1 or -1) * (box.T.w - out), y = 0}, major = G.jokers, xy_bond = 'Weak'})
    elseif k <= up then
      box:set_alignment({type = 'tm', offset = {x = 0, y = 0}, major = G.HUD_tags[k - 1], xy_bond = 'Weak'})
    else
      box:set_alignment({type = 'bm', offset = {x = 0, y = 0}, major = G.HUD_tags[k == up + 1 and 1 or k - 1], xy_bond = 'Weak'})
    end
    box.alignment.prev_type = nil
  end
end

--Sets the text of a row to config.text_scale once the box is built, for rows
--whose label line has to stay exactly as vanilla wrote it (another mod's
--Lovely patch anchors on that line).
--The first call can come while the box is still being built, and the rest of
--the build lays it out again at the old size: the text was drawn at the new
--size over a button sized for the old one (#11, Game Over's Main Menu, until
--Jimbo came in and the box was laid out again). So it is laid out once more on
--the next frame.
G.FUNCS.portrait_text_scale = function(e)
  if e.config.text_scaled == true or not G.F_PORTRAIT then return end
  if not e.config.text_scaled then
    for _, child in ipairs(e.children) do
      if child.UIT == G.UIT.T and child.config then child.config.scale = e.config.text_scale end
    end
    e.config.text_scaled = 'pending'
  else
    e.config.text_scaled = true
  end
  portrait_relayout(e)
end

--A tutorial overlay is a dimming box centred on the room. Vanilla's carries
--a room-sized row, which makes it cover a portrait screen; a mod's built
--without one (Cryptid's intro: a 32-tile square) leaves the top of a tall
--room undimmed. Such a box is grown once to cover the whole screen.
--In portrait a tutorial stacks under its character: speech bubble, then the
--step's own panel (Cryptid's gameset pick), then the button. A panel hung
--off the character, as landscape lays it out, sat on the bubble; it goes
--under the bubble, and the button under the panel.
local function stack_tutorial(ot)
  local J = ot.Jimbo
  local sb = J and J.children and J.children.speech_bubble
  local content = ot.content
  if not (sb and content and not content.REMOVED) then return end
  if content.portrait_stacked ~= sb then
    content.portrait_stacked = sb
    content:set_alignment({major = sb, type = 'bm', offset = {x = 0, y = 0.15}})
    content.alignment.prev_type = nil
  end
  local button = J.children.button
  if button and not button.REMOVED and button.portrait_stacked ~= content then
    button.portrait_stacked = content
    button:set_alignment({major = content, type = 'bm', offset = {x = 0, y = 0.2}})
    button.alignment.prev_type = nil
  end
end

--A mod may put its own panel where the bubble now goes (Cryptid's gameset
--pick sits just under the screen's middle). Once the bubble is up, the
--character is lifted by whatever its bubble and button would cover of such a
--panel, once per bubble.
local function lift_tutorial(ot)
  local J = ot.Jimbo
  local sb = J and J.children and J.children.speech_bubble
  if not (sb and sb.states.visible and J.alignment and J.alignment.offset) or J.portrait_lifted_for == sb then return end
  J.portrait_lifted_for = sb
  local top = sb.T.y
  local bottom = sb.T.y + sb.T.h
  local button = J.children.button
  if button and not button.REMOVED and not ot.content then bottom = button.T.y + button.T.h end
  local own = {[sb] = true, [ot] = true}
  if ot.content then own[ot.content] = true end
  if button then own[button] = true end
  -- Buttons of another box drawn where the bubble and its button now go.
  local lift = 0
  local function walk(node)
    if node.states and node.states.visible == false then return end
    local c = node.config
    if c and c.button and node.T and node.T.w > 0
       and node.T.y < bottom + 0.15 and node.T.y + node.T.h > top
       and node.T.x < sb.T.x + sb.T.w and node.T.x + node.T.w > sb.T.x then
      lift = math.max(lift, bottom + 0.4 - node.T.y)
    end
    for _, child in pairs(node.children or {}) do
      if type(child) == 'table' and child.T and not child.UIRoot then walk(child) end
    end
  end
  for _, box in ipairs(G.I.UIBOX) do
    if not own[box] and not box.REMOVED and box.states.visible and box.UIRoot then walk(box.UIRoot) end
  end
  if lift > 0 then
    J:set_alignment({offset = {x = J.alignment.offset.x or 0, y = (J.alignment.offset.y or 0) - lift}})
  end
end

--Nothing of a tutorial may leave the screen. The bubble, the panel and the button
--hang off the character, so whatever takes any of them past an edge (a step placed
--too high, a lift with no room for it: Jimbo's head was cut off) moves the
--character back by that much. Worked out from the step's own place every frame, so
--a longer bubble or the next step starts afresh.
local TUTORIAL_MARGIN = 0.3
--Lying down Skip is at the end of a row as wide as the table, where it lay under the last of the
--blinds: on a phone it goes on into the empty strip beside the table.
function portrait_tutorial_width()
  local past = G.F_PORTRAIT and 0 or portrait_screen_edges() - 0.3 - G.ROOM.T.w
  return G.ROOM.T.w + (G.F_MOBILE_UI and 2 * math.max(0, past) or 0)
end
function portrait_tutorial_skip(size)
  local label, scale = localize('b_skip') .. ' >', 0.5 * size
  return UIBox_button{label = {label}, button = 'skip_tutorial_section', scale = scale, minh = 0.9 * size, colour = G.C.GREY, shadow = true,
    minw = portrait_text_width(label, scale) * portrait_small_letters() + 0.6}
end

local function keep_tutorial_on_screen(ot)
  local J = ot.Jimbo
  local a, major = J and J.alignment, J and J.role and J.role.major
  if not (a and a.offset and major and J.role.role_type == 'Minor') then return end
  local own = J.portrait_place
  if not own or own.offset ~= a.offset then
    own = {x = a.offset.x, y = a.offset.y, offset = {x = a.offset.x, y = a.offset.y}}
    J.portrait_place, a.offset = own, own.offset
  end
  J:align_to_major()

  -- The whole of it, measured from the character.
  local x1, y1, x2, y2 = 0, 0, J.T.w, J.T.h
  for _, box in pairs({J.children.speech_bubble or false, J.children.button or false, J.children.skip or false, ot.content or false}) do
    local x, y, at = 0, 0, box
    while at and at ~= J and at.role do
      x, y, at = x + at.role.offset.x, y + at.role.offset.y, at.role.major
    end
    if box and at == J and not box.REMOVED then
      x1, y1 = math.min(x1, x), math.min(y1, y)
      x2, y2 = math.max(x2, x + box.T.w), math.max(y2, y + box.T.h)
    end
  end

  local x = major.T.x + J.role.offset.x - (a.offset.x - own.x)
  local y = major.T.y + J.role.offset.y - (a.offset.y - own.y)
  local function shift(low, high, first, last) return math.max(first - low, math.min(0, last - high)) end
  local dx = shift(x + x1, x + x2, TUTORIAL_MARGIN, G.ROOM.T.w - TUTORIAL_MARGIN)
  local dy = shift(y + y1, y + y2, TUTORIAL_MARGIN, portrait_screen_bottom() - TUTORIAL_MARGIN)
  a.offset.x, a.offset.y = own.x + dx, own.y + dy
  J:align_to_major()
end

local portrait_game_update = Game.update
function Game:update(dt)
  portrait_game_update(self, dt)
  local ot = G.OVERLAY_TUTORIAL
  if G.F_PORTRAIT and ot and not ot.REMOVED then
    stack_tutorial(ot)
    lift_tutorial(ot)
    keep_tutorial_on_screen(ot)
  end
  if G.F_PORTRAIT and ot and not ot.REMOVED and not ot.portrait_covered and ot.UIRoot and G.ROOM and G.ROOM.T then
    ot.portrait_covered = true
    local need_h = G.ROOM.T.h + 2 * (math.abs(ot.alignment and ot.alignment.offset and ot.alignment.offset.y or 0) + 2)
    if ot.T.h < need_h then
      ot.UIRoot.config.minh = need_h
      ot.UIRoot.config.minw = math.max(ot.T.w, G.ROOM.T.w + 4)
      ot:recalculate()
    end
    -- A mod's Skip in a row as wide as the room is flush with the edge of the screen,
    -- where the CRT curve took its end.
    local row = ot.UIRoot.children[1]
    if row and row.config.minw == G.ROOM.T.w then
      row.config.minw = G.ROOM.T.w - 2*TUTORIAL_MARGIN
      ot:recalculate()
      ot.alignment.prev_type = nil
    end
  end
end

--Steamodded adds its version to the title screen after the game has made it, and
--the inset it gets with the menu came seconds later: until then its end was cut off.
local portrait_main_menu = Game.main_menu
function Game:main_menu(...)
  portrait_main_menu(self, ...)
  G.E_MANAGER:add_event(Event({blockable = false, blocking = false, func = function()
    portrait_inset_title_labels()
    return true
  end}))
end

--Steamodded's badge is made 4.4 tiles wide and, to make room for it, eases the
--HUD down: right for the desktop HUD, but a portrait blind panel is narrower
--and the portrait HUD is placed by hand. The badge is held to its panel's
--width and slimmer, and the HUD stays where it is.
local function wrap_smods_badge()
  if not G.FUNCS.HUD_blind_badge or G.FUNCS.portrait_badge_wrapped then return end
  local smods_badge = G.FUNCS.HUD_blind_badge
  G.FUNCS.portrait_badge_wrapped = true
  G.FUNCS.HUD_blind_badge = function(e)
    local had = e.children[1]
    local panel = G.HUD_blind
    smods_badge(e)
    -- Leaving a modded blind, Steamodded builds the blind panel anew; its
    -- debuff lines get their portrait func, as start_run gives them.
    if G.HUD_blind ~= panel and G.HUD_blind then
      for _, id in ipairs({'HUD_blind_debuff_1', 'HUD_blind_debuff_2'}) do
        local node = G.HUD_blind:get_UIE_by_ID(id)
        if node then node.config.func = 'portrait_HUD_blind_debuff' end
      end
      if G.hand_text_area then G.hand_text_area.blind_chips = G.HUD_blind:get_UIE_by_ID('HUD_blind_count') end
      return
    end
    local badge = e.children[1]
    if G.F_PORTRAIT and badge and badge ~= had and e.UIBox and e.UIBox.T then
      local max_w = e.UIBox.T.w - 0.2
      local function clamp(node)
        if node.config and node.config.minw and node.config.minw > max_w then node.config.minw = max_w end
        if node.config then node.config.maxw = math.min(node.config.maxw or max_w, max_w) end
        for _, child in pairs(node.children or {}) do if type(child) == 'table' and child.config then clamp(child) end end
      end
      clamp(badge)
      e.config.minh = 0.38
      e.UIBox:recalculate()
    end
  end
end
portrait_wrap_smods_badge = wrap_smods_badge

local game_ease_value = ease_value
function ease_value(ref_table, ...)
  if G.F_PORTRAIT and G.HUD and G.HUD.alignment and ref_table == G.HUD.alignment.offset then return end
  return game_ease_value(ref_table, ...)
end

--The flames over chips and mult come out of the top edge of their box: the game draws them for a
--box 2 by 1 on a sprite 2.5 by 2.5, whose upper 1.5 is above the box. A lower box (0.6 to 0.82
--here) left a gap under them, and they burned in mid-air. The picture goes down with the edge and
--as wide as the box, inside a sprite that stays where it is; what falls below the box is cut off.
local flame_handler = G.FUNCS.flame_handler
G.FUNCS.flame_handler = function(e)
  flame_handler(e)
  local flame, box = e.config.object, e.parent
  if not (G.F_PORTRAIT and flame and flame.atlas and flame.get_pos_pixel and flame.T.w > 0 and flame.T.h > 0 and box and box.T) then return end
  local at = flame:get_pos_pixel() -- what the shader finds the picture by: x, y, w, h
  flame.portrait_at = flame.portrait_at or {at[1], at[2], at[3]}
  local x, y, w = unpack(flame.portrait_at)
  local wide = math.max(1, math.min(1.2, box.T.w / (0.8 * flame.T.w)))
  at[1], at[3] = (x + 0.5) / wide - 0.5, w * wide
  at[2] = y + 0.4 - box.T.h / flame.T.h
end

--Turning the screen: through the main menu, which builds everything anew. A run goes on from
--there with Continue. The menu waits until the phone has turned; one that does not turn within
--three seconds stays as it was.
G.FUNCS.change_portrait_screen = function(args)
  local landscape = args.to_key == 2
  G.SETTINGS.portrait_screen = args.to_key
  G:save_settings()
  if landscape ~= G.F_PORTRAIT then return end
  local deadline
  G.E_MANAGER:clear_queue()
  G.FUNCS.wipe_on()
  G.E_MANAGER:add_event(Event({no_delete = true, func = function()
    G:delete_run()
    G.portrait_turning = true
    local _, _, flags = love.window.getMode()
    flags.resizable = false
    love.window.setMode(landscape and 1280 or 720, landscape and 720 or 1280, flags)
    deadline = love.timer.getTime() + 3
    return true
  end}))
  G.E_MANAGER:add_event(Event({no_delete = true, func = function()
    local w, h = love.graphics.getDimensions()
    local turned = (w > h) == landscape
    if not turned and love.timer.getTime() < deadline then return false end
    G.portrait_turning = nil
    if turned then
      G.F_PORTRAIT = not landscape
    else
      G.SETTINGS.portrait_screen = landscape and 1 or 2
      G:save_settings()
    end
    G:main_menu()
    G.FILE_HANDLER.force = true
    return true
  end}))
  G.FUNCS.wipe_off()
end

-- ── Pictures of mods ───────────────────────────────────────────────────────
-- Steamodded unpacks every picture of every mod at the start and keeps it. Aura's 201 are
-- 25 MB of files and 2 GB of memory, twice that with the copy LÖVE holds, and Android closes
-- the game. On a phone the first 128 MB are read as always; past them a picture is read
-- when a card first shows it, and those not seen for longest go when the ones read that way
-- pass 192 MB.

local MB = 2^20
local READ_AT_START, SMALL, KEPT, HUGE = 128 * MB, 1 * MB, 192 * MB, 32 * MB
local at_start, kept, read, only_sizes = 0, {}, 0, false
local graphics, image = love.graphics, love.image

local function too_wide(w, h) return math.max(w, h) > graphics.getSystemLimits().texturesize end

-- What a PNG says of itself: width and height, in pixels.
local function png_size(file)
  local head = file:getSize() > 24 and love.data.newDataView(file, 0, 24):getString() or ''
  if head:sub(2, 4) ~= 'PNG' then return end
  local function number(at) local a, b, c, d = head:byte(at, at + 3) return ((a * 256 + b) * 256 + c) * 256 + d end
  return number(17), number(21)
end

-- Stands for a picture that is not read yet, with what Steamodded asks of one.
local Picture = {}
Picture.__index = Picture
function Picture:getWidth() return self.w / self.settings.dpiscale end
function Picture:getHeight() return self.h / self.settings.dpiscale end
function Picture:getDimensions() return self:getWidth(), self:getHeight() end
function Picture:setFilter(...) self.filter = {...} end
function Picture:setMipmapFilter(...) self.mipmap_filter = {...} end

function Picture:upload(data, scale)
  local made = graphics.newImage(data, {mipmaps = self.settings.mipmaps, dpiscale = scale})
  if self.filter then made:setFilter(unpack(self.filter)) end
  if self.mipmap_filter then made:setMipmapFilter(unpack(self.mipmap_filter)) end
  return made
end

function Picture:read()
  local path, scale = self.path, self.settings.dpiscale
  local small = path:gsub('/2x/', '/1x/')
  if scale == 2 and (self.w * self.h * 4 > HUGE or too_wide(self.w, self.h)) and NFS.getInfo(small) then
    path, scale = small, 1
  end
  local data = image.newImageData(NFS.newFileData(path))
  self.bytes = data:getWidth() * data:getHeight() * 4
  self.image = self:upload(data, scale)
end

function Picture:get()
  self.seen = G.FRAMES.DRAW
  if not self.image then
    self:read()
    kept[#kept + 1] = self
    local sum = 0
    for _, picture in ipairs(kept) do sum = sum + picture.bytes end
    if sum > KEPT then
      table.sort(kept, function(a, b) return a.seen > b.seen end)
      local count = #kept
      while sum > KEPT and self.seen - kept[#kept].seen > 60 do
        local last = table.remove(kept)
        sum, last.image = sum - last.bytes, nil
      end
      if #kept < count then collectgarbage() end
    end
  end
  return self.image
end

-- Lua sees nothing of what a picture weighs, so what is thrown away waits for the end of
-- the loading unless it is asked for.
local function count_read(bytes)
  read = read + bytes
  if read < READ_AT_START then return end
  read = 0
  collectgarbage()
end

local function read_when_shown(inject, atlas)
  local newFileData, newImageData, newImage = NFS.newFileData, image.newImageData, graphics.newImage
  local own, picture
  -- Only the atlas's own file waits: another mod may read or make a picture meanwhile. A file
  -- from a zipped mod has another name than the path it is asked for by.
  NFS.newFileData = function(path, ...)
    local file, err = newFileData(path, ...)
    if path == atlas.full_path then own = file end
    return file, err
  end
  image.newImageData = function(file, ...)
    if file ~= own then return newImageData(file, ...) end
    local w, h = png_size(file)
    local bytes = w and w * h * 4 or 0
    if bytes <= SMALL or (at_start + bytes <= READ_AT_START and not too_wide(w, h)) then
      at_start = at_start + bytes
      count_read(bytes)
      return newImageData(file, ...)
    end
    picture = setmetatable({w = w, h = h, path = atlas.full_path}, Picture)
    return picture
  end
  graphics.newImage = function(data, settings)
    if data ~= picture or not picture then return newImage(data, settings) end
    picture.settings = settings
    return picture
  end
  local ok, err = pcall(inject, atlas)
  NFS.newFileData, image.newImageData, graphics.newImage = newFileData, newImageData, newImage
  if not ok then error(err, 0) end
  atlas.portrait_picture = picture
  if not picture then return end
  atlas.image, atlas.image_data = nil, nil
  if atlas.portrait_reads then return end
  atlas.portrait_reads = true
  local class = getmetatable(atlas)
  setmetatable(atlas, setmetatable({__index = function(t, key)
    local waiting = rawget(t, 'portrait_picture')
    local data = rawget(t, 'image_data')
    if waiting and key == 'image' then
      if only_sizes then return waiting end
      if not data then return waiting:get() end
      t.portrait_picture, t.image = nil, waiting:upload(data, waiting.settings.dpiscale)
      return t.image
    elseif waiting and key == 'image_data' then
      -- A mod reads its pixels or draws on it: from here on it is a picture as any other.
      t.image_data = image.newImageData(NFS.newFileData(waiting.path))
      count_read(t.image_data:getSize())
      return t.image_data
    end
    return class[key]
  end}, class))
end

-- Called from the boot screen, before the mods: what they add to inject comes on top.
function portrait_hook_smods_pictures()
  local os_name = love.system.getOS()
  if not (SMODS and SMODS.Atlas) or SMODS.portrait_pictures_hooked or (os_name ~= 'Android' and os_name ~= 'iOS') then return end
  SMODS.portrait_pictures_hooked = true
  local inject, inject_class = SMODS.Atlas.inject, SMODS.Atlas.inject_class
  SMODS.Atlas.inject = function(atlas)
    only_sizes = false
    read_when_shown(inject, atlas)
  end
  SMODS.Atlas.inject_class = function(...)
    -- First it goes over every picture there is, for the width and the height.
    at_start, kept, only_sizes = 0, {}, true
    return inject_class(...)
  end
end
