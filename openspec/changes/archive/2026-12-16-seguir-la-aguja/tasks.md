# Tasks: seguir-la-aguja

- [x] 1 Tests: `test_seguir_la_aguja_solo.gd` (1 player, offline, through the shell: the post stands with the needle first and never names the cay; turns away and back; a crossing holds it; the cay is reached; a turned-away departure stays on the journey and the needle is offered again; the world state carries the choice and drops bad indexes; at sea the needle holds dead ahead only on a crossing bound for the cay)
- [x] 2 `IslandTravel`: `needle_offered`, `needle_declined`, `departure_choices`, `choice_ahead`, `departure_choice`, `_turn_choice`, `_choice_set`, `declined_text`, `_join_extras` and `_follow_headings`
- [x] 3 `RumboKeeper`, `RumboPost.heading_name`, `RumboWords`, `hud_text.tres` (`rumbo_needle`, `rumbo_held_needle`)
- [x] 4 `CompassNeedle` at sea; `CoopSession` world-state key `needle_declined`
- [x] 5 Related suites locally (los rumbos, el cayo real, secret, compass needle, el faro, travesia, run HUD, chest, coop session, content validator, HUD text)
- [x] 6 Docs: `docs/ISLANDS.md`, `TASKS.md`
- [x] 7 Full GUT in CI (ticked at the archive: merged through its pull request's CI)
