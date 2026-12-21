-- Localization helper. "game" follows the active game language; every entry
-- in G.LANGUAGES (built-in languages and languages registered by mods through
-- Steamodded) can also be selected explicitly for the Discord status.
local M = {}

local EN = 'en-us'
local snapshots = {}

local function normalize(code)
    if not code or code == '' or code == 'game' then return 'game' end
    if code == 'en' then return EN end
    return code
end

local function language_entry(code)
    if G and type(G.LANGUAGES) == 'table' then return G.LANGUAGES[code] end
    return nil
end

function M.active_code()
    local settings = G and G.SETTINGS
    if settings then
        return normalize(settings.real_language or settings.language or EN)
    end
    return EN
end

function M.selected(config)
    if config and type(config.language) == 'string' then
        local code = normalize(config.language)
        if code == 'game' or language_entry(code) then return code end
    end
    return 'game'
end

-- Resolved code used for status strings and UI language selection.
function M.language(config)
    local selected = M.selected(config)
    if selected ~= 'game' then return selected end
    return M.active_code()
end

local function is_active_selection(config)
    local selected = M.selected(config)
    if selected == 'game' then return true end
    local settings = G and G.SETTINGS
    if not settings then return false end
    if selected == settings.real_language or selected == settings.language then return true end
    return selected == EN and (settings.language == 'en' or settings.real_language == 'en')
end

-- Built-in game languages are plain localization/<code>.lua files. Load one
-- lazily when the user explicitly picks a language different from the active
-- game language. Mod-added languages that are not active rely on the mod's
-- own strings and the English fallback instead (their text is injected into
-- G.localization only while they are the active game language).
local function snapshot(code)
    code = normalize(code)
    if snapshots[code] ~= nil then return snapshots[code] or nil end
    local fs = love and love.filesystem
    if not fs or type(fs.read) ~= 'function' then
        snapshots[code] = false
        return nil
    end
    local ok, source = pcall(fs.read, 'localization/' .. code .. '.lua')
    if not ok or not source then
        snapshots[code] = false
        return nil
    end
    local name = '=[localization "' .. code .. '"]'
    local chunk
    if type(loadstring) == 'function' then
        chunk = loadstring(source, name)
    else
        chunk = load(source, name)
    end
    if not chunk then
        snapshots[code] = false
        return nil
    end
    local ok_run, tbl = pcall(chunk)
    if not ok_run or type(tbl) ~= 'table' then
        snapshots[code] = false
        return nil
    end
    snapshots[code] = tbl
    return tbl
end

local function target_snapshot(config)
    if is_active_selection(config) then return nil end
    local selected = M.selected(config)
    if selected == 'game' then return nil end
    return snapshot(selected)
end

local function dict_value(tbl, key)
    if type(tbl) ~= 'table' then return nil end
    local misc = tbl.misc
    local dictionary = misc and misc.dictionary
    if type(dictionary) ~= 'table' then return nil end
    local value = dictionary[key]
    if type(value) == 'string' and value ~= '' then return value end
    return nil
end

local function live_dictionary(key)
    if type(localize) ~= 'function' then return nil end
    local ok, value = pcall(localize, key)
    if ok and type(value) == 'string' and value ~= 'ERROR' and value ~= key then
        return value
    end
    return nil
end

local function group_for(code)
    code = normalize(code)
    if M.strings[code] then return M.strings[code] end
    local entry = language_entry(code)
    if entry and entry.loc_key and M.strings[entry.loc_key] then
        return M.strings[entry.loc_key]
    end
    return M.strings[EN] or M.strings.en
end

function M.t(key, config, fallback)
    local code = M.language(config)
    if is_active_selection(config) then
        local value = live_dictionary(key)
        if value then return value end
    end
    local group = group_for(code)
    if group and group[key] ~= nil then return group[key] end
    local snap = target_snapshot(config)
    local snap_value = snap and dict_value(snap, key)
    if snap_value then return snap_value end
    local fallback_group = M.strings[EN] or M.strings.en
    return (fallback_group and fallback_group[key]) or fallback or key
end

local GAME_LABEL_KEYS = {
    k_ante = 'ante',
    k_money = 'money',
    k_hud_hands = 'hands',
    k_hud_discards = 'discards',
}

function M.game_label(key, config, bg_fallback, en_fallback)
    local code = M.language(config)
    local own_key = GAME_LABEL_KEYS[key]
    if is_active_selection(config) then
        local value = live_dictionary(key)
        if value then return value end
        local group = group_for(code)
        if own_key and group and group[own_key] then return group[own_key] end
        if code == 'bg' then return bg_fallback or key end
        return en_fallback or key
    end
    local snap = target_snapshot(config)
    local value = snap and dict_value(snap, key)
    if value then return value end
    local group = group_for(code)
    if own_key and group and group[own_key] then return group[own_key] end
    if code == 'bg' then return bg_fallback or key end
    return en_fallback or key
end

function M.name_text(set, key, config)
    if not key then return nil end
    if is_active_selection(config) then
        if type(localize) == 'function' then
            local ok, result = pcall(localize, { type = 'name_text', set = set, key = key })
            if ok and type(result) == 'string' and result ~= 'ERROR' and result ~= key then
                return result
            end
        end
        return nil
    end
    local snap = target_snapshot(config)
    local descriptions = snap and snap.descriptions
    local group = descriptions and descriptions[set]
    local entry = group and group[key]
    local name = entry and entry.name
    if type(name) == 'table' then name = name[1] end
    if type(name) == 'string' and name ~= '' and name ~= key then return name end
    return nil
end

function M.blind_name(key, config)
    if not key then return nil end
    local name = M.name_text('Blind', key, config)
    if name then return name end
    local code = M.language(config)
    if code ~= 'bg' and M.blinds_en and M.blinds_en[key] then return M.blinds_en[key] end
    return nil
end

function M.challenge_name(code, config)
    if not code or code == '' then return nil end
    if is_active_selection(config) then
        if type(localize) == 'function' then
            local ok, value = pcall(localize, code, 'challenge_names')
            if ok and type(value) == 'string' and value ~= 'ERROR' and value ~= code then return value end
        end
        return nil
    end
    local snap = target_snapshot(config)
    local names = snap and snap.misc and snap.misc.challenge_names
    local value = type(names) == 'table' and names[code] or nil
    if type(value) == 'string' and value ~= '' then return value end
    return nil
end

-- All languages available to the game plus languages registered by mods
-- (for example BalatroBulgarian's SMODS.Language entry). Omit helper entries.
function M.language_options(config)
    local active_group = group_for(M.language(config))
    local options = { (active_group and active_group.game_language) or 'Game language' }
    local keys = { 'game' }
    local entries = {}
    if G and type(G.LANGUAGES) == 'table' then
        for fallback_key, value in pairs(G.LANGUAGES) do
            if type(value) == 'table' and not value.omit and type(value.label) == 'string' and value.label ~= '' then
                entries[#entries + 1] = { key = value.key or fallback_key, label = value.label }
            end
        end
    end
    table.sort(entries, function(a, b)
        if a.label == b.label then return a.key < b.key end
        return a.label < b.label
    end)
    for _, entry in ipairs(entries) do
        options[#options + 1] = entry.label
        keys[#keys + 1] = entry.key
    end
    return options, keys
end

function M.language_index(config)
    local _, keys = M.language_options(config)
    local selected = M.selected(config)
    for index, key in ipairs(keys) do
        if key == selected then return index end
    end
    return 1
end

function M.language_key(index, config)
    local _, keys = M.language_options(config)
    return keys[tonumber(index) or 1] or 'game'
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

local en = {
    app_name = 'Balatro',
    game_language = 'Game language',
    daily_challenge = 'Daily Challenge',
    deck = 'Deck',
    stake = 'Stake',
    ante = 'Ante',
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
    id_missing = 'Enter a valid Discord Application ID.',
}

local bg = {
    app_name = 'Балатро',
    game_language = 'Език на играта',
    daily_challenge = 'Дневно предизвикателство',
    deck = 'Колода',
    stake = 'Залог',
    ante = 'Анте',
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
    id_missing = 'Въведи валиден Discord Application ID.',
}

local de = {
    app_name = 'Balatro',
    game_language = 'Spielsprache',
    daily_challenge = 'Tägliche Herausforderung',
    deck = 'Deck',
    stake = 'Einsatz',
    ante = 'Ante',
    menu = 'Im Hauptmenü',
    menu_state = 'Bereit für einen neuen Run',
    playing = 'Spielt Balatro',
    shop = 'Im Shop',
    blind_select = 'Blind wird gewählt',
    paused = 'Pausiert',
    victory = 'Sieg!',
    defeated = 'Run beendet',
    score = 'Punktestand',
    money = 'Geld',
    hands = 'Hände',
    discards = 'Verwirft',
    jokers = 'Joker',
    run_time = 'Zeit',
}

local es = {
    app_name = 'Balatro',
    game_language = 'Idioma del juego',
    daily_challenge = 'Desafío diario',
    deck = 'Baraja',
    stake = 'Apuesta',
    ante = 'Ante',
    menu = 'En el menú principal',
    menu_state = 'Listo para una nueva partida',
    playing = 'Jugando a Balatro',
    shop = 'En la tienda',
    blind_select = 'Eligiendo una ciega',
    paused = 'En pausa',
    victory = '¡Victoria!',
    defeated = 'Partida terminada',
    score = 'Puntuación',
    money = 'Dinero',
    hands = 'Manos',
    discards = 'Descartes',
    jokers = 'Comodines',
    run_time = 'Tiempo',
}

local fr = {
    app_name = 'Balatro',
    game_language = 'Langue du jeu',
    daily_challenge = 'Défi quotidien',
    deck = 'Deck',
    stake = 'Mise',
    ante = 'Ante',
    menu = 'Dans le menu principal',
    menu_state = 'Prêt pour une nouvelle partie',
    playing = 'Joue à Balatro',
    shop = 'Dans la boutique',
    blind_select = 'Choix d\'une blind',
    paused = 'En pause',
    victory = 'Victoire !',
    defeated = 'Partie terminée',
    score = 'Score',
    money = 'Argent',
    hands = 'Mains',
    discards = 'Défausses',
    jokers = 'Jokers',
    run_time = 'Temps',
}

local id = {
    app_name = 'Balatro',
    game_language = 'Bahasa permainan',
    daily_challenge = 'Tantangan harian',
    deck = 'Dek',
    stake = 'Taruhan',
    ante = 'Ante',
    menu = 'Di menu utama',
    menu_state = 'Siap untuk permainan baru',
    playing = 'Bermain Balatro',
    shop = 'Di toko',
    blind_select = 'Memilih blind',
    paused = 'Dijeda',
    victory = 'Kemenangan!',
    defeated = 'Permainan berakhir',
    score = 'Skor',
    money = 'Uang',
    hands = 'Tangan',
    discards = 'Buangan',
    jokers = 'Joker',
    run_time = 'Waktu',
}

local it = {
    app_name = 'Balatro',
    game_language = 'Lingua del gioco',
    daily_challenge = 'Sfida giornaliera',
    deck = 'Mazzo',
    stake = 'Puntata',
    ante = 'Ante',
    menu = 'Nel menu principale',
    menu_state = 'Pronto per una nuova partita',
    playing = 'Sta giocando a Balatro',
    shop = 'Nel negozio',
    blind_select = 'Scelta del blind',
    paused = 'In pausa',
    victory = 'Vittoria!',
    defeated = 'Partita finita',
    score = 'Punteggio',
    money = 'Soldi',
    hands = 'Mani',
    discards = 'Scarti',
    jokers = 'Jolly',
    run_time = 'Tempo',
}

local ja = {
    app_name = 'Balatro',
    game_language = 'ゲームの言語',
    daily_challenge = 'デイリーチャレンジ',
    deck = 'デッキ',
    stake = 'ステーク',
    ante = 'アンテ',
    menu = 'メインメニュー',
    menu_state = '新しいランを開始できます',
    playing = 'Balatroをプレイ中',
    shop = 'ショップ内',
    blind_select = 'ブラインド選択中',
    paused = '一時停止中',
    victory = '勝利！',
    defeated = 'ランの終了',
    score = 'スコア',
    money = '所持金',
    hands = '残り手札',
    discards = '残りディスカード',
    jokers = 'ジョーカー',
    run_time = '経過時間',
}

local ko = {
    app_name = 'Balatro',
    game_language = '게임 언어',
    daily_challenge = '일일 챌린지',
    deck = '덱',
    stake = '스테이크',
    ante = '앤티',
    menu = '메인 메뉴',
    menu_state = '새 런을 시작할 준비 완료',
    playing = 'Balatro 플레이 중',
    shop = '상점에서',
    blind_select = '블라인드 선택 중',
    paused = '일시정지됨',
    victory = '승리!',
    defeated = '런 종료',
    score = '점수',
    money = '돈',
    hands = '남은 핸드',
    discards = '남은 버리기',
    jokers = '조커',
    run_time = '시간',
}

local nl = {
    app_name = 'Balatro',
    game_language = 'Speltaal',
    daily_challenge = 'Dagelijkse uitdaging',
    deck = 'Deck',
    stake = 'Inzet',
    ante = 'Ante',
    menu = 'In het hoofdmenu',
    menu_state = 'Klaar voor een nieuwe run',
    playing = 'Speelt Balatro',
    shop = 'In de winkel',
    blind_select = 'Blind kiezen',
    paused = 'Gepauzeerd',
    victory = 'Overwinning!',
    defeated = 'Run voorbij',
    score = 'Score',
    money = 'Geld',
    hands = 'Handen',
    discards = 'Weggegooid',
    jokers = 'Jokers',
    run_time = 'Tijd',
}

local pl = {
    app_name = 'Balatro',
    game_language = 'Język gry',
    daily_challenge = 'Wyzwanie dzienne',
    deck = 'Talia',
    stake = 'Stawka',
    ante = 'Ante',
    menu = 'W menu głównym',
    menu_state = 'Gotowy na nową rozgrywkę',
    playing = 'Gra w Balatro',
    shop = 'W sklepie',
    blind_select = 'Wybór blind',
    paused = 'Wstrzymane',
    victory = 'Zwycięstwo!',
    defeated = 'Koniec rozgrywki',
    score = 'Wynik',
    money = 'Pieniądze',
    hands = 'Ręce',
    discards = 'Odrzucenia',
    jokers = 'Jokery',
    run_time = 'Czas',
}

local pt = {
    app_name = 'Balatro',
    game_language = 'Idioma do jogo',
    daily_challenge = 'Desafio diário',
    deck = 'Baralho',
    stake = 'Aposta',
    ante = 'Ante',
    menu = 'No menu principal',
    menu_state = 'Pronto para uma nova run',
    playing = 'Jogando Balatro',
    shop = 'Na loja',
    blind_select = 'Escolhendo um blind',
    paused = 'Pausado',
    victory = 'Vitória!',
    defeated = 'Fim da run',
    score = 'Pontuação',
    money = 'Dinheiro',
    hands = 'Mãos',
    discards = 'Descarte',
    jokers = 'Curingas',
    run_time = 'Tempo',
}

local ru = {
    app_name = 'Balatro',
    game_language = 'Язык игры',
    daily_challenge = 'Ежедневный вызов',
    deck = 'Колода',
    stake = 'Ставка',
    ante = 'Анте',
    menu = 'В главном меню',
    menu_state = 'Готов к новому забегу',
    playing = 'Играет в Balatro',
    shop = 'В магазине',
    blind_select = 'Выбор блайнда',
    paused = 'Пауза',
    victory = 'Победа!',
    defeated = 'Забег окончен',
    score = 'Счёт',
    money = 'Деньги',
    hands = 'Руки',
    discards = 'Сбросы',
    jokers = 'Джокеры',
    run_time = 'Время',
}

local zh_cn = {
    app_name = 'Balatro',
    game_language = '游戏语言',
    daily_challenge = '每日挑战',
    deck = '牌组',
    stake = '赌注',
    ante = '底注',
    menu = '主菜单',
    menu_state = '准备开始新一局',
    playing = '正在游玩 Balatro',
    shop = '在商店中',
    blind_select = '选择盲注',
    paused = '已暂停',
    victory = '胜利！',
    defeated = '本局结束',
    score = '分数',
    money = '金钱',
    hands = '剩余出牌',
    discards = '剩余弃牌',
    jokers = '小丑牌',
    run_time = '时间',
}

local zh_tw = {
    app_name = 'Balatro',
    game_language = '遊戲語言',
    daily_challenge = '每日挑戰',
    deck = '牌組',
    stake = '賭注',
    ante = '底注',
    menu = '主選單',
    menu_state = '準備開始新一局',
    playing = '正在遊玩 Balatro',
    shop = '在商店中',
    blind_select = '選擇盲注',
    paused = '已暫停',
    victory = '勝利！',
    defeated = '本局結束',
    score = '分數',
    money = '金錢',
    hands = '剩餘出牌',
    discards = '剩餘棄牌',
    jokers = '小丑牌',
    run_time = '時間',
}

M.strings = {
    ['en-us'] = en,
    en = en,
    bg = bg,
    de = de,
    ['es_419'] = es,
    ['es_ES'] = es,
    fr = fr,
    id = id,
    it = it,
    ja = ja,
    ko = ko,
    nl = nl,
    pl = pl,
    ['pt_BR'] = pt,
    ru = ru,
    ['zh_CN'] = zh_cn,
    ['zh_TW'] = zh_tw,
}

return M
