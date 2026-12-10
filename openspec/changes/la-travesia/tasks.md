# Tasks: la-travesia

## 0. Foundation

- [x] 0.1 `JourneyData`, `journey.tres`, `Journey` and `test_journey.gd`


## 1. Journey travel
- [x] 1.1 `IslandTravel.next_id()`: an island on the journey leads to `Journey.next_island(index)`; a fixture island keeps its layout's `next_island`; an off-graph cay that names none returns to the journey
- [x] 1.2 The final crossing: `landed` and `journey_landed` (once, every peer); `check()` still answers `OVER`; a capture's release from the last island is no landing
- [x] 1.3 The island knows its index (`SandbarIsland.journey_index`), set by the keeper before it enters the tree
- [x] 1.4 Tests: `test_la_travesia_run_solo.gd` (1 player, all six islands, the landing), `test_la_travesia_net.gd` (host and client)

## 2. Las amarras
- [x] 2.1 Wear on arrival: 30 + 5 × stage of the island left, never below 0 (`crossing_tuning.tres`, `IslandTravel.arrival_integrity`)
- [x] 2.2 Launch refused under 30 (`IslandRoutes.raft_refused`, `launch_refused`), prompt line "La balsa no aguanta otro viaje." (`crossing_text.tres`), warning under 50 in place of "below half the maximum"
- [x] 2.3 Tests: `test_las_amarras.gd` (1 player on a generated reef: refused, walks to materials, mends twice, launches; 20 reefs hold two reachable mends)

## 3. The sea stops paying
- [x] 3.1 Flotsam table: coconut 3 → 1, plank 2 → 0.5

## 4. Hunger costs
- [x] 4.1 `starving_health_per_s = 0.2`; cause id `hunger` ("hambre"); two one-liners
- [x] 4.2 Tests in `test_death_cause.gd`, `test_death_lines.gd`

## 5. The ramp
- [x] 5.1 Crossing by stage: +8 s (cap 120, the final crossing at the top), flotsam −0.06, rock +0.03, debris +0.03, shark +0.1 (`CrossingPlan.roll(..., stage, final)`; `Crossing.launch` reads the keeper)
- [x] 5.2 Reefs thin: consumables and cups −10% per stage past 1, never below 1; raft materials never thin
- [x] 5.3 One more reef shark from stage 3 (`CreatureSpawnRuleData.extra_from_stage`)
- [x] 5.4 Tests: `test_la_travesia_ramp.gd`, `test_generated_pickups.gd`, `test_island_creatures.gd`

## 6. Per head
- [x] 6.1 `DifficultyScaling` rewritten as the one rule (`party_tuning.tres`): consumables ×(1 + 0.6 per extra player), cups +1, raft +2 driftwood and +1 rope
- [x] 6.2 `SandbarIsland.party_pickups` and `party_coconuts`: generated and handmade islands, a late joiner brings their share, the secret cay is never scaled
- [x] 6.3 The raft site's recipe by party (`BuildSite.set_party`, sent to clients); `PalmSync` holds a palm to a full party's count
- [x] 6.4 Tests: `test_difficulty_scaling.gd`, `test_generated_pickups.gd`, `test_la_travesia_net.gd`

## 7. Specs and docs
- [x] 7.1 Spec deltas: `journey`, `crossing`, `survival-meters`, `island-generation`
- [x] 7.2 `docs/GAME_DESIGN.md`: run length, hunger at zero, wear and the launch gate, flotsam and the ramp, co-op scaling
- [x] 7.3 Re-pinned tests, each with its reason: two-island run, arrival integrity, flotsam weights, driftwood ×0.8, palm cap, hunger never kills

## Open
- [ ] The generated layout's `scaling` field (0.8 on the reef's driftwood) is still in the chain and in the island text, unread, so the recorded island hash did not change. Drop it at the next re-record.
- [x] `openspec/specs/coop-networking` "Difficulty scaling": MODIFIED delta at `specs/coop-networking/spec.md` (2026-12-10, with `libreta-page`). The ×0.8 resource rule is replaced by the per-head rule; the patrol rule (+1 per 2 players) is kept, because it is still live as the patrol boat's creature data.
- [ ] The island-pressure measured bot (`tests/manual/`) is not re-measured against wear, hunger and the ramp.
- [ ] A dedicated final-crossing set piece (design decision 4).


Every element reads only what the drawing peer already holds; nothing new is synced and no autoload is added.

## 1. Journey row
- [x] 1.1 `JourneyRow` (`game/scenes/ui/journey_row.gd`), a thin dark row at (152,20)-(380,30): "Milla %d de %d", a to-scale track with a pip per stop and a land mark
- [x] 1.2 At sea the miles follow the viewer's crossing (`Journey.mile_between`), with a marker on the track
- [x] 1.3 The act's name for 4 s on arrival in a new act; it waits while a paper card covers the row
- [x] 1.4 The objective row moves to (152,32)-(380,42); both rows yield to the sign note and to any paper card (`RunHud.paper_over_rows`)
- [x] 1.5 Tests with exactly 1 player, offline: islands 1, 3, 6, mid-crossing, the final crossing, acts, English, another journey as data (`test_journey_row.gd`)
- [x] 1.6 A host and client test that both rows read the same miles ashore, mid-crossing and after landing (`test_journey_hud_net.gd`, with `libreta-page`)
- [x] 1.7 A crossing to or from an off-graph cay (the secret cay) sails no miles: the row keeps the mile of the island left and the marker rests on its pip (`RunHud.crossing_off_journey`; `libreta-page` design D7)

## 2. Raft chip
- [x] 2.1 `RaftReadout` (`game/scripts/ui/raft_readout.gd`) and `RaftChip` (`game/scenes/ui/raft_chip.gd`): "Balsa 70/120", a pip per fitting recipe, a 2 px bar, under the meters window and following it
- [x] 2.2 Orange under `launch_warn_below`, red under `launch_refuse_below` (slice A's crossing tuning, 50 and 30)
- [x] 2.3 At sea the chip reads the crossing's vessel (`CrossingHud.vessel_readout`); the strip leaves its integrity words out and its track takes the strip (`chip_covers`)
- [x] 2.4 Tests with exactly 1 player, offline: no raft, built, steps, pips, following the meters, a screen, at sea, another vessel, and the real shell from build to sea (`test_raft_chip.gd`)
- [x] 2.5 A host and client test of the chip on a client: built, at sea, beached worn, and for a late joiner (`test_journey_hud_net.gd`, with `libreta-page`)
- [ ] 2.6 Icons for the three fittings in place of position-coded pips (needs art)

## 3. Trend marks
- [x] 3.1 `MeterTrend` (`game/scripts/ui/meter_trend.gd`): the mean rate over 3 s, thresholds from `survival_tuning.tres`
- [x] 3.2 `TrendMark` (`game/scenes/ui/trend_mark.gd`): 5×3 chevrons in the value column's hundreds place; a value reading 100 shows none; never animated
- [x] 3.3 Tests: thresholds per meter, a drink, heat, a client's stepped values (`test_meter_trend.gd`), the marks on the bars (`test_meters_rows.gd`)

## 4. Rows that rest hide
- [x] 4.1 Calor hides at 0 and not rising; Ánimo hides at 80 or more and not falling; the window shrinks (`MetersHud.row_shown`)
- [x] 4.2 Tests with exactly 1 player's meters: hiding, returning, the window's size, status rows under four and six bars (`test_meters_rows.gd`)

## 5. Teammates
- [x] 5.1 Thirst is already replicated (`player.tscn`, `SurvivalMeters:thirst`): a 22×4 thirst bar under the health bar in `TeammateBlock`
- [x] 5.2 Tests: the block's layout, a sliver, a dead teammate, solo has none, and a host with a client over ENet (`test_teammate_thirst.gd`)

## 6. Text, spec, docs
- [x] 6.1 `journey_mile` in `game/resources/hud_text.tres` and `HudText.LINES`
- [x] 6.2 Spec delta `specs/ui-shell/spec.md`
- [x] 6.3 `docs/GAME_DESIGN.md` §4 "Reading the HUD" bullets
- [x] 6.4 Capture scene `game/tests/manual/capture_la_travesia_hud.tscn` (runs under `xvfb-run` with `--rendering-driver opengl3`) and PNGs in `docs/la-travesia/hud/`
- [ ] 6.5 The full suite, once the three slices are merged (only the HUD files were run here)

## Re-pinned tests, with reasons
- `test_objective_row.gd`: the band is (152,32)-(380,42), one row down, because the journey row took (152,20)-(380,30); its shell helper clears the run's opening card, which now covers the row as a sign note does.
- `test_top_band.gd`: the journey row and the raft chip's lowest place join the no-overlap set.
- No crossing HUD test needed re-pinning: without a run HUD's chip the strip reads as before.

## Design calls for the owner
1. The trend mark sits left of the value, in the hundreds place, so the meters window keeps its 132 px and stays left of the note label at x 140. The cost: a value reading 100 shows no mark.
2. Sed shows one arrow at its plain resting drain (by day in the shade), as asked ("at about the resting rate or more"), so by day the Sed row nearly always carries a mark; only the night's slower drain shows none. Raising the one-arrow threshold above resting would make the mark rarer and louder.
3. The journey track is to scale (miles), not evenly spaced, so the sandbar and the coast cay sit 7 px apart and the last leg is the longest.
4. The act's name replaces the miles for 4 s; the run's first island announces nothing (the opening card speaks there).
5. The raft chip sits under the meters window and moves down as rows appear, rather than at a fixed place.
6. Fittings are pips by position (clavazón, defensas, toldo: the catalog's order), not icons or letters: three letters did not fit beside "Balsa 120/120".
7. At sea the chip also shows a board's or a car's integrity ("Tabla 30/40") with the strip's own colour steps; swimmers get no chip and the strip keeps "A nado".
8. The journey and objective rows hide under any paper card that covers them. Since `libreta-page` (2026-12-10) the libreta's card sits under the objective row at (200,44) ashore and covers neither; at sea it keeps the sign note's place and the rows yield.
9. A dead teammate shows no thirst bar; a downed or disconnected one keeps it.


## 1. Data and rules
- [x] 1.1 `game/resources/dialogue/libreta_lines.tres`: 8 promises and their 8 answers, 4 lines for each stop 2 to 6, 4 shared lines, 2 night, 2 worn raft, 3 mourning, 4 landing, the sandbar note's frame and default line; Spanish with English beside it
- [x] 1.2 `Libreta` (`game/scripts/run/libreta.gd`): promise by (seed + slot), one line per island index and never two, lines that answer a death, a worn raft and the night, the landing line, headers "Día n · Milla m", reading time
- [x] 1.3 `Perfil` (`game/scripts/run/perfil.gd`): `user://perfil.cfg`, version 1, the last line in both languages, nothing else

## 2. In the run
- [x] 2.1 `LibretaCard` (`game/scenes/ui/libreta_card.*`): the paper card on the HUD, queued pages, reading time, interact dismisses without taking the press
- [x] 2.2 `LibretaKeeper` (`game/scripts/run/libreta_keeper.gd`): under IslandTravel; promise at run start, a line on `island_loaded`, the landing on `journey_landed`, the summary and the profile at the run's end
- [x] 2.3 The sandbar note "pa'l que venga detrás": a second sign two cells east of the hut note, from the profile (default line on a first run)
- [x] 2.4 Shell hooks: three lines in `game/scenes/shell/game_shell.gd` (`_build_run`, `_enter_run`, `_check_run_over`)

## 3. The end of the run
- [x] 3.1 `RunSummary`: `landed`, `libreta`, `landing`, `ending`
- [x] 3.2 `SummaryScreen`: "La libreta" under the rows; the heading "Llegaste: noventa millas"; the press gate starts after the card
- [x] 3.3 `LibretaEnding` (`game/scenes/shell/libreta_ending.*`): the landing card, read back entry by entry before the summary

## 4. Tests (exactly 1 player, offline)
- [x] 4.1 `game/tests/unit/test_libreta.gd` (18): seed and slot, one line per island, answers, landing, both languages, length and wrap caps, the sandbar note's fit, the profile round trip and versions, the card's and the landing card's timing, the longest libreta on screen
- [x] 4.2 `game/tests/unit/test_libreta_run.gd` (13): through the shell: promise without pause, arrival line, capture restart writes nothing, death summary and the line it leaves, the next run's sandbar note, the landing card then the summary, the whole journey to the landing
- [x] 4.3 `test_hut_note.gd` re-pinned: it finds the hut note by its name, since the sandbar now has a second sign that is not the layout's

## 5. Docs
- [x] 5.1 Spec deltas: `specs/libreta/spec.md` (new), `specs/endings-progression/spec.md` (the landing card)
- [x] 5.2 `docs/GAME_DESIGN.md` §12: "La libreta"

## Open
- [x] A "Libreta" button in the run menu that shows the libreta so far: its own change, `libreta-page` (2026-12-10).
- [ ] The summary and the landing card's fixed words ("La libreta", "Llegaste: noventa millas", "Pulsa para seguir") are Spanish only, as the rest of the summary is today.
- [ ] A host and a client run together by hand: the keeper is local and sends nothing, and the co-op suites that build a client run pass, but the promise card on a real second machine has not been looked at.
- [x] The card moved under the objective row, (200, 44), in `libreta-page` (design D6); screenshot `docs/la-travesia/hud/paper_card_x1.png`.

## Decisions for the owner
1. The promise is second person ("Le dijiste a tu vieja…"); the libreta's lines are first person. The landing answers the promise with one short line (the promise's own answer), so the run closes the loop it opened.
2. A death is saved as the libreta's last island line with no word that its writer died: the note on the sandbar reads as left by someone who passed through.
3. Reacting lines replace the stop's line rather than add to it, so a libreta is never longer than the islands reached; worn raft and night happen at most once a run.
4. The sandbar note is placed by code beside the hut note (no edit to `sandbar.tres`), because its words come from the player's profile, not from the layout.
5. Stop lines are picked by a roll of (seed, slot, island), not `(seed + n) mod count`, so two seeds four apart do not read the same libreta. Promises and reacting lines keep the `(seed + n) mod count` rule.

