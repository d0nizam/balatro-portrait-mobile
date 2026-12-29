--Readabletro by bladeSk, a smooth font and smooth pictures (jokers, cards, blinds,
--tags, chips), turned on and off in the game (Settings > Accessibility), with Sofia
--Sans Condensed for Bulgarian, which its font has no letters for.
--portrait_readable.zip holds its files under the names of those they stand in for.
--While it is on, the zip lies in front of the game's own files, which stay as they
--are: whatever loads one, a mod too, gets the smooth one.

local PACK = 'portrait_readable.zip'
local mounted = false

local function mount(on)
  if on == mounted or not love.filesystem.getInfo(PACK) then return end
  if on then
    mounted = love.filesystem.mount(love.filesystem.newFileData(PACK), PACK, '', false)
  elseif love.filesystem.unmount(PACK) then
    mounted = false
  end
end

--Its two fonts are drawn so that a line is as high as in the game's pixel font (0.83 of a
--tile at scale 1), and its small letters are too: then nothing on the screen has to know which
--font it has. size: the letters' points. line: the part of its own line, with much air over the
--letters, that it needs. y: how far up the letters go in it.
local LINE = 0.83
local FONTS = {
  ['resources/fonts/m6x11plus.ttf'] = {size = 200, line = 0.69, y = -35},
  --Bulgarian, which a mod brings, takes the game's font for Russian. Sofia's letters are the
  --Bulgarian ones, so Russian keeps its own. A sign Sofia lacks still comes from that.
  ['resources/fonts/NotoSans-Bold.ttf'] = {lang = 'bg', file = 'resources/fonts/SofiaSansCondensed-ExtraBold.ttf', size = 184, line = 0.68, y = -29},
}

--Each font stays the table it is: the language, a mod and the text on the screen hold it.
local function seat_fonts()
  for _, font in ipairs(G.FONTS or {}) do
    local smooth = mounted and FONTS[font.file]
    if smooth and smooth.lang and smooth.lang ~= G.LANG.key then smooth = nil end
    smooth = smooth or nil
    if smooth ~= font.portrait_smooth then
      local own = font.portrait_own or {TEXT_HEIGHT_SCALE = font.TEXT_HEIGHT_SCALE, TEXT_OFFSET = font.TEXT_OFFSET, FONTSCALE = font.FONTSCALE}
      font.portrait_own, font.portrait_smooth = own, smooth
      font.FONT = love.graphics.newFont(font.file, font.render_scale)
      font.TEXT_HEIGHT_SCALE, font.TEXT_OFFSET, font.FONTSCALE = own.TEXT_HEIGHT_SCALE, own.TEXT_OFFSET, own.FONTSCALE
      if smooth then
        local drawn = love.graphics.newFont(smooth.file or font.file, smooth.size)
        if smooth.file then drawn:setFallbacks(font.FONT) end
        font.FONT, font.TEXT_HEIGHT_SCALE, font.TEXT_OFFSET = drawn, smooth.line, {x = 0, y = smooth.y}
        font.FONTSCALE = LINE * G.TILESIZE / (drawn:getHeight() * smooth.line)
      end
    end
  end
end

local set_language = Game.set_language
function Game:set_language(...)
  set_language(self, ...)
  seat_fonts()
end

--The launcher asks for Readabletro and the CRT effect before the game is there.
--Its answer (PORTRAIT_LAUNCHER, globals.lua) is where they start, and counts
--again when the game is built with another one; in between they are the player's.
function portrait_take_launcher_choices()
  local S, taken = G.SETTINGS, G.SETTINGS.portrait_launcher
  if not taken or taken.readabletro ~= PORTRAIT_LAUNCHER.readabletro then
    S.readabletro = PORTRAIT_LAUNCHER.readabletro
  end
  if not PORTRAIT_LAUNCHER.crt and (not taken or taken.crt) then
    S.GRAPHICS.crt = 0
  elseif PORTRAIT_LAUNCHER.crt and taken and not taken.crt and S.GRAPHICS.crt == 0 then
    S.GRAPHICS.crt = 70
  end
  S.portrait_launcher = {readabletro = PORTRAIT_LAUNCHER.readabletro, crt = PORTRAIT_LAUNCHER.crt}
  mount(S.readabletro)
end

--At 0 the CRT effect is off, not drawn faintly: the pass over the whole screen is
--the dearest thing a phone draws. Steamodded draws it itself, and asks the same.
function portrait_crt_on()
  return G.SETTINGS.GRAPHICS.crt > 0
end

local function smods_crt()
  local crt = SMODS and SMODS.ScreenShaders and SMODS.ScreenShaders.CRT
  if not crt or crt.portrait_asks then return end
  crt.portrait_asks = true
  local should_apply = crt.should_apply
  crt.should_apply = function(...) return portrait_crt_on() and should_apply(...) end
end

--Steamodded has its languages only now, after the game took one.
local main_menu = Game.main_menu
function Game:main_menu(...)
  smods_crt()
  seat_fonts()
  return main_menu(self, ...)
end

--The game's own sheets, then those of mods, which lie over them. Both are asked for:
--Malverk takes the first out of the second. The old ones leave the memory at once.
local function reload_pictures()
  G:set_render_settings()
  if SMODS then SMODS.injectObjects(SMODS.Atlas) end
  collectgarbage()
end

--Its pictures are 2x, and with Pixel Art Smoothing off the game reads its 1x: only the
--font would change. So it turns that on, and off again with itself.
local function smoothing_for(on)
  local S, graphics = G.SETTINGS, G.SETTINGS.GRAPHICS
  if on and graphics.texture_scaling == 1 then
    graphics.texture_scaling, S.readabletro_smoothed = 2, true
  elseif not on and S.readabletro_smoothed then
    graphics.texture_scaling, S.readabletro_smoothed = 1, nil
  end
end

--Everything on the screen was drawn with the old font and pictures.
G.FUNCS.portrait_readable_changed = function(on)
  mount(on)
  smoothing_for(on)
  seat_fonts()
  for _, name in ipairs({'background', 'splash'}) do
    G.SHADERS[name] = love.graphics.newShader('resources/shaders/' .. name .. '.fs')
  end
  reload_pictures()
  for _, node in pairs(G.MOVEABLES) do
    if node.is and node:is(DynaText) then
      portrait_rescale_text(node, node.scale)
    end
  end
  for _ = 1, 2 do -- a box inside another is measured before it, whatever their order
    for _, kind in ipairs({'UIBOX', 'POPUP', 'ALERT'}) do
      for _, box in pairs(G.I[kind]) do if box.UIRoot then box:recalculate() end end
    end
  end
  portrait_sizes_changed()
end
