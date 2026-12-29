-- Discord Rich Presence, built into the game: Options > Settings > Discord.
--
-- The status goes to the Discord app through Discord's own library, by its C interface.
-- tools/discord_sdk.py puts that in the APK. Without it, as on an iPhone, there is nothing
-- to load: no tab, and no work done.

local text = require "portrait_discord_text"

-- Public id of the "Balatro" application on Discord, not a secret.
local APPLICATION_ID = 1584301502133051394ULL
-- Its pictures, by their ids in the Developer Portal: that is what a status carries. Their names
-- are something the Discord app has to look up, and on a phone none of them showed.
-- One without an id here is not uploaded yet, and the joker stands in for it.
local PICTURES = {balatro_logo = '1587545836160680126', icon_joker = '1584508456302547004'}
local FIELD_LIMIT = 128     -- bytes Discord takes in one field
local INTERVAL = 5          -- seconds between looks at the game
local REFRESH = 60          -- the same status again, for a Discord opened after the game
local RETRY = 30            -- after an error, when Discord is closed or not installed

-- Off until the player turns it on: Discord's Developer Policy asks for their permission.
local DEFAULTS = {
    enabled = false, language = 'game',
    ante = true, blind = true, score = true, money = true, hands = true, discards = true,
    jokers = true, joker_names = true, deck = true, stake = true, run_time = true,
}

PORTRAIT_DISCORD = {}
local D = PORTRAIT_DISCORD

-- Kept with the game's own settings, so leaving the menu saves them.
function D.settings()
    local all = G.SETTINGS
    all.portrait_discord = all.portrait_discord or {}
    for key, value in pairs(DEFAULTS) do
        if all.portrait_discord[key] == nil then all.portrait_discord[key] = value end
    end
    return all.portrait_discord
end

-- ── Discord's library ──────────────────────────────────────────────────────

D.native = {}
local ffi
local lib       -- nil: not tried yet, false: not in this build
local load_error
local client, on_result, last_error

local function load_library()
    if lib ~= nil then return lib end
    lib = false
    if love.system.getOS() ~= 'Android' then return lib end
    ffi = require 'ffi'
    -- The part of the SDK's C interface used here, as discordpp.h calls it:
    -- https://discord.com/developers/docs/social-sdk/discordpp_8h_source.html
    pcall(ffi.cdef, [[
        typedef struct { const uint8_t *ptr; size_t size; } Discord_String;
        typedef struct { void *opaque; } Discord_Client;
        typedef struct { void *opaque; } Discord_ClientResult;
        typedef struct { void *opaque; } Discord_Activity;
        typedef struct { void *opaque; } Discord_ActivityAssets;
        typedef struct { void *opaque; } Discord_ActivityTimestamps;
        typedef void (*Discord_Client_UpdateRichPresenceCallback)(Discord_ClientResult *result, void *data);

        void Discord_Client_Init(Discord_Client *self);
        void Discord_Client_Drop(Discord_Client *self);
        void Discord_Client_SetApplicationId(Discord_Client *self, uint64_t id);
        void Discord_Client_UpdateRichPresence(Discord_Client *self, Discord_Activity *activity,
            Discord_Client_UpdateRichPresenceCallback done, void (*free_data)(void *), void *data);
        void Discord_Client_ClearRichPresence(Discord_Client *self);
        int32_t Discord_Client_GetVersionMajor(void);
        int32_t Discord_Client_GetVersionMinor(void);
        int32_t Discord_Client_GetVersionPatch(void);
        bool Discord_ClientResult_Successful(Discord_ClientResult *self);
        void Discord_ClientResult_ToString(Discord_ClientResult *self, Discord_String *text);
        void Discord_ClientResult_Drop(Discord_ClientResult *self);
        void Discord_Activity_Init(Discord_Activity *self);
        void Discord_Activity_Drop(Discord_Activity *self);
        void Discord_Activity_SetType(Discord_Activity *self, int32_t type);
        void Discord_Activity_SetSupportedPlatforms(Discord_Activity *self, int32_t platforms);
        void Discord_Activity_SetName(Discord_Activity *self, Discord_String text);
        void Discord_Activity_SetDetails(Discord_Activity *self, Discord_String *text);
        void Discord_Activity_SetState(Discord_Activity *self, Discord_String *text);
        void Discord_Activity_SetAssets(Discord_Activity *self, Discord_ActivityAssets *assets);
        void Discord_Activity_SetTimestamps(Discord_Activity *self, Discord_ActivityTimestamps *times);
        void Discord_ActivityAssets_Init(Discord_ActivityAssets *self);
        void Discord_ActivityAssets_Drop(Discord_ActivityAssets *self);
        void Discord_ActivityAssets_SetLargeImage(Discord_ActivityAssets *self, Discord_String *text);
        void Discord_ActivityAssets_SetLargeText(Discord_ActivityAssets *self, Discord_String *text);
        void Discord_ActivityAssets_SetSmallImage(Discord_ActivityAssets *self, Discord_String *text);
        void Discord_ActivityAssets_SetSmallText(Discord_ActivityAssets *self, Discord_String *text);
        void Discord_ActivityTimestamps_Init(Discord_ActivityTimestamps *self);
        void Discord_ActivityTimestamps_Drop(Discord_ActivityTimestamps *self);
        void Discord_ActivityTimestamps_SetStart(Discord_ActivityTimestamps *self, uint64_t start);
        void Discord_RunCallbacks(void);
        void Discord_Free(void *data);
    ]])
    local found, loaded = pcall(ffi.load, 'discord_partner_sdk')
    if found then lib = loaded else load_error = loaded end
    return lib
end

-- A view of a Lua string, good for the call it is made in: the SDK keeps its own copy.
local function view(words) return ffi.new('Discord_String', words, #words) end

function D.native.available() return load_library() and true or false end

function D.native.start()
    if client then return true end
    client = ffi.new('Discord_Client')
    lib.Discord_Client_Init(client)
    lib.Discord_Client_SetApplicationId(client, APPLICATION_ID)
    -- Made once and kept: the SDK calls it from RunCallbacks, in this thread.
    on_result = on_result or ffi.cast('Discord_Client_UpdateRichPresenceCallback', function(result)
        last_error = nil
        if not lib.Discord_ClientResult_Successful(result) then
            local message = ffi.new('Discord_String')
            lib.Discord_ClientResult_ToString(result, message)
            last_error = ffi.string(message.ptr, message.size)
            lib.Discord_Free(ffi.cast('void *', message.ptr))
        end
        lib.Discord_ClientResult_Drop(result)
    end)
    return true
end

function D.native.send(s)
    local activity = ffi.new('Discord_Activity')
    lib.Discord_Activity_Init(activity)
    lib.Discord_Activity_SetType(activity, 0) -- playing
    lib.Discord_Activity_SetSupportedPlatforms(activity, 16) -- Android
    lib.Discord_Activity_SetName(activity, view(s.name))
    lib.Discord_Activity_SetDetails(activity, view(s.details))
    lib.Discord_Activity_SetState(activity, view(s.state))

    local assets = ffi.new('Discord_ActivityAssets')
    lib.Discord_ActivityAssets_Init(assets)
    for _, part in ipairs({{'LargeImage', PICTURES[s.large_image]}, {'LargeText', s.large_text},
        {'SmallImage', PICTURES[s.small_image] or PICTURES.icon_joker}, {'SmallText', s.small_text}}) do
        if part[2] and part[2] ~= '' then lib['Discord_ActivityAssets_Set' .. part[1]](assets, view(part[2])) end
    end
    lib.Discord_Activity_SetAssets(activity, assets)
    lib.Discord_ActivityAssets_Drop(assets)

    if s.start > 0 then
        local times = ffi.new('Discord_ActivityTimestamps')
        lib.Discord_ActivityTimestamps_Init(times)
        lib.Discord_ActivityTimestamps_SetStart(times, s.start)
        lib.Discord_Activity_SetTimestamps(activity, times)
        lib.Discord_ActivityTimestamps_Drop(times)
    end

    lib.Discord_Client_UpdateRichPresence(client, activity, on_result, lib.Discord_Free, nil)
    lib.Discord_Activity_Drop(activity)
    return true
end

function D.native.pump() if client then lib.Discord_RunCallbacks() end end
jit.off(D.native.pump) -- LuaJIT may not be compiling a call that calls back into Lua
function D.native.clear() if client then lib.Discord_Client_ClearRichPresence(client) end end
function D.native.stop()
    D.native.clear()
    if client then lib.Discord_Client_Drop(client) end
    client = nil
end
function D.native.error() return last_error end

-- One line for Options > Diagnostics. The launcher's Java leaves its error in the environment.
function D.native.report()
    if not load_library() then return 'not loaded: ' .. tostring(load_error) end
    local version = ('SDK %d.%d.%d, '):format(lib.Discord_Client_GetVersionMajor(), lib.Discord_Client_GetVersionMinor(),
        lib.Discord_Client_GetVersionPatch())
    return version .. (os.getenv('BALATRO_DISCORD_ERROR') or last_error or (client and 'running' or 'loaded'))
end

-- ── Words ──────────────────────────────────────────────────────────────────

local other_languages = {}  -- localization/<code>.lua of a language the game is not running in

local function game_language()
    return G.SETTINGS.real_language or G.SETTINGS.language or 'en-us'
end

local function language()
    local chosen = D.settings().language
    if chosen ~= 'game' and (text.strings[chosen] or G.LANGUAGES and G.LANGUAGES[chosen]) then return chosen end
    return game_language()
end

local function word(key)
    local words = text.strings[language()] or text.strings['en-us']
    return words[key] or text.strings['en-us'][key]
end

-- The settings tab is in the game's language, whatever the status is in.
local function label(key)
    local words = text.strings[game_language()] or text.strings['en-us']
    return words[key] or text.strings['en-us'][key]
end

local function other_language(code)
    if other_languages[code] == nil then
        other_languages[code] = false
        local path = 'localization/' .. code .. '.lua'
        if love.filesystem.getInfo(path) then
            local ok, data = pcall(function() return love.filesystem.load(path)() end)
            if ok and type(data) == 'table' then other_languages[code] = data end
        end
    end
    return other_languages[code] or nil
end

local function localized(...)
    if type(localize) ~= 'function' then return nil end
    local ok, value = pcall(localize, ...)
    if ok and type(value) == 'string' and value ~= '' and value ~= 'ERROR' then return value end
end

-- The name the game gives a blind, Joker, deck or stake. In a language the game has no names
-- for, as Bulgarian without a mod, it is the one on the screen.
local function name_of(set, key)
    if not key then return nil end
    local code = language()
    if code ~= game_language() then
        local data = other_language(code)
        local entry = data and data.descriptions and data.descriptions[set] and data.descriptions[set][key]
        local name = entry and entry.name
        if type(name) == 'table' then name = name[1] end
        if type(name) == 'string' and name ~= '' then return name end
        if code == 'en-us' and set == 'Blind' and text.blinds_en[key] then return text.blinds_en[key] end
    end
    local name = localized({type = 'name_text', set = set, key = key})
    if name and name ~= key then return name end
    return set == 'Blind' and text.blinds_en[key] or nil
end

local function challenge_name(key)
    local code = language()
    if code ~= game_language() then
        local data = other_language(code)
        local names = data and data.misc and data.misc.challenge_names
        if names and names[key] then return names[key] end
    end
    local name = localized(key, 'challenge_names')
    return name ~= key and name or nil
end

-- What the language switch offers: the game's own, then every language the game
-- knows, those added by mods too. Bulgarian is always there: the game has none.
function D.languages()
    local entries, known = {}, G.LANGUAGES or {}
    if not known.bg then entries[1] = {key = 'bg', label = 'Български'} end
    for code, entry in pairs(known) do
        if type(entry) == 'table' and not entry.omit and type(entry.label) == 'string' and entry.label ~= '' then
            entries[#entries + 1] = {key = entry.key or code, label = entry.label}
        end
    end
    table.sort(entries, function(a, b) return a.label == b.label and a.key < b.key or a.label < b.label end)
    local names, keys = {label('game_language')}, {'game'}
    for _, entry in ipairs(entries) do
        names[#names + 1], keys[#keys + 1] = entry.label, entry.key
    end
    return names, keys
end

-- ── Status ─────────────────────────────────────────────────────────────────

local function number(value)
    if type(number_format) == 'function' then
        local ok, formatted = pcall(number_format, value)
        if ok and type(formatted) == 'string' then return formatted end
    end
    local digits = ('%d'):format(tonumber(value) or 0)
    return (digits:reverse():gsub('(%d%d%d)', '%1 '):reverse():gsub('^ ', ''))
end

-- Cuts at a whole letter: the byte after the cut must start one.
local function cut(value, limit)
    if #value <= limit then return value end
    local stop = limit - #'…'
    while stop > 0 do
        local next_byte = value:byte(stop + 1)
        if next_byte < 128 or next_byte >= 192 then break end
        stop = stop - 1
    end
    return value:sub(1, stop) .. '…'
end

local function join(parts) return table.concat(parts, ' · ') end

-- Leaves out what does not fit rather than cutting a number in half.
local function add(parts, value)
    if not value then return end
    parts[#parts + 1] = value
    if #join(parts) > FIELD_LIMIT then parts[#parts] = nil end
end

local function where()
    if G.STAGE == G.STAGES.MAIN_MENU or G.STATE == G.STATES.MENU or not G.GAME then return 'menu' end
    local overlay = G.OVERLAY_MENU
    if type(overlay) == 'table' and overlay.UIRoot and overlay:get_UIE_by_ID('you_win_UI') then return 'victory' end
    if G.STATE == G.STATES.GAME_OVER then return 'defeated' end
    if G.SETTINGS.paused then return 'paused' end
    if G.STATE == G.STATES.SHOP then return 'shop' end
    if G.STATE == G.STATES.BLIND_SELECT then return 'blind_select' end
    return 'playing'
end

local MARK = {victory = '🎉 ', defeated = '☠️ ', paused = '⏸️ ', shop = '🛒 '}

local function joker_names(limit, max_bytes)
    local names = {}
    for _, card in ipairs(G.jokers and G.jokers.cards or {}) do
        local center = card.config and card.config.center
        local name = center and name_of(center.set or 'Joker', center.key)
        if name then names[#names + 1] = max_bytes and cut(name, max_bytes) or name end
        if #names == limit then break end
    end
    if #names == 0 then return nil end
    if #G.jokers.cards > #names then names[#names + 1] = '…' end
    return table.concat(names, ', ')
end

local function tooltip(show)
    local game, parts = G.GAME, {}
    local back = game.selected_back
    local deck = back and back.effect and back.effect.center
    local stake = G.P_CENTER_POOLS and G.P_CENTER_POOLS.Stake and G.P_CENTER_POOLS.Stake[game.stake]
    if show.deck and deck then parts[#parts + 1] = word('deck') .. ': ' .. (name_of('Back', deck.key) or deck.name or '?') end
    if show.stake and stake then parts[#parts + 1] = word('stake') .. ': ' .. (name_of('Stake', stake.key) or stake.name or '?') end
    local names = show.jokers and show.joker_names and joker_names(4)
    if names then parts[#parts + 1] = word('jokers') .. ': ' .. names end
    return #parts > 0 and join(parts) or word('app_name')
end

local run, run_started    -- the run on screen and when this session first saw it

local function build()
    local show, place = D.settings(), where()
    local status = {name = word('app_name'), start = 0, large_image = 'balatro_logo', large_text = word('app_name'),
        small_image = 'icon_joker', small_text = word('app_name')}
    if place == 'menu' then
        run, run_started = nil, nil
        status.details, status.state = word('menu'), word('menu_state')
        return status
    end

    local game = G.GAME
    if game ~= run then run, run_started = game, os.time() end
    if show.run_time then status.start = run_started end

    local ante = show.ante and game.round_resets and (word('ante') .. ' ' .. tostring(game.round_resets.ante)) or nil
    local blind = game.blind and game.blind.config and game.blind.config.blind
    local parts = {}
    if place == 'playing' then
        local title = {ante}
        title[#title + 1] = show.blind and blind and name_of('Blind', blind.key) or nil
        status.details = #title > 0 and join(title) or word('playing')
    else
        status.details = (MARK[place] or '') .. word(place)
        add(parts, ante)
    end

    local round = game.current_round or {}
    if place == 'playing' or place == 'victory' or place == 'defeated' then
        if show.score then
            local target = show.blind and blind and blind.key and game.blind.chips
            add(parts, word('score') .. ': ' .. number(game.chips) .. (target and '/' .. number(target) or ''))
        end
    end
    if place ~= 'paused' and show.money then add(parts, word('money') .. ': $' .. number(game.dollars)) end
    if place == 'playing' then
        if show.hands and round.hands_left then add(parts, word('hands') .. ': ' .. round.hands_left) end
        if show.discards and round.discards_left then add(parts, word('discards') .. ': ' .. round.discards_left) end
    end
    if show.jokers and G.jokers and place ~= 'paused' and place ~= 'blind_select' then
        local slots = G.jokers.config and G.jokers.config.card_limit or #G.jokers.cards
        add(parts, '🃏 ' .. word('jokers') .. ': ' .. #G.jokers.cards .. '/' .. slots)
        if place == 'playing' and show.joker_names then add(parts, joker_names(2, 24)) end
    end
    status.state = #parts > 0 and join(parts) or word('playing')
    status.large_text = tooltip(show)

    if place == 'victory' then status.small_image, status.small_text = 'icon_win', word('victory')
    elseif place == 'defeated' then status.small_image, status.small_text = 'icon_lose', word('defeated')
    elseif game.challenge then
        status.small_image = 'icon_daily'
        status.small_text = challenge_name(game.challenge) or word('daily_challenge')
    end
    return status
end

-- ── Loop ───────────────────────────────────────────────────────────────────

local waited, last_key, last_sent, retry_at, broken = INTERVAL, nil, 0, 0, false

-- Send again at the next look at the game: after a change in the settings.
function D.reset() waited, last_key, last_sent, retry_at = INTERVAL, nil, 0, 0 end

local function tick(dt)
    if not (G and G.SETTINGS and D.native.available()) then return end
    D.native.pump()
    waited = waited + dt
    if waited < INTERVAL then return end
    waited = 0

    if not D.settings().enabled then
        if last_key then D.native.clear() last_key = nil end
        return
    end
    local now = os.time()
    if now < retry_at then return end
    if D.native.error() then last_key, last_sent = nil, 0 end

    local status = build()
    for _, field in ipairs({'details', 'state', 'large_text', 'small_text'}) do
        status[field] = cut(status[field], FIELD_LIMIT)
    end
    local key = table.concat({status.details, status.state, status.start, status.large_text, status.small_image, status.small_text}, '\n')
    if key == last_key and now - last_sent < REFRESH then return end
    local failing = D.native.error()
    if D.native.start() and D.native.send(status) then last_key, last_sent = key, now end
    if failing or not last_key then retry_at = now + RETRY end
end

local function report(err)
    broken = true
    print('Portrait Discord: ' .. tostring(err))
end

function D.update(dt)
    if broken then return end
    D.hook_settings()
    local ok, err = pcall(tick, dt)
    if not ok then report(err) end
end

function D.quit() pcall(D.native.stop) end

-- ── Options > Settings > Discord ───────────────────────────────────────────

local function row(nodes) return {n = G.UIT.R, config = {align = 'cm', padding = 0.03}, nodes = nodes} end

local function switch(key, words, wide)
    return create_toggle({col = true, label = words, label_scale = 0.36, w = wide and 4.4 or 2.7, scale = 0.8,
        ref_table = D.settings(), ref_value = key, callback = D.reset})
end

-- The option is drawn in the game's font, and English has no other alphabet in it.
local LATIN = {bg = 'Bulgarian', ru = 'Russian', ja = 'Japanese', ko = 'Korean',
    zh_CN = 'Chinese (Simplified)', zh_TW = 'Chinese (Traditional)'}

local function tab_content()
    local names, keys = D.languages()
    local font = G.LANG and G.LANG.font and G.LANG.font.FONT
    local current = 1
    for i, key in ipairs(keys) do
        if key == D.settings().language then current = i end
        if font and not font:hasGlyphs(names[i]) then names[i] = LATIN[key] or key end
    end
    local pairs_of = {
        {{'ante', label('ante')}, {'blind', label('blind')}},
        {{'score', label('score')}, {'money', label('money')}},
        {{'hands', label('hands')}, {'discards', label('discards')}},
        {{'jokers', label('jokers')}, {'joker_names', label('joker_names')}},
        {{'deck', label('deck')}, {'stake', label('stake')}},
        {{'run_time', label('run_time')}},
    }
    local rows = {
        row({switch('enabled', label('enabled'), true)}),
        row({create_option_cycle({w = 5, scale = 0.8, label = label('language'), options = names,
            opt_callback = 'portrait_discord_language', current_option = current, colour = G.C.BLUE})}),
    }
    for _, pair in ipairs(pairs_of) do
        local nodes = {}
        for _, item in ipairs(pair) do nodes[#nodes + 1] = switch(item[1], item[2]) end
        rows[#rows + 1] = row(nodes)
    end
    rows[#rows + 1] = row({{n = G.UIT.T, config = {text = label('note'), scale = 0.3, colour = G.C.UI.TEXT_LIGHT}}})
    return {n = G.UIT.ROOT, config = {align = 'cm', padding = 0.05, colour = G.C.CLEAR}, nodes = rows}
end

-- The game builds the settings tabs inside create_UIBox_settings, so the tab goes in as
-- they are handed to create_tabs. That needs no patch, and it leaves the lines alone that
-- Lovely mods look for.
function D.hook_settings()
    if D.settings_hooked or type(create_UIBox_settings) ~= 'function' then return end
    D.settings_hooked = true
    G.FUNCS.portrait_discord_language = function(args)
        local _, keys = D.languages()
        D.settings().language = keys[args.to_key] or 'game'
        D.reset()
    end
    local make_settings = create_UIBox_settings
    create_UIBox_settings = function(...)
        if not D.native.available() then return make_settings(...) end
        local make_tabs = create_tabs
        create_tabs = function(args, ...)
            create_tabs = make_tabs
            args.tabs[#args.tabs + 1] = {label = 'Discord', tab_definition_function = tab_content}
            return make_tabs(args, ...)
        end
        local ok, result = pcall(make_settings, ...)
        create_tabs = make_tabs
        if not ok then error(result, 0) end
        return result
    end
end

return D
