-- Run from the repository root or from discord-rpc/ with:
--   texlua discord-rpc/tests/lua_presence_smoke.lua
-- The script checks Lua syntax and exercises the presence builder with a mock
-- game state/native bridge. It does not replace an in-game/device test.
local info = debug and debug.getinfo and debug.getinfo(1, 'S')
local script = (info and info.source and info.source:gsub('^@', ''))
    or (arg and arg[0]) or 'discord-rpc/tests/lua_presence_smoke.lua'
local tests_dir = script:match('^(.*)[/\\][^/\\]+$') or '.'
local repo_root = tests_dir .. '/../..'
local mod_root = repo_root .. '/src/install_mods/BalatroDiscordRPC/'

local source_files = {
    'main.lua',
    'config.lua',
    'lib/game_state.lua',
    'lib/localization.lua',
    'lib/native.lua',
    'lib/presence.lua',
    'localization/bg.lua',
    'localization/en-us.lua'
}
for _, filename in ipairs(source_files) do
    local chunk, err = loadfile(mod_root .. filename)
    assert(chunk, filename .. ': ' .. tostring(err))
end

local presence = dofile(mod_root .. 'lib/presence.lua')
local current_game = {}
local updates = {}
local native = {
    ensure = function(id)
        return id == presence.DEFAULT_APPLICATION_ID
    end,
    update = function(name, details, state, timestamp, large_image, large_text, small_image, small_text)
        updates[#updates + 1] = {name, details, state, timestamp, large_image, large_text, small_image, small_text}
        return true
    end,
    clear = function() end,
    get_error = function() return nil end
}
local translations = {
    app_name = 'Балатро',
    playing = 'Играе Балатро',
    menu = 'В главното меню',
    menu_state = 'Готов за нова игра',
    paused = 'На пауза',
    shop = 'В магазина',
    blind_select = 'Избира блайнд',
    victory = 'Победа!',
    defeated = 'Край на играта',
    score = 'Резултат',
    jokers = 'Жокери',
    deck = 'Колода',
    stake = 'Залог'
}
local localization = {
    language = function() return 'bg' end,
    t = function(key) return translations[key] or key end,
    game_label = function(_, _, bg_fallback) return bg_fallback end
}
local config = {
    enabled = true,
    language = 'bg',
    update_interval = 5,
    show_ante = true,
    show_blind = true,
    show_score = true,
    show_money = true,
    show_hands = true,
    show_discards = true,
    show_jokers = true,
    show_joker_names = true,
    show_deck = true,
    show_stake = true,
    show_elapsed = false
}
local game_state = {
    collect = function()
        return {
            game = current_game,
            in_menu = false,
            paused = false,
            in_shop = false,
            choosing_blind = false,
            ante = 8,
            blind_name = 'Голям блайнд',
            score = 125430,
            blind_target = 250000,
            money = 42,
            hands_left = 3,
            discards_left = 2,
            joker_count = 5,
            joker_capacity = 5,
            joker_names = {'Жокер едно', 'Жокер две'},
            deck_name = 'Red Deck',
            stake_name = 'White Stake'
        }
    end
}

presence.tick(5, config, game_state, native, localization)
assert(#updates == 1, 'presence should be sent once')
assert(updates[1][1] == 'Балатро', 'Bulgarian activity name should be used')
assert(updates[1][2] == 'Анте 8 · Голям блайнд', 'translated blind and Ante should be used')
assert(updates[1][3]:find('Резултат', 1, true), 'Bulgarian score should be present')
assert(updates[1][3]:find('Изхвърляния', 1, true), 'Bulgarian discard label should be present')
assert(updates[1][4] == 0, 'timer should be hidden when disabled')
assert(updates[1][5] == 'balatro_logo', 'large image asset key should be sent')
assert(type(updates[1][6]) == 'string' and #updates[1][6] >= 2, 'large image tooltip should be sent')
assert(updates[1][6]:find('Жокери', 1, true), 'large image tooltip should list Joker names when enabled')
assert(updates[1][6]:find('Red Deck', 1, true), 'large image tooltip should include the deck name')
assert(updates[1][6]:find('White Stake', 1, true), 'large image tooltip should include the stake name')
assert(updates[1][7] == 'icon_joker', 'default small image asset key should be sent')
assert(type(updates[1][8]) == 'string' and #updates[1][8] >= 2, 'small image tooltip should be sent')

config.show_elapsed = true
presence.reset()
presence.tick(5, config, game_state, native, localization)
assert(updates[#updates][4] > 0, 'timer should use a Unix timestamp when enabled')

-- The bundled public Application ID is always used; no settings field is needed.
assert(type(presence.DEFAULT_APPLICATION_ID) == 'string' and #presence.DEFAULT_APPLICATION_ID >= 17,
    'bundled default Application ID should be a numeric ID')

-- Large translated Joker names must not push the Discord fields over the
-- conservative 128-byte limit or produce malformed UTF-8 endings.
game_state.collect = function()
    return {
        game = current_game,
        in_menu = false,
        paused = false,
        in_shop = false,
        choosing_blind = false,
        ante = 12,
        blind_name = string.rep('Много дълго име на блайнд ', 12),
        score = 999999999,
        blind_target = 999999999,
        money = 999999,
        hands_left = 99,
        discards_left = 99,
        joker_count = 5,
        joker_capacity = 5,
        joker_names = {string.rep('Много дълго име на жокер ', 8), string.rep('Друг дълъг жокер ', 8)}
    }
end
presence.reset()
presence.tick(5, config, game_state, native, localization)
local latest = updates[#updates]
assert(#latest[2] <= 128 and #latest[3] <= 128, 'Discord fields must not exceed 128 UTF-8 bytes')
assert(latest[2]:sub(-3) == '…', 'truncated details should end with a complete ellipsis')

-- Language selector: game languages plus languages registered by mods
-- (G.LANGUAGES, e.g. BalatroBulgarian's SMODS.Language entry), minus helpers.
local loc = dofile(mod_root .. 'lib/localization.lua')
G = {
    SETTINGS = { language = 'en-us', real_language = 'en-us' },
    LANGUAGES = {
        ['en-us'] = { key = 'en-us', label = 'English' },
        ['de'] = { key = 'de', label = 'Deutsch' },
        ['bg'] = { key = 'bg', label = 'Български' }, -- added by a Steamodded mod
        ['all1'] = { key = 'all', label = 'English', omit = true },
    },
}
local options, keys = loc.language_options({ language = 'game' })
assert(keys[1] == 'game', 'first language option should be Game language')
assert(#keys == 4 and #options == 4, 'language list should include game languages and the mod language')
local seen = {}
for _, key in ipairs(keys) do seen[key] = true end
assert(seen['en-us'] and seen['de'] and seen['bg'], 'all game and mod languages should be listed')
assert(not seen['all'], 'omit helper entries should be hidden')
assert(loc.language_key(loc.language_index({ language = 'bg' }), { language = 'bg' }) == 'bg',
    'selected language key should round-trip through the option list')
assert(loc.t('menu', { language = 'de' }) == 'Im Hauptmenü', 'forced built-in language should use its strings')
assert(loc.t('playing', { language = 'bg' }) == 'Играе Балатро', 'mod language strings should remain available')

print('Lua syntax and presence smoke tests passed.')
