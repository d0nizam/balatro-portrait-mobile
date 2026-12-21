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
        return id == '123456789012345678' or id == presence.DEFAULT_APPLICATION_ID
    end,
    update = function(name, details, state, timestamp)
        updates[#updates + 1] = {name, details, state, timestamp}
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
    jokers = 'Жокери'
}
local localization = {
    language = function() return 'bg' end,
    t = function(key) return translations[key] or key end,
    game_label = function(_, _, bg_fallback) return bg_fallback end
}
local config = {
    enabled = true,
    application_id = '123456789012345678',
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
            joker_names = {'Жокер едно', 'Жокер две'}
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

config.show_elapsed = true
presence.reset()
presence.tick(5, config, game_state, native, localization)
assert(updates[#updates][4] > 0, 'timer should use a Unix timestamp when enabled')

-- An empty settings field falls back to the bundled public Application ID.
config.application_id = ''
presence.reset()
local updates_before = #updates
presence.tick(5, config, game_state, native, localization)
assert(#updates == updates_before + 1, 'empty application_id should use the bundled default ID')
assert(type(presence.DEFAULT_APPLICATION_ID) == 'string' and #presence.DEFAULT_APPLICATION_ID >= 17,
    'bundled default Application ID should be a numeric ID')
config.application_id = '123456789012345678'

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

print('Lua syntax and presence smoke tests passed.')
