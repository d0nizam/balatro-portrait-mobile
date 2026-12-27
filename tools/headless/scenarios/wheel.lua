-- The Wheel says its odds once, "1 in 7", on its blind and in the panel during the round, in every
-- layout. The game writes the 1 beside the text; Steamodded writes it into the text (#16).
--   run.py --scenario wheel            and            run.py --scenario wheel --mods smods-26

local function row_of(box, id)
    local text = ''
    for _, node in ipairs(box:get_UIE_by_ID(id).parent.children) do text = text .. (node.config.text or '') end
    return text
end

wait_title()
local want = '1' .. G.localization.descriptions.Blind.bl_wheel.text[1]:gsub('^#1#', ''):gsub('#2#', '7')

for i, layout in ipairs(G.F_PORTRAIT and {'classic', 'thumb', 'focus'} or {'landscape'}) do
    G.SETTINGS.portrait_layout = i
    G.FUNCS.start_run(nil, {stake = 1, seed = 'WHEEL'})
    wait_state('BLIND_SELECT', 40)
    wait_until(function() return find({button = 'select_blind'}) end, 20, 'blinds')
    wait(1)
    local select = find({button = 'select_blind'})
    select.config.ref_table = G.P_BLINDS.bl_wheel
    G.FUNCS.select_blind(select)
    wait_state('SELECTING_HAND', 30)
    wait(1)
    if G.F_PORTRAIT then
        local said = row_of(G.HUD_blind, 'HUD_blind_debuff_1')
        check(said == want, string.format('%s: the panel says %q', layout, said))
    end
    shot('wheel_' .. layout)
end
