--Readabletro by bladeSk, a smooth font and smooth pictures (jokers, cards, blinds,
--tags, chips), turned on and off in the game (Settings > Accessibility).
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

--Its letters are as wide as the game's and a tenth taller, but it leaves much more air
--over them. The line is cut to the letters, or every menu and label grew by a third of
--nothing and was then shrunk to fit.
local LINE, BASELINE = 0.92, -0.175 -- of the font's size
local function seat_fonts()
  for _, font in ipairs(G.FONTS or {}) do
    if font.file == 'resources/fonts/m6x11plus.ttf' then
      font.portrait_line = font.portrait_line or {TEXT_HEIGHT_SCALE = font.TEXT_HEIGHT_SCALE, TEXT_OFFSET = font.TEXT_OFFSET}
      font.TEXT_HEIGHT_SCALE = mounted and LINE * font.render_scale / font.FONT:getHeight() or font.portrait_line.TEXT_HEIGHT_SCALE
      font.TEXT_OFFSET = mounted and {x = 0, y = BASELINE * font.render_scale} or font.portrait_line.TEXT_OFFSET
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

local main_menu = Game.main_menu
function Game:main_menu(...)
  smods_crt()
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
  for _, font in ipairs(G.FONTS) do
    if font.file == 'resources/fonts/m6x11plus.ttf' then font.FONT = love.graphics.newFont(font.file, font.render_scale) end
  end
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
