-- What must stay on the screen, and off each other: the loading screen, the tutorial, the
-- bubbles of a card's description and the flames; and turning the screen.
--
--     luajit tests/screen_test.lua
--
-- The game's engine is not in the repository, so a small one stands in for it: boxes that
-- hang off each other by the same alignment rules. The functions under test are the real
-- ones, from src/ and out of both sets of patches.
local here = arg[0]:match("^(.*)/[^/]+$") or "."
local root = here .. "/../"

local failed = 0
local function check(name, ok, why)
    if ok then return print("ok   " .. name) end
    failed = failed + 1
    print(("FAIL %s%s"):format(name, why and "\n       " .. why or ""))
end

-- The patched side of a patch, and one function out of it.
local function patched(set, file)
    local out = {}
    for line in io.lines(root .. "patches/" .. set .. "/" .. file .. ".patch") do
        line = line:gsub("\r$", "")
        if line:match("^[ +]") and not line:match("^%+%+%+ ") then out[#out + 1] = line:sub(2) end
    end
    return "\n" .. table.concat(out, "\n") .. "\n"
end
local function cut(text, first, last)
    local from = assert(text:find("\n" .. first, 1, true), first)
    local _, to = text:find("\n" .. last .. "\n", from, true)
    return text:sub(from, assert(to, last))
end

----------------------------------------------------------------------------------------------
-- The loading screen. On Android getMode answers in pixels and love.graphics in units of the
-- screen's density: a Galaxy S24 is 1080x2340 and 384x832.

local function loading_screen(set, measure, landscape)
    local gw, gh = 384, 832
    if landscape then gw, gh = gh, gw end
    local left, right, prints = math.huge, -math.huge, {}
    local stack, x0, scale = {}, 0, 1
    local font = {getWidth = function(_, text) return 11 * #text end}
    local function seen(x, w)
        left, right = math.min(left, x0 + x * scale), math.max(right, x0 + (x + w) * scale)
    end
    love = {
        _os = "Android",
        window = {getMode = function() if landscape then return 2340, 1080, {} end return 1080, 2340, {} end},
        graphics = {
            getDimensions = function() return gw, gh end,
            getWidth = function() return gw end, getHeight = function() return gh end,
            push = function() stack[#stack + 1] = {x0, scale} end,
            pop = function() x0, scale = unpack(table.remove(stack)) end,
            translate = function(x) x0 = x0 + x * scale end,
            scale = function(s) scale = scale * s end,
            getFont = function() return font end,
            rectangle = function(_, x, _, w) seen(x, w) end,
            print = function(text, x, _, _, sx) prints[#prints + 1] = text seen(x, font:getWidth(text) * (sx or 1)) end,
        },
    }
    local real = {love.graphics.print, love.window.getMode}
    local conf = patched(set, "conf.lua")
    local env = {love = love}
    for _, k in ipairs({"type", "pcall", "error", "math", "setmetatable", "getmetatable", "rawget", "rawset", "select"}) do env[k] = _G[k] end
    env._G = env
    local fit = conf:match("\n(local _boot_screen_design_w.-)\nfunction love%.conf")
    setfenv(assert(loadstring(fit)), env)()
    -- Steamodded's layout: a 300 wide bar, a 96 wide cat 264 to its left, a line of text.
    env.boot_timer = function(_, stage)
        local w = measure()
        love.graphics.rectangle("line", w / 2 - 150, 0, 300, 30)
        love.graphics.rectangle("line", w / 2 - 264, 0, 96, 96)
        love.graphics.print("LOADING: " .. stage, w / 2 - 150, 40)
    end
    env.boot_timer(nil, "STEAMODDED - [0000] Injected [INFO] a very long line about a mod", 0.95)
    check(set .. ": the loading screen is inside the window", left >= 0 and right <= gw,
        ("from %.0f to %.0f of 0 to %d"):format(left, right, gw))
    check(set .. ": and love's functions are back", love.graphics.print == real[1] and love.window.getMode == real[2])
end
for _, set in ipairs({"portrait", "portrait-mobile"}) do
    check(set .. ": LuaJIT's faulty optimization is off", patched(set, "conf.lua"):find("jit.opt.start('-sink')", 1, true) ~= nil)
    for _, landscape in ipairs({false, true}) do
        loading_screen(set, function() return (love.graphics.getDimensions()) end, landscape) -- Steamodded
        loading_screen(set, function() return (love.window.getMode()) end, landscape)         -- the game
    end
end

----------------------------------------------------------------------------------------------
-- The stand-in engine.

local TILE = 20
love = {
    system = {getOS = function() return "Android" end},
    window = {}, timer = {getTime = os.clock},
    graphics = {},
}
dofile(root .. "src/portrait_config.lua")

local moveables
Moveable = {} Moveable.__index = Moveable
local align_sets_T -- whether aligning a box moves it at once or on its next move

local function moveable(class, T)
    local m = setmetatable({
        T = {x = T.x or 0, y = T.y or 0, w = T.w, h = T.h}, VT = {}, FRAME = {MOVE = -1}, children = {}, config = {},
        states = {visible = true, collide = {}, drag = {}, hover = {}},
        role = {role_type = "Major", offset = {x = 0, y = 0}, xy_bond = "Strong", r_bond = "Strong"},
        alignment = {type = "a", offset = {x = 0, y = 0}, prev_offset = {}},
    }, class)
    m:hard_set_VT()
    moveables[#moveables + 1] = m
    return m
end
function Moveable:hard_set_VT() for _, k in ipairs({"x", "y", "w", "h"}) do self.VT[k] = self.T[k] end end
function Moveable:calculate_parrallax() end
function Moveable:remove() self.REMOVED = true end
function Moveable:set_alignment(a)
    if a.major then
        self.role = {role_type = "Minor", major = a.major, offset = {x = 0, y = 0},
            xy_bond = a.bond or a.xy_bond or "Weak", r_bond = a.r_bond or "Strong"}
    end
    self.alignment.type = a.type or self.alignment.type
    self.alignment.offset = a.offset or self.alignment.offset
end
function Moveable:align_to_major()
    local a, major = self.alignment, self.role.major
    if a.type == "a" or not major then return end
    if a.type == a.prev_type and a.offset.x == a.prev_offset.x and a.offset.y == a.prev_offset.y then return end
    local function has(c) return a.type:find(c, 1, true) end
    local o, inner = self.role.offset, has("i")
    if has("m") then o.x = 0.5 * major.T.w - self.T.w / 2 + a.offset.x end
    if has("c") then o.y = 0.5 * major.T.h - self.T.h / 2 + a.offset.y end
    if has("b") then o.y = a.offset.y + major.T.h - (inner and self.T.h or 0) end
    if has("r") then o.x = a.offset.x + major.T.w - (inner and self.T.w or 0) end
    if has("t") then o.y = a.offset.y - (inner and 0 or self.T.h) end
    if has("l") then o.x = a.offset.x - (inner and 0 or self.T.w) end
    if align_sets_T then self.T.x, self.T.y = major.T.x + o.x, major.T.y + o.y end
    a.prev_type, a.prev_offset = a.type, {x = a.offset.x, y = a.offset.y}
end
function Moveable:move(dt)
    if self.FRAME.MOVE >= G.FRAMES.MOVE then return end
    self.FRAME.MOVE = G.FRAMES.MOVE
    self:align_to_major()
    local major = self.role.major
    if major then
        major:move(dt)
        self.T.x, self.T.y = major.T.x + self.role.offset.x, major.T.y + self.role.offset.y
        if self.role.xy_bond == "Strong" then self:hard_set_VT() end
    end
end

UIBox = setmetatable({}, {__index = Moveable}) UIBox.__index = UIBox
CardArea, DynaText = {}, {}
local function node(uit, children, config) return {UIT = uit, children = children or {}, config = config or {}, states = {visible = true}} end
local function uibox(T, config)
    local box = moveable(UIBox, T)
    box.natural_w = T.w
    box.text = node("T", nil, {scale = 1})
    -- What a box holds: one element as large as the box, which other boxes hang off.
    local e = moveable(Moveable, T)
    e.UIT, e.UIBox, e.children[1] = "C", box, box.text
    e:set_alignment({major = box, type = "tli", bond = "Strong", offset = {x = 0, y = 0}})
    box.UIRoot = node("ROOT", {e})
    box.UIRoot.T = box.T
    function box.UIRoot.initialize_VT()
        for _, k in ipairs({"x", "y", "w", "h"}) do e.T[k] = box.T[k] end
        e:hard_set_VT()
    end
    box.config = config or {}
    if config then
        config.major = config.major or config.parent
        box:set_alignment({major = config.major, type = config.align or config.type, bond = config.bond or "Strong", offset = config.offset})
        box:align_to_major()
        box:hard_set_VT()
        box.UIRoot:initialize_VT()
    end
    return box
end
function UIBox:recalculate() self.T.w = self.natural_w * self.text.config.scale end
function UIBox:get_UIE_by_ID() end
G = {UIT = {ROOT = "ROOT", C = "C", T = "T", O = "O"}}

local function screen(w, h, os_name)
    moveables = {}
    local px = w / (20 * PORTRAIT_CONFIG.scale_factor) -- a tile, in pixels
    love.graphics.getWidth, love.graphics.getHeight = function() return w end, function() return h end
    local top = PORTRAIT_CONFIG.safe_area_y
    G = {
        F_PORTRAIT = true, TILESIZE = TILE, TILESCALE = px / TILE, FRAMES = {MOVE = 0}, FUNCS = {}, UIT = G.UIT,
        C = setmetatable({}, {__index = function() return {} end}), CARD_W = 2.05, CARD_H = 2.75, I = {UIBOX = {}}, STATES = {}, UIDEF = {},
        SETTINGS = {}, CONTROLLER = {HID = {}},
    }
    G.ROOM = moveable(Moveable, {w = w / px, h = h / px, y = 0})
    G.ROOM.T.y = top
    G.ROOM_ATTACH = moveable(Moveable, {w = w / px, h = h / px})
end
local function frame()
    G.FRAMES.MOVE = G.FRAMES.MOVE + 1
    for i = #moveables, 1, -1 do local m = moveables[i] if not m.REMOVED then m:move(0.02) end end
end

-- Out of the patches.
local Card = setmetatable({}, {__index = Moveable}) Card.__index = Card
local function load_set(set)
    local env = setmetatable({Card = Card, UIBox = UIBox, Moveable = Moveable}, {__index = _G})
    local function run(text) setfenv(assert(loadstring(text)), env)() end
    run(cut(patched(set, "engine/ui.lua"), "function UIBox:fit_to_room()", "end"))
    run(cut(patched(set, "card.lua"), "function Card:move(dt)", "end"))
    -- Both sets give the same function; only this one has all of its lines in the patch.
    run(cut(patched("portrait-mobile", "card.lua"), "function Card:align_h_popup()", "    end"))
    -- The patch begins inside this one, at its config.
    local infotip = "G.FUNCS.show_infotip = function(e) if e.config.ref_table then e.children.info = UIBox{definition = {nodes = e.config.ref_table},"
        .. cut(patched(set, "functions/button_callbacks.lua"), "        config = {offset = {x=-0.03,y=0}, align = 'cl', parent = e}", "  end")
    env.UIBox = function(args)
        local size = args.definition.nodes
        return uibox({w = size.w, h = size.h}, args.config)
    end
    return function() env.G = G run(infotip) end
end
function UIBox:move(dt) -- the patched one, less the text
    Moveable.move(self, dt)
    self:fit_to_room()
    if self.config and self.config.snap_to_fit then prepare_portrait_popup_fit(self) end
end

screen(1080, 2340)
Game = {update = function() frame() end, main_menu = function() end}
G.FUNCS.flame_handler = function() end
dofile(root .. "src/portrait_layouts.lua")
local FUNCS = G.FUNCS

local SCREENS = {{1080, 2340}, {1080, 1920}, {1440, 3200}, {720, 1600}, {1600, 2560}, {1536, 2048}}
local EPS = 1e-6
local function edges() return {left = 0, right = G.ROOM.T.w, top = 0, bottom = portrait_screen_bottom()} end
local function inside(t, e)
    return t.x >= e.left - EPS and t.y >= e.top - EPS and t.x + t.w <= e.right + EPS and t.y + t.h <= e.bottom + EPS
end
local function overlap(a, b)
    return math.min(a.x + a.w, b.x + b.w) - math.max(a.x, b.x) > EPS and math.min(a.y + a.h, b.y + b.h) - math.max(a.y, b.y) > EPS
end
local function str(t) return ("%.2f,%.2f %.2fx%.2f"):format(t.x, t.y, t.w, t.h) end

----------------------------------------------------------------------------------------------
-- A card's description and the bubbles next to it: every size, for a card anywhere.

local MAIN = {{3.2, 2.4}, {4.1, 3.5}, {5.6, 4.2}, {7.4, 3}, {12.2, 3}}
local INFO = {{3, 1.8}, {4, 2.4}, {4.6, 4.8}, {4.2, 7}, {8.2, 6}, {13.5, 5}} -- one, one, two, three, five of them, too wide

-- kind: a card (its popup is placed anew every frame), or a tag or a sprite by type of popup.
local function bubbles(set, smods, kind)
    local define = load_set(set)
    local count, bad = {}, {}
    local function expect(what, ok, detail)
        count[what] = (count[what] or 0) + 1
        if not ok and not bad[what] then bad[what] = detail end
    end
    for _, s in ipairs(SCREENS) do
        for _, m in ipairs(MAIN) do for _, i in ipairs(INFO) do for cx = 0, 4 do for cy = 0, 6 do
            screen(s[1], s[2])
            define()
            local card = moveable(kind == "card" and Card or Moveable, {w = 1.9, h = 2.6})
            card.ability = {}
            card.T.x = cx / 4 * (G.ROOM.T.w - card.T.w)
            card.T.y = cy / 6 * (portrait_screen_bottom() - card.T.h)
            -- Node:hover, and Steamodded's line in it.
            local config = kind == "card" and card:align_h_popup() or {parent = card, align = kind, offset = {x = 0, y = kind == "tm" and -0.1 or 0.1}}
            config.instance_type = "POPUP"
            apply_portrait_tooltip_fit(config)
            local main = uibox({w = m[1], h = m[2]}, config)
            card.children.h_popup = main
            local e = main.UIRoot.children[1]
            e.config.ref_table = {w = i[1], h = i[2]}
            if smods then G.FUNCS.show_infotip(e) end
            prepare_portrait_popup_fit(main)
            if not smods then G.FUNCS.show_infotip(e) end
            local info = e.children.info
            local where = ("%dx%d, card %s"):format(s[1], s[2], str(card.T))
            local before
            for n = 0, 4 do
                if n > 0 then frame() end
                local at = where .. ", frame " .. n .. ": " .. str(main.VT) .. " and " .. str(info.VT)
                expect("never in each other", not overlap(main.VT, info.VT), at)
                expect("on the screen", inside(main.VT, edges()) and inside(info.VT, edges()), at)
                if n > 1 then expect("they hold still", at:gsub("frame %d", "") == before, at) end
                before = at:gsub("frame %d", "")
            end
            -- With room on the card's own side of the screen they leave the card in sight.
            local above, below = card.T.y, portrait_screen_bottom() - card.T.y - card.T.h
            local room = kind == "card" and math.max(above, below) or kind == "tm" and above or below
            if kind ~= "cl" and room > main.T.h + info.T.h + 1.6 then
                expect("and off the card", not overlap(info.VT, card.T) and not overlap(main.VT, card.T), where .. ": " .. str(main.VT) .. " and " .. str(info.VT))
            end
        end end end end
    end
    for what, n in pairs(count) do
        check(("%s, %s%s: bubbles %s (%d)"):format(set, kind, smods and " with Steamodded" or "", what, n), not bad[what], bad[what])
    end
end
for _, sets_T in ipairs({true, false}) do
    align_sets_T = sets_T
    for _, set in ipairs({"portrait", "portrait-mobile"}) do bubbles(set, true, "card") bubbles(set, false, "card") end
    for _, kind in ipairs({"tm", "bm", "cl"}) do bubbles("portrait", true, kind) end
end

-- A popup that is made first and told where to hang after (a mod's speech bubble).
for _, set in ipairs({"portrait", "portrait-mobile"}) do
    load_set(set)
    screen(1080, 2340)
    local chip = moveable(Moveable, {w = 2.1, h = 2.1, x = 6, y = 15})
    local box = uibox({w = 4.3, h = 1.3})
    box.config = {fit_to_room = true}
    box:set_alignment({major = box, type = "tm", offset = {x = 0, y = 0}})
    box:fit_to_room()
    box.role.major = chip
    frame() frame()
    check(set .. ": a popup hangs where it was put after it was made", math.abs(box.T.x + 2.15 - 7.05) < EPS and math.abs(box.T.y + 1.3 - 15) < EPS, str(box.T))
end

----------------------------------------------------------------------------------------------
-- The tutorial: Jimbo, what he says, a mod's panel and the button.

local function tutorial(major, offset, bubble, panel, hud_button)
    local ot = moveable(UIBox, {w = 64, h = 90})
    ot.portrait_covered = true
    G.OVERLAY_TUTORIAL = ot
    if hud_button then
        local box = moveable(UIBox, hud_button)
        box.UIRoot = {T = box.T, config = {button = "run_info"}, states = {visible = true}, children = {}}
        G.I.UIBOX = {box}
    end
    local J = moveable(Moveable, {w = 1.9, h = 2.6})
    ot.Jimbo = J
    if panel then ot.content = moveable(UIBox, panel) ot.content:set_alignment({major = J, type = "cr", offset = {x = 0, y = 0}}) end
    local function step(text)
        J.children.speech_bubble = uibox(text, {parent = J, align = "bm", offset = {x = 0, y = 0.3}})
        J.children.button = uibox({w = 1.9, h = 1.2}, {parent = J, align = "bm", offset = {x = 0, y = 0.2}, major = J.children.speech_bubble})
        J:set_alignment({major = major, type = "cm", offset = offset})
    end
    step(bubble)
    local function all() return {J, J.children.speech_bubble, J.children.button, ot.content} end
    return step, all
end
local steps, off = 0, nil
for _, sets_T in ipairs({true, false}) do
    align_sets_T = sets_T
    for _, s in ipairs(SCREENS) do
        for y = -16, 16, 2 do for x = -8, 8, 4 do for _, bubble in ipairs({{w = 4, h = 1.6}, {w = 6, h = 3.4}}) do for _, panel in ipairs({false, {w = 5, h = 2}}) do
            screen(s[1], s[2])
            local step, all = tutorial(G.ROOM_ATTACH, {x = x, y = y}, bubble, panel, {x = 4, y = 6.2, w = 2, h = 0.8})
            for round = 1, 2 do
                for _ = 1, 4 do Game.update(G, 0.02) end
                local seen
                for n = 1, 3 do
                    Game.update(G, 0.02)
                    local now = {}
                    for _, box in pairs(all()) do
                        now[#now + 1] = str(box.T)
                        if not inside(box.T, edges()) then off = off or ("%dx%d, at %d,%d: %s"):format(s[1], s[2], x, y, str(box.T)) end
                    end
                    now = table.concat(now, " ")
                    if n > 1 and now ~= seen then off = off or "moves on its own: " .. seen .. " -> " .. now end
                    seen = now
                end
                steps = steps + 1
                step({w = 5, h = 2.5})
            end
        end end end end
    end
end
check(("tutorial: nothing of it leaves the screen (%d steps)"):format(steps), not off, off)

-- Where nothing would leave the screen the steps stay where they were put.
screen(1080, 2340) align_sets_T = true
local _, all = tutorial(G.ROOM_ATTACH, {x = 0, y = -3}, {w = 4, h = 2})
for _ = 1, 5 do Game.update(G, 0.02) end
check("tutorial: a step that fits is left alone", math.abs(all()[1].T.y - (G.ROOM.T.h / 2 - 1.3 - 3)) < EPS, str(all()[1].T))

-- Skip, in the game's own overlay.
local ot = moveable(UIBox, {w = 77, h = 200})
ot.UIRoot = {config = {}, children = {{config = {minw = G.ROOM.T.w}}}}
function ot:recalculate() self.laid_out = true end
G.OVERLAY_TUTORIAL = ot
Game.update(G, 0.02)
check("tutorial: Skip is off the edge", ot.laid_out and math.abs(ot.UIRoot.children[1].config.minw - (G.ROOM.T.w - 0.6)) < EPS)

----------------------------------------------------------------------------------------------
-- The title screen: Steamodded's version, there from the first frame.

local queue = {}
Event = function(e) return e end
G.E_MANAGER = {add_event = function(_, e) queue[#queue + 1] = e end}
Game.main_menu(G)
local label = uibox({w = 2.7, h = 0.4}, {major = G.ROOM_ATTACH, align = "tri", bond = "Weak", offset = {x = 0, y = 0.3}})
G.I.UIBOX = {label}
for _, e in ipairs(queue) do e.func() end
check("title: Steamodded's version is off the edge", label.alignment.offset.x == -0.6)

----------------------------------------------------------------------------------------------
-- The flames over chips and mult: 0.1 is where the game's shader has their foot, half a sprite
-- being 0.5, and past 0.4 to a side they fade out.

G.F_PORTRAIT, G.FUNCS = true, FUNCS
local function flame(box_w, box_h, w, h, x, y)
    local e = {config = {object = {atlas = {}, T = {w = w, h = h}, RETS = {x, y, 18, 18}}}, parent = {T = {w = box_w, h = box_h}}}
    function e.config.object:get_pos_pixel() return self.RETS end
    for _ = 1, 3 do FUNCS.flame_handler(e) end -- every frame, and it must not add up
    local at = e.config.object.RETS
    local function across(u) return ((x + 0.5 + u) * 18 - at[1] * at[3]) / at[3] - 0.5 end
    local function down(v) return ((y + 0.5 + v) * 18 - at[2] * at[4]) / at[4] - 0.5 end
    return down(0.5 - box_h / h), across(0), across(math.min(0.5, box_w / w / 2)), at
end
for name, b in pairs({["the game's own"] = {2, 1}, ["One-Thumb"] = {2.6, 0.8}, ["One-Thumb on a tablet"] = {2.6, 0.6}, Focus = {2.3, 0.8}, Classic = {1.88, 0.82}}) do
    local foot, middle, edge = flame(b[1], b[2], 2.5, 2.5, 2, 0)
    check("flames, " .. name .. ": from the edge of the box, in its middle", math.abs(foot - 0.1) < EPS and math.abs(middle) < EPS, foot .. " " .. middle)
    check("flames, " .. name .. ": as wide as the box", math.abs(edge - 0.4) < 0.035, edge)
end
local foot, _, edge = flame(2.6, 0.8, 2.6 * 1.25, 0.8 * 2.5, 2, 0)
check("flames: a sprite already sized for its box is left alone", math.abs(foot - 0.1) < EPS and math.abs(edge - 0.4) < EPS)
G.F_PORTRAIT = false
local _, _, _, at = flame(2, 1, 2.5, 2.5, 2, 0)
check("flames: landscape has the game's", at[1] == 2 and at[2] == 0 and at[3] == 18)

----------------------------------------------------------------------------------------------
-- Portrait and landscape.

local asked
for _, set in ipairs({"portrait", "portrait-mobile"}) do
    local conf = patched(set, "conf.lua")
    local env = setmetatable({}, {__index = _G})
    local saved
    env.love = {_os = "Android", filesystem = {read = function() return saved end, getIdentity = function() return "game" end, setIdentity = function() end}}
    local output
    local ffi = {cdef = function() end, C = {setenv = function(name, value) output = name .. "=" .. value end}}
    env.require = function(name) return name == "ffi" and ffi or {decompress = function(_, _, data) return assert(data:match("^packed:(.*)")) end} end
    setfenv(assert(loadstring(cut(conf, "local function landscape_chosen()", "end") .. cut(conf, "function love.conf(t)", "end"))), env)()
    local function start(settings)
        saved, env.PORTRAIT_LANDSCAPE = settings, nil
        local t = {window = {}, modules = {}}
        env.love.conf(t)
        return env.PORTRAIT_LANDSCAPE, t.window.width > t.window.height
    end
    local function starts(name, settings, want)
        local landscape, wide = start(settings)
        check(set .. ", start: " .. name, landscape == want and wide == want, tostring(landscape) .. " " .. tostring(wide))
    end
    starts("a new install is portrait", nil, false)
    starts("landscape chosen", 'packed:return {["portrait_layout"]=2,["portrait_screen"]=2,}', true)
    starts("portrait chosen", 'packed:return {["portrait_screen"]=1,["portrait_fps"]=2,}', false)
    starts("settings that cannot be read", "junk", false)
    -- A screen recording takes AAudio's stream away and OpenAL never hears of it.
    check(set .. ", sound: through OpenSL ES, or another where that does not open", output == "ALSOFT_DRIVERS=opensl,", output)
    ffi.C.setenv = function() error("not on this phone") end
    starts("without a choice of the sound's output", nil, false)

    -- The game's window code, up to the canvas.
    local main = patched(set, "main.lua")
    local room = function() return {T = {x = 0, y = 0, w = 20, h = 11.5, r = 0}, VT = {}} end
    env = setmetatable({}, {__index = _G})
    env.G = {ROOM = room(), ROOM_ATTACH = room(), TILE_W = 20, TILE_H = 11.5, TILESIZE = 20, TILESCALE = 3.65, ROOM_PADDING_W = 1, ROOM_PADDING_H = 0.7, CANV_SCALE = 1,
        window_prev = {orig_scale = 3.65, orig_ratio = 22 / 12.9, w = 22 * 20 * 3.65, h = 12.9 * 20 * 3.65}}
    env.set_screen_positions = function() env.placed = (env.placed or 0) + 1 end
    env.love = {system = {getOS = function() return "Android" end},
        window = {getMode = function() return env.w, env.h, {} end, setMode = function(w, h) asked = w > h and "landscape" or "portrait" end},
        graphics = setmetatable({getDimensions = function() return env.w, env.h end, getHeight = function() return env.h end,
            newCanvas = function() return {setFilter = function() end, setWrap = function() end, release = function() end} end}, {__index = function() return function() end end})}
    local resize = main:match("\n(function love%.resize%(w, h%).-\n)\tG%.WINDOWTRANS = {") .. "end"
    setfenv(assert(loadstring(cut(main, "local function _hold_android_orientation()", "end") .. "\n" .. resize)), env)()
    local function to(w, h) env.w, env.h, asked = w, h, nil env.love.resize(w, h) return env.G.ROOM.T end

    -- The start, with the phone still as it was held.
    setfenv(assert(loadstring(cut(main, "local function _wait_for_the_turn()", "end") .. "\nwait_for_the_turn = _wait_for_the_turn")), env)()
    local function starts_as(portrait, turns_after)
        local pumped = 0
        env.w, env.h, env.G.F_PORTRAIT = portrait and 832 or 384, portrait and 384 or 832, portrait
        env.love.timer = {sleep = function() end}
        env.love.event = {pump = function() pumped = pumped + 1 if pumped == turns_after then env.w, env.h = env.h, env.w end end}
        env.wait_for_the_turn()
        return env.G.F_PORTRAIT, pumped
    end
    for _, portrait in ipairs({true, false}) do
        local kept, pumped = starts_as(portrait, 40)
        check(set .. ", the start in " .. (portrait and "portrait" or "landscape") .. ": waits for the phone to turn", kept == portrait and pumped == 40)
        check(set .. ", and lays out for the way it is held if it does not", starts_as(portrait) == not portrait)
    end

    env.G.F_PORTRAIT = true
    local T = to(384, 832)
    check(set .. ", portrait: the room fills the screen", env.placed == 1 and T.h > T.w and asked == "portrait")
    T = to(832, 384)
    check(set .. ", portrait: a phone held sideways changes nothing", env.placed == 1 and T.h > T.w and asked == "portrait")
    env.G.F_PORTRAIT = false
    T = to(384, 832)
    check(set .. ", landscape: asks the phone to turn, and waits", env.placed == 1 and T.h > T.w and asked == "landscape")
    T = to(832, 384)
    local across, down = 832 / (env.G.TILESCALE * 20), 384 / (env.G.TILESCALE * 20)
    check(set .. ", landscape: the game's own room, whole and in the middle", T.w == 20 and T.h == 11.5 and T.x >= 0 and T.y >= 0
        and T.y + T.h <= down + EPS and math.abs((T.x + T.w / 2) - (across - 1) / 2 - 0.5) < 0.51, str(T))
    env.G.portrait_turning = true
    T = to(384, 832)
    check(set .. ", turning: nothing is laid out before the menu", asked == nil and T.w == 20)
end

-- The option itself.
local clock, wide, log = 0, false, {}
love.timer = {getTime = function() return clock end}
love.graphics.getDimensions = function() if wide then return 832, 384 end return 384, 832 end
love.window = {getMode = function() return 1, 1, {} end, setMode = function(w, h) asked = w > h end}
G.FUNCS.wipe_on = function() log[#log + 1] = "wipe on" end
G.FUNCS.wipe_off = function() log[#log + 1] = "wipe off" end
G.save_settings = function() end
G.delete_run = function() log[#log + 1] = "run" end
G.main_menu = function() log[#log + 1] = G.F_PORTRAIT and "portrait menu" or "landscape menu" end
G.FILE_HANDLER = {}
G.E_MANAGER = {clear_queue = function() queue = {} end, add_event = function(_, e) queue[#queue + 1] = e end}
local function choose(option, turns)
    log, asked = {}, nil
    G.FUNCS.change_portrait_screen({to_key = option})
    for _ = 1, 100 do
        clock = clock + 0.1
        if queue[1] and queue[1].func() then table.remove(queue, 1) end
        if clock % 1 > 0.5 and turns and asked ~= nil then wide = asked end
    end
    return table.concat(log, ", ")
end
queue = {}
G.F_PORTRAIT = true
check("Orientation: portrait again does nothing", choose(1, true) == "", table.concat(log, ", "))
check("Orientation: to landscape", choose(2, true) == "wipe on, wipe off, run, landscape menu" and not G.F_PORTRAIT and not G.portrait_turning, table.concat(log, ", "))
check("Orientation: and back", choose(1, true) == "wipe on, wipe off, run, portrait menu" and G.F_PORTRAIT, table.concat(log, ", "))
check("Orientation: a phone that does not turn keeps what it had",
    choose(2, false) == "wipe on, wipe off, run, portrait menu" and G.F_PORTRAIT and G.SETTINGS.portrait_screen == 1, table.concat(log, ", "))

os.exit(failed == 0 and 0 or 1)
