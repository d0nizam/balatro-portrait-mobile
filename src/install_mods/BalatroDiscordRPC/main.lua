-- Balatro Discord Rich Presence (Android native integration)
local MOD = SMODS.current_mod
local CFG = MOD.config

local function log(message)
    if type(sendErrorMessage) == 'function' then
        pcall(sendErrorMessage, tostring(message), 'BalatroDiscordRPC')
    else
        print('[BalatroDiscordRPC] ' .. tostring(message))
    end
end

local function load_module(relative_path)
    local chunk, err = SMODS.load_file(relative_path, MOD.id)
    if not chunk then
        log('Не може да зареди ' .. relative_path .. ': ' .. tostring(err))
        return nil
    end
    local ok, result = pcall(chunk)
    if not ok then
        log('Грешка в ' .. relative_path .. ': ' .. tostring(result))
        return nil
    end
    return result
end

local native = load_module('lib/native.lua')
local localization = load_module('lib/localization.lua')
local game_state = load_module('lib/game_state.lua')
local presence = load_module('lib/presence.lua')

if not (native and localization and game_state and presence) then
    log('Модът не е зареден докрай. Провери файловете в папката му.')
    return
end

-- Bulgarian is the default when the user's translation is active. "game" mode
-- reads the exact strings returned by Balatro's localize() at runtime.
if type(CFG.language) ~= 'string' then CFG.language = 'game' end
if type(CFG.update_interval) ~= 'number' then CFG.update_interval = 5 end

local original_update = love and love.update
if love then
    love.update = function(dt, ...)
        if original_update then original_update(dt, ...) end
        -- Discord's SDK pumps async callbacks on the main game thread.
        native.run_callbacks()
        presence.tick(dt, CFG, game_state, native, localization)
    end

    local original_quit = love.quit
    love.quit = function(...)
        presence.on_quit(native)
        if original_quit then return original_quit(...) end
        return false
    end
end

local function row(children)
    return {
        n = G.UIT.R,
        config = { align = 'cm', padding = 0.06, colour = G.C.CLEAR },
        nodes = children
    }
end

local function label(text)
    return {
        n = G.UIT.T,
        config = { text = text, scale = 0.32, colour = G.C.UI.TEXT_LIGHT }
    }
end

local function toggle(key, ref)
    return create_toggle({
        label = localization.t(key, CFG),
        ref_table = CFG,
        ref_value = ref,
        w = 4.5,
        scale = 0.8
    })
end

MOD.config_tab = function()
    local lang = localization.language(CFG)
    local app_label = lang == 'bg' and 'Идентификатор на Discord приложението' or 'Discord Application ID'
    local app_hint = lang == 'bg' and 'Въведи числовия Application ID' or 'Enter numeric Application ID'
    local language_label = lang == 'bg' and 'Език на статуса' or 'Presence language'

    local nodes = {
        row({ label(lang == 'bg' and 'Discord Rich Presence за Android' or 'Discord Rich Presence for Android') }),
        row({ toggle('bdrpc_enabled', 'enabled') }),
        row({ label(app_label) }),
        row({ create_text_input({
            w = 4.8,
            max_length = 22,
            prompt_text = app_hint,
            ref_table = CFG,
            ref_value = 'application_id',
            text_scale = 0.35
        }) }),
        row({ label(language_label) }),
        row({ create_option_cycle({
            options = lang == 'bg' and { 'Като езика на играта', 'Български', 'Английски' } or { 'Game language', 'Bulgarian', 'English' },
            opt_callback = 'bdrpc_set_language',
            current_option = CFG.language == 'bg' and 2 or (CFG.language == 'en' and 3 or 1),
            colour = G.C.BLUE,
            w = 4.8,
            scale = 0.8
        }) }),
        row({ toggle('bdrpc_show_ante', 'show_ante'), toggle('bdrpc_show_blind', 'show_blind') }),
        row({ toggle('bdrpc_show_score', 'show_score'), toggle('bdrpc_show_money', 'show_money') }),
        row({ toggle('bdrpc_show_hands', 'show_hands'), toggle('bdrpc_show_discards', 'show_discards') }),
        row({ toggle('bdrpc_show_jokers', 'show_jokers'), toggle('bdrpc_show_joker_names', 'show_joker_names') }),
        row({ toggle('bdrpc_show_elapsed', 'show_elapsed') }),
        row({ label(lang == 'bg' and 'Необходима е инсталирана и вписана Discord Android апликация.' or 'The Discord Android app must be installed and signed in.') })
    }

    return {
        n = G.UIT.ROOT,
        config = { emboss = 0.05, r = 0.1, minw = 8, minh = 5, align = 'cm', padding = 0.2, colour = G.C.BLACK },
        nodes = nodes
    }
end

G.FUNCS.bdrpc_set_language = function(args)
    local option = args and args.to_key
    local selected = tonumber(args and args.cycle_config and args.cycle_config.current_option) or 1
    if selected == 2 then CFG.language = 'bg'
    elseif selected == 3 then CFG.language = 'en'
    else CFG.language = 'game' end
    presence.reset()
    SMODS.save_mod_config(MOD)
end

log('Модът е зареден. Въведи Discord Application ID в настройките му.')
