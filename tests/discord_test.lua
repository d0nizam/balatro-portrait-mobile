-- Discord Rich Presence: what the status says in each part of the game, how often it is sent,
-- and the Discord tab in Settings.
--
--     luajit tests/discord_test.lua
local here = arg[0]:match("^(.*)/[^/]+$") or "."
package.path = here .. "/../src/?.lua;" .. package.path

local failed = 0
local function check(name, got, want)
    if got == want then return print("ok   " .. name) end
    failed = failed + 1
    print(("FAIL %s\n       got  %s\n       want %s"):format(name, tostring(got), tostring(want)))
end
local function has(name, text, part) check(name, tostring(text):find(part, 1, true) ~= nil and part or text, part) end

local clock = 1000
os.time = function() return clock end
local system = "Android"
love = {system = {getOS = function() return system end}, filesystem = {getInfo = function() end}}
G = {
    STAGES = {MAIN_MENU = 1, RUN = 2}, STATES = {SELECTING_HAND = 1, GAME_OVER = 4, SHOP = 5, BLIND_SELECT = 7, MENU = 11},
    SETTINGS = {language = "en-us", paused = false}, FUNCS = {}, UIDEF = {}, C = {BLUE = {}, CLEAR = {}, UI = {TEXT_LIGHT = {}}},
    UIT = {ROOT = "ROOT", R = "R", C = "C", T = "T"},
    LANGUAGES = {["en-us"] = {key = "en-us", label = "English"}, de = {key = "de", label = "Deutsch"},
        bg = {key = "bg", label = "Български"}, all1 = {key = "all", label = "English", omit = true}},
}
require "portrait_discord"
local D = PORTRAIT_DISCORD

local sent, cleared, failing = {}, 0, nil
local function fake()
    sent, cleared, failing = {}, 0, nil
    D.native = {
        available = function() return true end,
        start = function() return true end,
        send = function(s) sent[#sent + 1] = s return true end,
        pump = function() end, clear = function() cleared = cleared + 1 end, stop = function() end,
        error = function() return failing end,
    }
    D.reset()
end
local function play(seconds)
    for _ = 1, seconds do clock = clock + 1 D.update(1) end
    return sent[#sent]
end
local function game(over)
    local g = {chips = 1200, dollars = 7, won = false, stake = 1, round_resets = {ante = 3},
        current_round = {hands_left = 3, discards_left = 2}, blind = {chips = 5000, config = {blind = {key = "bl_hook"}}}}
    for k, v in pairs(over or {}) do g[k] = v end
    return g
end
local function at(stage, state, g, paused, overlay)
    G.STAGE, G.STATE, G.GAME, G.SETTINGS.paused = stage, state, g, paused or false
    G.OVERLAY_MENU = overlay and {UIRoot = {}, get_UIE_by_ID = function(_, id) return id == overlay end} or nil
end

-- Nothing goes out before the player says so.
fake() at(2, 1, game()) play(120)
check("a new install: off, and nothing is sent", D.settings().enabled == false and #sent, 0)
D.settings().enabled = true

-- A round: sent once, then only the once-a-minute refresh.
fake() at(2, 1, game())
local s = play(50)
has("round: ante", s.details, "Ante 3") has("round: blind", s.details, "The Hook")
has("round: score", s.state, "1 200/5 000") has("round: money", s.state, "$7")
check("round: sent once while nothing changes", #sent, 1)
G.GAME.dollars = 9
play(6) check("round: a change is sent", #sent, 2)
play(70) check("round: refreshed once a minute", #sent, 3)
check("round: run time", s.start > 0, true)

-- After a win the run goes on in endless.
fake() at(2, 1, game({won = true, round_resets = {ante = 9}}), true, "you_win_UI")
has("win screen: victory", play(5).details, "Victory!")
at(2, 1, G.GAME)
has("endless: the blind again", play(5).details, "Ante 9 · The Hook")
at(2, 5, G.GAME)
has("endless: the shop", play(5).details, "In the shop")
at(2, 1, G.GAME, true, "other_menu")
has("endless: a menu is a pause", play(5).details, "Paused")
at(2, 4, G.GAME)
s = play(5)
has("endless: losing is not a victory", s.details, "Run over") check("endless: lose icon", s.small_image, "icon_lose")
at(2, 4, game())
has("a lost run", play(5).details, "Run over")

-- The title screen keeps a sample run in G.GAME.
fake() at(1, 11, game({round_resets = {ante = 1}}))
s = play(58)
check("menu: details", s.details, "In the main menu") check("menu: no run time", s.start, 0)
check("menu: sent once", #sent, 1)
at(1, 11, G.GAME, true, "options")
s = play(6)
check("menu with Options open: still the menu", s.details, "In the main menu")

-- Settings.
fake() at(2, 1, game())
local set = D.settings()
check("kept with the game's settings", G.SETTINGS.portrait_discord, set)
play(5) set.enabled = false play(5)
check("off: the status is cleared", cleared, 1) play(20) check("off: nothing is sent", #sent, 1)
set.enabled = true play(5) check("on again: sent at once", #sent, 2)
set.blind, set.money = false, false
s = play(5)
check("hidden blind", s.details:find("Hook", 1, true), nil) check("hidden money", s.state:find("$", 1, true), nil)
G.SETTINGS.portrait_discord = {enabled = true, jokers = false}
check("a setting added later gets its default", D.settings().deck, true)
check("and the saved ones stay", D.settings().jokers, false)
G.SETTINGS.portrait_discord = {enabled = true}

-- Discord missing: tried again, not every five seconds.
fake() at(2, 1, game()) failing = "no Discord"
play(60)
check("failing: a retry every 30 s", #sent <= 3, true)

-- What Options > Diagnostics says about it, on a build without the library.
local without = loadfile(here .. "/../src/portrait_discord.lua")
local kept = PORTRAIT_DISCORD
has("diagnostics: why there is no Discord", without().native.report(), "not loaded")
PORTRAIT_DISCORD = kept

-- Long names stay inside Discord's 128 bytes, without half a letter.
fake() at(2, 1, game())
G.jokers = {config = {card_limit = 5}, cards = {}}
localize = function(a) return type(a) == "table" and string.rep("Много дълго име ", 12) or "ERROR" end
for i = 1, 5 do G.jokers.cards[i] = {config = {center = {key = "j_" .. i, set = "Joker"}}} end
s = play(5)
for _, field in ipairs({"details", "state", "large_text", "small_text"}) do
    check(field .. ": at most 128 bytes", #s[field] <= 128, true)
    check(field .. ": whole letters", s[field]:gsub("[%z\1-\127\194-\244][\128-\191]*", ""), "")
end
localize, G.jokers = nil, nil

-- Languages.
set = D.settings()
local names, keys = D.languages()
check("languages: the game's first", keys[1], "game") check("languages: no helper entries", #keys, 4) check("names too", #names, 4)
set.language = "de" fake() at(1, 11, game()) has("a chosen language", play(5).details, "Im Hauptmenü")
local bulgarian = G.LANGUAGES.bg
G.LANGUAGES.bg = nil
names, keys = D.languages()
check("languages: Bulgarian without a mod for it", names[4] .. keys[4], "Българскиbg")
set.language = "bg" fake() has("and its status", play(5).details, "В главното меню")
G.LANGUAGES.bg = bulgarian
names, keys = D.languages()
set.language = "game" G.SETTINGS.language = "bg" fake() has("the game's language", play(5).details, "В главното меню")
has("in the words of the Bulgarian translation", sent[1].state, "Готов за нова партия")
G.SETTINGS.language = "en-us"

-- A language the game has no names for takes them from the screen.
set.language = "bg" fake() at(2, 1, game({selected_back = {effect = {center = {key = "b_red", name = "Red Deck"}}}}))
G.P_CENTER_POOLS = {Stake = {{key = "stake_white", name = "White Chip"}}}
G.jokers = {config = {card_limit = 5}, cards = {{config = {center = {key = "j_joker", set = "Joker"}}}}}
localize = function(a) return type(a) == "table" and ({b_red = "Red Deck", stake_white = "White Stake", j_joker = "Joker", bl_hook = "The Hook"})[a.key] or "ERROR" end
s = play(5)
check("Bulgarian without its own names", s.large_text, "Тесте: Red Deck · Залог: White Stake · Жокери: Joker")
has("and the blind's", s.details, "Анте 3 · The Hook")
localize, G.jokers, G.P_CENTER_POOLS, set.language = nil, nil, nil, "game"

-- The tab.
local toggles, made = {}, nil
create_toggle = function(a) toggles[#toggles + 1] = a return {n = "C", config = {}, nodes = {}} end
create_option_cycle = function(a) return {n = "R", config = a, nodes = {}} end
create_tabs = function(a) made = a return a end
local game_tabs = create_tabs
create_UIBox_settings = function() return create_tabs({tabs = {{label = "Game", chosen = true}, {label = "Graphics"}, {label = "Audio"}}}) end
fake() at(1, 11, game()) play(1)
create_UIBox_settings()
check("tab: fourth and last", #made.tabs == 4 and made.tabs[4].label, "Discord")
check("tab: Game stays chosen", made.tabs[1].chosen, true)
check("tab: create_tabs is put back", create_tabs, game_tabs)
local tab = made.tabs[4].tab_definition_function()
-- The font of the English game has no Cyrillic in it.
G.LANG = {font = {FONT = {hasGlyphs = function(_, s) return not s:find("[\208-\209]") end}}}
local shown
create_option_cycle = function(a) shown = a.options return {n = "R", config = a, nodes = {}} end
toggles = {} made.tabs[4].tab_definition_function()
check("tab: a language in letters the font does not have", table.concat(shown, ", "), "Game language, Deutsch, English, Bulgarian")
G.LANG = nil
check("tab: root", tab.n, "ROOT") check("tab: 12 switches", #toggles, 12)
for _, t in ipairs(toggles) do
    if type(D.settings()[t.ref_value]) ~= "boolean" then check("switch " .. tostring(t.label), t.ref_value, "a setting") end
end
G.FUNCS.portrait_discord_language({to_key = 2})
check("tab: picking a language", D.settings().language, keys[2])
D.native.available = function() return false end
create_UIBox_settings() check("no Discord in this build: no tab", #made.tabs, 3)
fake() system = "iOS" D.native.available = nil
package.loaded.portrait_discord = nil require "portrait_discord"
check("iPhone: not available", PORTRAIT_DISCORD.native.available(), false)

-- A bug in here must not take the game down.
PORTRAIT_DISCORD.native = {available = function() return true end, start = function() error("boom") end, pump = function() end,
    error = function() end}
check("an error stays inside", pcall(function() for _ = 1, 10 do PORTRAIT_DISCORD.update(1) end end), true)

if failed > 0 then print(failed .. " failed") os.exit(1) end
print("all passed")
