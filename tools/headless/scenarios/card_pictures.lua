-- What is drawn over a card (a legendary joker's figure, seals, stickers, what mods add) takes the
-- same share of it wherever the card is: a pack and the shop have larger cards than the hand.
wait_title()
unlock_all()

-- Every picture drawn from a card's own, by what it is and where the card was.
local seen = {}
local AREAS = {'pack_cards', 'shop_jokers', 'jokers', 'hand', 'play', 'deck', 'discard'}
local draw_from = Sprite.draw_from
function Sprite:draw_from(other, ...)
    local card = other.role and other.role.major
    if card and card.children and card.children.center == other and card.config.center and card.T.w > 0.5 then
        local place
        for _, name in ipairs(AREAS) do if card.area and card.area == G[name] then place = name end end
        if place then
            local _, _, w = self.sprite:getViewport()
            local share = w / (other.scale_mag or other.VT.scale) / other.T.w
            local key = card.config.center.key .. ', ' .. tostring(self.atlas.name) .. ' ' .. self.sprite_pos.x .. ',' .. self.sprite_pos.y
            seen[key] = seen[key] or {}
            seen[key][place] = share
        end
    end
    return draw_from(self, other, ...)
end

local JOKERS, make = {'j_hologram', 'j_perkeo', 'j_joker', 'j_half'}, create_card
local function joker(key, area)
    local card = make('Joker', area, nil, nil, true, true, key)
    card:set_eternal(true)
    return card
end

G.FUNCS.start_run(nil, {stake = 1, seed = 'PICTURES'})
wait_state('BLIND_SELECT', 40)
G.jokers.config.card_limit = 10
for _, key in ipairs(JOKERS) do
    local card = joker(key, G.jokers)
    card:add_to_deck()
    G.jokers:emplace(card)
end
for i, card in ipairs(G.playing_cards) do card:set_seal(({'Gold', 'Red', 'Blue', 'Purple'})[i % 4 + 1], true) end
wait_until(function() return find({button = 'select_blind'}) end, 20, 'blinds')
wait(1)

-- A pack with the same jokers.
local dealt = 0
function create_card(kind, area, ...)
    if area ~= G.pack_cards then return make(kind, area, ...) end
    dealt = dealt + 1
    return joker(JOKERS[dealt] or 'j_joker', area)
end
local pack = Card(G.play.T.x, G.play.T.y, G.CARD_W * 1.27, G.CARD_H * 1.27, G.P_CARDS.empty, G.P_CENTERS.p_buffoon_mega_1,
    {bypass_discovery_center = true, bypass_discovery_ui = true})
pack.cost = 0
G.FUNCS.use_card({config = {ref_table = pack}})
pack:start_materialize()
wait_until(function() return G.pack_cards and #(G.pack_cards.cards or {}) >= #JOKERS end, 30, 'the pack')
create_card = make
wait(3)
if os.getenv('BPM_HL_SHOTS') then shot('pack') end
G.FUNCS.skip_booster({config = {}})
wait_until(function() return not G.booster_pack and G.STATE == G.STATES.BLIND_SELECT end, 30, 'the pack closed')

select_blind()
wait_until(function() return #G.hand.cards > 0 and G.STATE == G.STATES.SELECTING_HAND end, 30, 'cards in hand')
wait(1)
G.GAME.blind.chips = 1
for _, card in ipairs(best_hand()) do G.hand:add_to_highlighted(card, true) end
G.FUNCS.play_cards_from_highlighted()
wait_until(function() return find({button = 'cash_out'}) end, 90, 'Cash Out')
wait(1)
tap_ui({button = 'cash_out'})
wait_until(function() return G.shop_jokers and #(G.shop_jokers.cards or {}) > 0 end, 40, 'the shop')
wait(1)
local old = G.shop_jokers.cards[1]
G.shop_jokers:remove_card(old)
old:remove()
local card = joker('j_hologram', G.shop_jokers)
create_shop_card_ui(card)
G.shop_jokers:emplace(card)
wait(2)
if os.getenv('BPM_HL_SHOTS') then shot('shop') end

local both, wrong = 0, {}
for key, places in pairs(seen) do
    local least, most, count, names = 9, 0, 0, {}
    for place, share in pairs(places) do
        least, most, count = math.min(least, share), math.max(most, share), count + 1
        names[#names + 1] = ('%s %.2f'):format(place, share)
    end
    if count > 1 then both = both + 1 end
    if most / least > 1.01 then wrong[#wrong + 1] = key .. ': ' .. table.concat(names, ', ') end
end
check(both > 5 and #wrong == 0, ('%d pictures seen on larger and smaller cards, %d out of proportion'):format(both, #wrong))
for _, line in ipairs(wrong) do log(line) end
done()
