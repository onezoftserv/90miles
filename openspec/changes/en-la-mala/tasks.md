# Tasks: en-la-mala

- [x] 1 The Ánimo row's label always reads "Ánimo"; the veil signals its new mark (`AnimoVeil.mark_changed`)
- [x] 2 RunHud says the local player's new mark on the notice row as news ("Ánimo: %s", `hud_text.tres` `animo_mark`)
- [x] 3 `HudNotice.Priority` (NEWS, ALERT, REFUSAL), one waiting slot, `WAIT_MAX_S`, `shown_priority`, `waiting_text`, `has_line`, `drop_line`
- [x] 4 Every writer's rank: refusals stay REFUSAL; raid, squall, route hint, capture, salvage and the boatman ALERT; level-up, recipe, promise, domino and Ánimo NEWS
- [x] 5 The raid warning re-shows while nothing at alert rank is on show, and drops its line off the island
- [x] 6 The sunstroke blur keeps the speech bubbles' plates clear (`clear_rects`, `MetersHud._clear_bubbles`)
- [x] 7 Icons for Picao, Envenenao and Quemao (`StatusIcons`)
- [x] 8 `test_en_la_mala.gd` (10 tests, 1 player, offline); `test_animo_solo.gd` reads the kept label
