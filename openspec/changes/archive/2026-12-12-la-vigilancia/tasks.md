# Tasks: la-vigilancia

- [x] 1 `PatrolData` "Vigilancia" group: `vigil_after_s`, `vigil_sweep_level`, `vigil_away_cut_s`, `vigil_range_add_tiles`, `vigil_search_add_s`, `vigil_spot_fill_mult`, `vigil_lines_es`, `vigil_lines_en`, and the helpers `vigil_level`, `vigil_period_s`, `vigil_range_tiles`, `vigil_search_s`, `vigil_fill_per_s`, `vigil_line`
- [x] 2 `patrol_boat.tres`: the two levels, their numbers and their formal lines (design.md D3, D7)
- [x] 3 `ContentValidator`: thresholds rise and start after the landing grace, one line per level in both languages, no more per-level entries than levels, the sweep level is one of the levels
- [x] 4 The clock: `CreatureWorld.stay_s`, counted by `CreatureSpawner` on every island while a raft is on the beach (D2)
- [x] 5 `PatrolRoute`: the level from the stay (never inside the grace), the reach, the period (a boat past the shorter period starts its horizon warning), the squad's search at the beach, the sweep and its comb (`SquadPlan.comb_cells`, `add_cover`) (D4, D5, D7)
- [x] 6 `PatrolWatch`: the spot fill at the source's level; `Searchlight.at_level`; `LaunchSight` and `PatrolView` read the synced level
- [x] 7 `Creature.vigilance`, synced with the patrol group (D6)
- [x] 8 `PatrolLook`: the level's line the first time the boat is in sight at it; the cone scaled to the level's reach. `PatrolHorizon`: one lit pip per level under the horizon chip (D8)
- [x] 9 Run bot: its cover reach reads the level's reach (what a player sees drawn); a squad-hiding policy was tried and dropped (design.md D11)
- [x] 10 Tests: `test_la_vigilancia_solo.gd` (1 player, offline, the real sandbar), `test_la_vigilancia_net.gd` (host and client)
- [x] 11 Bot tables before and after (design.md "Measured")
- [x] 12 Re-ran alone every test file naming patrol, squad, capture, guardacostas, searchlight or `threat_tuning`; import; smoke
- [ ] 13 Not done: the full GUT suite (the lead runs it); `TASKS.md`; host and client by hand
- [ ] 14 Not done: when archiving, bring the main spec's "Patrol route" (the 180 s between warnings) in line: it holds at vigilance 0 only
