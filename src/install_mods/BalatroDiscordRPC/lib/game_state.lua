-- Read-only adapter for Balatro game state. All fields are nil-safe because the
-- mod can be loaded during boot/menu transitions before G.GAME exists.
local M = {}

local function safe_localize_name(set, key)
    if not key or type(localize) ~= 'function' then return nil end
    local ok, result = pcall(localize, { type = 'name_text', set = set, key = key })
    if ok and type(result) == 'string' and result ~= 'ERROR' and result ~= key then return result end
    return nil
end

local function get_blind_name(game, config, loc)
    local blind = game and game.blind
    local key = blind and blind.config and blind.config.blind and blind.config.blind.key
    if not key then return nil, nil end
    local translated = loc and loc.blind_name and loc.blind_name(key, config)
        or safe_localize_name('Blind', key)
    return translated or key:gsub('^bl_', ''):gsub('_', ' '), key
end

local function get_joker_info(config, loc)
    local area = G and G.jokers
    if not area then return 0, 0, {} end
    local cards = area.cards or {}
    local count = #cards
    local capacity = (area.config and area.config.card_limit) or count
    local names = {}
    for _, card in ipairs(cards) do
        local center = card and card.config and card.config.center
        if center and center.key then
            local set = center.set or 'Joker'
            local name = loc and loc.name_text and loc.name_text(set, center.key, config)
                or safe_localize_name(set, center.key)
            if name then names[#names + 1] = name end
        end
    end
    return count, capacity, names
end

local function get_deck_info(config, loc)
    local game = G and G.GAME
    local back = game and game.selected_back
    if not back then return nil, nil end
    local center = (back.effect and back.effect.center) or (back.config and back.config.center)
    local key = center and center.key
    if not key then return nil, nil end
    local name = loc and loc.name_text and loc.name_text('Back', key, config)
    if not name then
        name = center.name or (G.P_CENTERS and G.P_CENTERS[key] and G.P_CENTERS[key].name) or back.name or key
    end
    if type(name) ~= 'string' or name == '' then name = tostring(key) end
    return key, name
end

local function get_stake_info(config, loc)
    local game = G and G.GAME
    local stake = game and game.stake
    if stake == nil then return nil, nil end
    local center = G and G.P_CENTER_POOLS and G.P_CENTER_POOLS.Stake and G.P_CENTER_POOLS.Stake[stake]
    if not center then center = G and G.P_STAKES and G.P_STAKES[stake] end
    if not center then return nil, nil end
    local key = center.key
    if not key then return nil, nil end
    local name = loc and loc.name_text and loc.name_text('Stake', key, config)
    if not name then
        name = center.name and tostring(center.name):gsub('Chip', 'Stake') or key
    end
    if type(name) ~= 'string' or name == '' then name = tostring(key) end
    return key, name
end

function M.collect(config, loc)
    local state = {
        stage = G and G.STAGE,
        state = G and G.STATE,
        paused = G and G.SETTINGS and G.SETTINGS.paused == true,
        in_menu = false,
        in_shop = false,
        choosing_blind = false,
        game = G and G.GAME
    }

    local stages = G and G.STAGES or {}
    local states = G and G.STATES or {}
    state.in_menu = (stages.MAIN_MENU ~= nil and state.stage == stages.MAIN_MENU)
        or (states.MENU ~= nil and state.state == states.MENU)
        or state.game == nil

    local game = state.game
    if not game then return state end

    state.in_shop = states.SHOP ~= nil and state.state == states.SHOP
    state.choosing_blind = states.BLIND_SELECT ~= nil and state.state == states.BLIND_SELECT
    state.game_over = (states.GAME_OVER ~= nil and state.state == states.GAME_OVER)
        or game.won == true or game.game_over == true

    state.challenge = game.challenge
    state.challenge_name = loc and loc.challenge_name and loc.challenge_name(state.challenge, config) or nil
    state.ante = game.round_resets and tonumber(game.round_resets.ante) or nil
    state.score = tonumber(game.chips) or 0
    state.money = tonumber(game.dollars) or 0

    local blind = game.blind
    state.blind_target = blind and tonumber(blind.chips) or nil
    state.blind_name, state.blind_key = get_blind_name(game, config, loc)
    state.deck_key, state.deck_name = get_deck_info(config, loc)
    state.stake_key, state.stake_name = get_stake_info(config, loc)

    local round = game.current_round
    state.hands_left = round and tonumber(round.hands_left) or nil
    state.discards_left = round and tonumber(round.discards_left) or nil
    state.joker_count, state.joker_capacity, state.joker_names = get_joker_info(config, loc)

    if state.game_over then
        local win_ante = tonumber(game.win_ante)
        state.victory = game.won == true
            or (win_ante ~= nil and state.ante ~= nil and state.ante > win_ante)
    end

    return state
end

return M
