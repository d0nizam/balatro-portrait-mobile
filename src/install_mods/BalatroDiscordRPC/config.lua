-- Steamodded defaults. The mod works out of the box with the bundled public
-- Discord Application ID. The application_id setting is an optional override:
-- leave it blank to fall back to DEFAULT_APPLICATION_ID in lib/presence.lua.
return {
    enabled = true,
    application_id = "1584301502133051394",
    language = "game", -- game | bg | en
    update_interval = 5,
    show_ante = true,
    show_blind = true,
    show_score = true,
    show_money = true,
    show_hands = true,
    show_discards = true,
    show_jokers = true,
    show_joker_names = true,
    show_elapsed = true
}
