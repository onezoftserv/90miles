# Tasks: la-caleta

## 1. Data

- [x] 1.1 `resources/routes/esperanza_ii.tres`: La Esperanza II, a SIGHTING route; three nails (HAS_ITEM, ACTOR, `consume`), FIXED capacity 3, boarding radius 6; a boat of integrity 200 not kept on arrival, 60–75 s, sharks and squall damage halved as `fishing_boat`; seen at launch.
- [x] 1.2 `coast_cay.tres`: one rolled row (`esperanza_ii`, chance 0.4, carrier `ramon`, hint) and the mooring `route_starts` (57, 28), with no POI.
- [x] 1.3 `ramon.tres`: a second rule on the handmade island `coast_cay`, island 2, beside the boat (`route_id`); `max_per_run` 2. `NpcSpawnRuleData.layout_ids` (checked against `islands/`), read by `NpcPlacement.rule_for` beside `chain_ids`.
- [x] 1.4 `ramon_talk.tres`: `esperanza_ii_greet` (5 lines: the boat, the price, the seats, the night), `esperanza_ii_ready` (2 night lines, and a variant for any other phase: wait for the dark), `esperanza_ii_chat` (3, rotating); his two memory lines reworded to fit either trip.
- [x] 1.5 `hud_text.tres`: the prompt's verb and label for `route_esperanza_ii` ("Subir a" / "La Esperanza II (tres clavos)").

## 2. Code

- [x] 2.1 `IslandLayout._read_starts`: a start of a route the island may roll is read, and may name no POI (no decor); a start of an offered route still needs its POI.
- [x] 2.2 `IslandRoutes.leaves_with_riders`: a tended carrier or a named skipper's boat leaves with its riders on every peer (`_depart`), is told to joiners (`send_progress` care), and `carrier_ready` refuses a gone one.
- [x] 2.3 `CarrierTalkKeeper` (an `NpcRole`, node `Carrier`, registered after the locks): `<route>_greet` / `_ready` / `_chat` for an NPC by his own moored boat, with its own record of who met him there; on the host, when his boat sails he is gone from that island and every peer withdraws his body (`sailed`).
- [x] 2.4 `InteractPrompt.route_launch_lines`: the raft's launch warning for any route seen at launch; a carrier ready to ride shows it.

## 3. Tests

- [x] 3.1 `test_la_caleta.gd` (9): the row and the mooring, four runs in ten (400 hashes: 120–200) and none as drawn, the deal and the seats, the built island and where the boat and Ramón stand (61 steps from the landing, the post's nails 20 from him), the start checks, the payer and the two nearest, one boatload for a named skipper and not for a nameless one, his lines (with the shared people check), a rule naming a handmade island.
- [x] 3.2 `test_la_caleta_solo.gd` (2, exactly 1 player offline, through the shell): his talk at the boat, two nails start nothing, by day his ready line and the prompt's warning, at night the ride (nails paid, boat and Ramón gone, the run's flag), the landing on the first reef and his first meeting there with the trip; and a coast cay with no cove.
- [x] 3.3 `test_la_caleta_net.gd` (3): every peer rolls the cove the same way; a client pays and rides while the host's player stays, the boat leaves both peers, the one left behind cannot follow, a joiner finds no boat; with real shells, Ramón by the boat on both peers, his talk picked on the host, gone from both coves when the boat sails, never told to a late joiner.
- [x] 3.4 `test_first_voices.gd` re-pinned (two rules, two islands a run, the cove's rule only with the boat and only on island 2), and `test_trade.gd`'s count of Ramón's rules (two: the trading one stays first). `test_survivor_lines.gd` lists the route: La Esperanza II has two arrival one-liners of its own in `survivor_one_liners.tres` (la-cuenta: every route has its own lines).

## 4. Checks

- [x] 4.1 `openspec validate la-caleta`; import twice with no ERROR.
- [x] 4.2 The 230 test files that touch routes, carriers, NPC placement and talk, the prompt, the HUD text, content checks or the coast cay, one at a time: 2,045 of 2,046 tests passed on 2026-12-13; the one failure was `test_trade.gd` counting one rule for Ramón (re-pinned, 6 of 6). `test_run_bot.gd` (seed 39): 6 of 6.
- [x] 4.3 `la-esperanza` 5.1 points here.

## 5. After

- [ ] 5.1 Ramón's other quests (*Las nasas* in full, *La foto*) and an ending that names him.
- [x] 5.2 La Esperanza II drawn with her name on the bow: not built (decided 2026-12-13). The hull's side band is two or three rows tall on the 48×32 sighting and the 64×32 deck, so no name reads at that size, and a livery of her own would have to follow Ramón across both of his routes. She keeps the fishing boat's art; her name is in his talk, the prompt and the survivor lines.
