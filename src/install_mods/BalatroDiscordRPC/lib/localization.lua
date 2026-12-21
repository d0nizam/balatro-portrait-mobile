-- Localization helper. In "game" mode, game-localized labels are read through
-- Balatro's localize() function, so the game's active translation remains the
-- single source of truth. In forced modes, short UI/status labels come from this
-- mod's own locale files.
local M = {}

local function safe_localize(key, fallback)
    if type(localize) == 'function' then
        local ok, value = pcall(localize, key)
        if ok and type(value) == 'string' and value ~= 'ERROR' and value ~= key then return value end
    end
    return fallback
end

function M.language(config)
    local selected = config and config.language or 'game'
    if selected == 'bg' or selected == 'en' then return selected end

    local settings = G and G.SETTINGS
    if settings then
        local game_language = tostring(settings.language or ''):lower():gsub('_', '-')
        local real_language = tostring(settings.real_language or ''):lower():gsub('_', '-')
        if game_language == 'bg' or real_language == 'bg' then return 'bg' end
        if game_language == 'en' or game_language == 'en-us' or real_language == 'en' or real_language == 'en-us' then
            return 'en'
        end
    end
    return 'en'
end

function M.t(key, config, fallback)
    -- Prefer Steamodded's own localization lookup so the mod's locale files
    -- participate in the same language system as the game and other mods.
    if type(localize) == 'function' then
        local ok, value = pcall(localize, key)
        if ok and type(value) == 'string' and value ~= 'ERROR' and value ~= key then
            return value
        end
    end
    local language = M.language(config)
    local group = language == 'bg' and 'bg' or 'en'
    local dictionary = M.strings[group] or {}
    return dictionary[key] or fallback or key
end

function M.game_label(key, config, bg_fallback, en_fallback)
    local language = M.language(config)
    if config and config.language == 'game' then
        local fallback = language == 'bg' and bg_fallback or en_fallback
        return safe_localize(key, fallback)
    end
    return language == 'bg' and (bg_fallback or key) or (en_fallback or key)
end


M.blinds_en = {
    ['bl_arm'] = 'The Arm',
    ['bl_big'] = 'Big Blind',
    ['bl_club'] = 'The Club',
    ['bl_eye'] = 'The Eye',
    ['bl_final_acorn'] = 'Amber Acorn',
    ['bl_final_bell'] = 'Cerulean Bell',
    ['bl_final_heart'] = 'Crimson Heart',
    ['bl_final_leaf'] = 'Verdant Leaf',
    ['bl_final_vessel'] = 'Violet Vessel',
    ['bl_fish'] = 'The Fish',
    ['bl_flint'] = 'The Flint',
    ['bl_goad'] = 'The Goad',
    ['bl_head'] = 'The Head',
    ['bl_hook'] = 'The Hook',
    ['bl_house'] = 'The House',
    ['bl_manacle'] = 'The Manacle',
    ['bl_mark'] = 'The Mark',
    ['bl_mouth'] = 'The Mouth',
    ['bl_needle'] = 'The Needle',
    ['bl_ox'] = 'The Ox',
    ['bl_pillar'] = 'The Pillar',
    ['bl_plant'] = 'The Plant',
    ['bl_psychic'] = 'The Psychic',
    ['bl_serpent'] = 'The Serpent',
    ['bl_small'] = 'Small Blind',
    ['bl_tooth'] = 'The Tooth',
    ['bl_wall'] = 'The Wall',
    ['bl_water'] = 'The Water',
    ['bl_wheel'] = 'The Wheel',
    ['bl_window'] = 'The Window',
}

M.strings = {
    bg = {
        app_name = 'Балатро',
        menu = 'В главното меню',
        menu_state = 'Готов за нова игра',
        playing = 'Играе Балатро',
        shop = 'В магазина',
        blind_select = 'Избира блайнд',
        paused = 'На пауза',
        victory = 'Победа!',
        defeated = 'Край на играта',
        score = 'Резултат',
        money = 'Пари',
        hands = 'Ръце',
        discards = 'Изхвърляния',
        jokers = 'Жокери',
        run_time = 'Време',
        native_missing = 'Липсва native Discord компонентът.',
        id_missing = 'Въведи Discord Application ID в настройките на мода.'
    },
    en = {
        app_name = 'Balatro',
        menu = 'In the main menu',
        menu_state = 'Ready for a new run',
        playing = 'Playing Balatro',
        shop = 'In the shop',
        blind_select = 'Choosing a blind',
        paused = 'Paused',
        victory = 'Victory!',
        defeated = 'Run over',
        score = 'Score',
        money = 'Money',
        hands = 'Hands',
        discards = 'Discards',
        jokers = 'Jokers',
        run_time = 'Time',
        native_missing = 'The native Discord component is missing.',
        id_missing = 'Enter a Discord Application ID in the mod settings.'
    }
}

return M
