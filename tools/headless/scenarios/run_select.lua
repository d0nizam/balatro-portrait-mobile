-- Steamodded's own New Run: every page of it, the decks, the stakes and what mods add (sleeves), and
-- the run it starts.
wait_title()
unlock_all()
if not (SMODS and SMODS.RunSelect) then
    warn('needs Steamodded')
    done()
    return
end
SMODS.config.vanilla_run_select = false
G.FUNCS.setup_run({ config = {} })
settle_ui()
wait(1.5)
local pages = SMODS.RunSelect.Internals.pages
for i, page in ipairs(pages) do
    if SMODS.RunSelect.Internals.current_page == i then
        screen_check(page)
        if i < #pages then
            tap_node(find({ id = 'next_selection' }))
            wait(2)
        end
    end
end
check(SMODS.RunSelect.Internals.current_page == #pages, 'the button leads to the last page')
tap_node(find({ id = 'next_selection' }))
wait_state('BLIND_SELECT', 40)
check(true, 'and starts the run')
small_text_check()
done()
