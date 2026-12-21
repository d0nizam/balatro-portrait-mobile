-- Builds compact Discord status strings and controls throttling/run timestamps.
-- Discord renders Details and State separately (128 UTF-8 bytes each).
local M = {}
-- Public Discord Application ID bundled with the mod. It is not a secret; all
-- users share it and no settings field is needed.
local DEFAULT_APPLICATION_ID = '1584301502133051394'
M.DEFAULT_APPLICATION_ID = DEFAULT_APPLICATION_ID
local last_async_error = nil
local previous_payload
local run_started_at
local last_run_ref
local last_application_id
local accumulator = 0
local native_warning_shown = false
local last_update_at = 0

local FIELD_LIMIT = 128

local function safe_number(value)
    value = tonumber(value) or 0
    if type(number_format) == 'function' then
        local ok, formatted = pcall(number_format, value)
        if ok and type(formatted) == 'string' then return formatted end
    end
    local s = tostring(math.floor(value))
    local sign = ''
    if s:sub(1, 1) == '-' then sign, s = '-', s:sub(2) end
    local reversed = s:reverse():gsub('(%d%d%d)', '%1 '):reverse()
    return sign .. reversed:gsub('^ ', ''):gsub(' $', '')
end

local function utf8_truncate(value, max_bytes)
    value = tostring(value or '')
    if #value <= max_bytes then return value end
    local suffix = '…'
    local limit = math.max(0, max_bytes - #suffix)
    local cut = limit
    while cut > 0 do
        local byte = value:byte(cut)
        if not byte or byte < 128 or byte >= 192 then break end
        cut = cut - 1
    end
    if cut > 0 then
        local lead = value:byte(cut)
        local expected = 1
        if lead >= 240 then expected = 4 elseif lead >= 224 then expected = 3 elseif lead >= 192 then expected = 2 end
        if cut + expected - 1 > limit then cut = cut - 1 end
    end
    return value:sub(1, math.max(0, cut)) .. suffix
end

local function join(parts)
    local out = {}
    for _, value in ipairs(parts) do
        if value ~= nil and tostring(value) ~= '' then out[#out + 1] = tostring(value) end
    end
    return table.concat(out, ' · ')
end

local function append_if_fits(parts, value, limit)
    if value == nil or value == '' then return false end
    local candidate = {}
    for index, part in ipairs(parts) do candidate[index] = part end
    candidate[#candidate + 1] = value
    if #join(candidate) > (limit or FIELD_LIMIT) then return false end
    parts[#parts + 1] = value
    return true
end

local function blind_name(data)
    if data.blind_name and data.blind_name ~= '' then return data.blind_name end
    return nil
end

local function joker_summary(data, config, tr)
    if not config.show_jokers or data.joker_count == nil then return nil end
    return '🃏 ' .. tr('jokers') .. ': ' .. tostring(data.joker_count) .. '/' .. tostring(data.joker_capacity or data.joker_count)
end

local function append_metrics(parts, data, config, tr, labels)
    if config.show_score and data.score ~= nil then
        local value = tr('score') .. ': ' .. safe_number(data.score)
        if config.show_blind and data.blind_target and data.blind_target > 0 then
            value = value .. '/' .. safe_number(data.blind_target)
        end
        append_if_fits(parts, value)
    end
    if config.show_money and data.money ~= nil then
        append_if_fits(parts, labels.money .. ': $' .. safe_number(data.money))
    end
    if config.show_hands and data.hands_left ~= nil then
        append_if_fits(parts, labels.hands .. ': ' .. tostring(data.hands_left))
    end
    if config.show_discards and data.discards_left ~= nil then
        append_if_fits(parts, labels.discards .. ': ' .. tostring(data.discards_left))
    end

    local jokers = joker_summary(data, config, tr)
    if jokers then
        append_if_fits(parts, jokers)
        if config.show_joker_names and type(data.joker_names) == 'table' and #data.joker_names > 0 then
            local names = {}
            for index = 1, math.min(2, #data.joker_names) do
                names[#names + 1] = utf8_truncate(data.joker_names[index], 24)
            end
            if #data.joker_names > 2 then names[#names + 1] = '…' end
            -- Joker names are optional details: do not cut them in half if the
            -- status line has already reached Discord's byte limit.
            append_if_fits(parts, table.concat(names, ', '))
        end
    end
end

local function build_payload(data, config, loc)
    local language = loc.language(config)
    local tr = function(key, fallback) return loc.t(key, config, fallback) end
    local game_ante = loc.game_label('k_ante', config, 'Анте', 'Ante')
    local game_money = loc.game_label('k_money', config, 'Пари', 'Money')
    local game_hands = loc.game_label('k_hud_hands', config, 'Ръце', 'Hands')
    local game_discards = loc.game_label('k_hud_discards', config, 'Изхвърляния', 'Discards')
    local labels = { money = game_money, hands = game_hands, discards = game_discards }

    local details
    local state_parts = {}
    local timestamp = 0

    if data.paused then
        details = '⏸️ ' .. tr('paused')
        if config.show_ante and data.ante then append_if_fits(state_parts, game_ante .. ' ' .. tostring(data.ante)) end
        append_if_fits(state_parts, tr('playing'))
    elseif data.in_menu then
        details = tr('menu')
        append_if_fits(state_parts, tr('menu_state'))
    elseif data.game_over then
        details = data.victory and ('🎉 ' .. tr('victory')) or ('☠️ ' .. tr('defeated'))
        if config.show_ante and data.ante then append_if_fits(state_parts, game_ante .. ' ' .. tostring(data.ante)) end
        append_metrics(state_parts, data, config, tr, labels)
    elseif data.in_shop then
        details = '🛒 ' .. tr('shop')
        if config.show_ante and data.ante then append_if_fits(state_parts, game_ante .. ' ' .. tostring(data.ante)) end
        if config.show_money and data.money ~= nil then
            append_if_fits(state_parts, game_money .. ': $' .. safe_number(data.money))
        end
        local jokers = joker_summary(data, config, tr)
        if jokers then append_if_fits(state_parts, jokers) end
    elseif data.choosing_blind then
        details = tr('blind_select')
        if config.show_ante and data.ante then append_if_fits(state_parts, game_ante .. ' ' .. tostring(data.ante)) end
        if config.show_money and data.money ~= nil then
            append_if_fits(state_parts, game_money .. ': $' .. safe_number(data.money))
        end
    else
        local ante_text = config.show_ante and data.ante and (game_ante .. ' ' .. tostring(data.ante)) or nil
        local current_blind = config.show_blind and blind_name(data) or nil
        details = join({ante_text, current_blind})
        if details == '' then details = tr('playing') end
        append_metrics(state_parts, data, config, tr, labels)
        timestamp = (config.show_elapsed and run_started_at) or 0
    end

    if data.paused or data.game_over or data.in_shop or data.choosing_blind then
        timestamp = (config.show_elapsed and run_started_at) or 0
    end

    local state = join(state_parts)
    if state == '' then state = tr('playing') end

    -- Discord Rich Presence artwork keys (uploaded to the Discord application
    -- in Developer Portal -> Rich Presence -> Art Assets with these exact names).
    local large_image = 'balatro_logo'
    local tooltip_parts = {}
    if config.show_deck ~= false and data.deck_name then
        tooltip_parts[#tooltip_parts + 1] = tr('deck') .. ': ' .. tostring(data.deck_name)
    end
    if config.show_stake ~= false and data.stake_name then
        tooltip_parts[#tooltip_parts + 1] = tr('stake') .. ': ' .. tostring(data.stake_name)
    end
    if config.show_jokers and config.show_joker_names and type(data.joker_names) == 'table' and #data.joker_names > 0 then
        local names = {}
        for index = 1, math.min(4, #data.joker_names) do
            names[#names + 1] = tostring(data.joker_names[index])
        end
        local list = table.concat(names, ', ')
        if #data.joker_names > 4 then list = list .. ', …' end
        tooltip_parts[#tooltip_parts + 1] = tr('jokers') .. ': ' .. list
    end
    local large_text = #tooltip_parts > 0
        and utf8_truncate(table.concat(tooltip_parts, ' · '), FIELD_LIMIT)
        or tr('app_name')
    local small_image = 'icon_joker'
    local small_text = tr('app_name')
    if data.challenge then
        small_image = 'icon_daily'
        small_text = data.challenge_name
            or ((data.challenge == 'daily' and tr('daily_challenge')) or tr('playing'))
    elseif data.game_over and data.victory then
        small_image = 'icon_win'
        small_text = tr('victory')
    elseif data.game_over then
        small_image = 'icon_lose'
        small_text = tr('defeated')
    elseif data.paused then
        small_text = tr('paused')
    end

    return utf8_truncate(details, FIELD_LIMIT), utf8_truncate(state, FIELD_LIMIT), timestamp, tr('app_name'),
        large_image, utf8_truncate(large_text, FIELD_LIMIT), small_image, utf8_truncate(small_text, FIELD_LIMIT)
end

function M.tick(dt, config, game_state, native, loc)
    accumulator = accumulator + (tonumber(dt) or 0)
    local interval = math.max(3, tonumber(config.update_interval) or 5)
    if accumulator < interval then return end
    accumulator = accumulator % interval

    if not config.enabled then
        if previous_payload then native.clear(); previous_payload = nil end
        return
    end

    local app_id = DEFAULT_APPLICATION_ID
    if app_id ~= last_application_id then
        -- First tick (or re-init after quit) creates the native client.
        -- Force the current activity to be published immediately.
        previous_payload = nil
        last_application_id = app_id
        last_update_at = 0
    end
    local ok = native.ensure(app_id)
    if not ok then
        if previous_payload then native.clear(); previous_payload = nil end
        if not native_warning_shown then
            native_warning_shown = true
            if type(sendErrorMessage) == 'function' then
                pcall(sendErrorMessage, 'Native error: ' .. tostring(native.get_error()), 'BalatroDiscordRPC')
            end
        end
        return
    end

    local data = game_state.collect(config, loc)
    if data.in_menu then
        last_run_ref = nil
        run_started_at = nil
        previous_payload = nil
    elseif data.game ~= last_run_ref then
        last_run_ref = data.game
        run_started_at = data.game and os.time() or nil
        previous_payload = nil
    end
    if not run_started_at and data.game and not data.in_menu then run_started_at = os.time() end

    local async_error = native.get_error and native.get_error() or nil
    if async_error and async_error ~= last_async_error then
        last_async_error = async_error
        if type(sendErrorMessage) == 'function' then
            pcall(sendErrorMessage, 'Discord SDK callback: ' .. tostring(async_error), 'BalatroDiscordRPC')
        end
    elseif not async_error then
        last_async_error = nil
    end
    if async_error then
        -- An IPC failure is not fatal to the game. Drop the local cache so the
        -- next tick retries after Discord becomes available again.
        previous_payload = nil
        last_update_at = 0
    end

    local details, state, start_time, activity_name, large_image, large_text, small_image, small_text =
        build_payload(data, config, loc)
    local key = table.concat({
        tostring(activity_name), tostring(details), tostring(state), tostring(start_time),
        tostring(large_image), tostring(large_text), tostring(small_image), tostring(small_text),
    }, '\n')

    -- Resend occasionally even when values have not changed. This recovers if
    -- Discord starts after the game or its Android IPC endpoint reconnects.
    local now = os.time()
    local should_send = key ~= previous_payload or (now - last_update_at >= 60)
    if should_send then
        local sent = native.update(activity_name, details, state, start_time,
            large_image, large_text, small_image, small_text)
        if sent then
            previous_payload = key
            last_update_at = now
        end
    end
end

function M.on_quit(native)
    if native then
        native.clear()
        native.shutdown()
    end
    previous_payload = nil
    last_run_ref = nil
    last_application_id = nil
    run_started_at = nil
    last_update_at = 0
end

function M.reset()
    -- Used after a localization/config change. Preserve the current run's
    -- start time so switching languages does not restart the Discord timer.
    previous_payload = nil
    accumulator = 0
    native_warning_shown = false
end

return M
