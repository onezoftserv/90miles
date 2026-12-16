## 1. Data

- [x] 1.1 `scripts/crossing/fardo_tuning.gd` (`FardoTuning`, `standard()`) and `resources/fardo_tuning.tres`: set piece `the_bale`, piece `fardo`, flags `set_piece:the_bale:adrift` and `set_piece:the_bale:agarrado`, `line_s` 3.5, the sighting and taken lines in Spanish and English (each fits two rows of 40 glyphs); verify a unit test loads it.
- [x] 1.2 `resources/set_pieces/the_bale.tres` ("El fardo": Spanish and English text, context CROSSING, `min_island` 1, chance 0.05, `once_per_run` true).
- [x] 1.3 `resources/items/fardo.tres` ("Fardo" / "Bale", stack 1, weight 5, no use, `spawn_weight` 0, `trade_value` -1, words that never name what is inside) and its icon (task 6.1).
- [x] 1.4 `resources/crossing_tuning.tres`: `fardo` appended last to `flotsam_items` with weight 0; `CrossingPlan._rolled_piece`'s fallback returns the last row with a weight above 0; verify a unit test draws 10,000 pieces (and the fallback) and never deals the bale.

## 2. The bale at sea

- [x] 2.1 `CrossingPlan.add_adrift(piece, tuning, lead_s, dice)`: one FLOTSAM beat in the middle of an open gap (`_open_slots`), on a lane within `flotsam_lanes`, both from `dice`; false and nothing added with no gap; verify unit tests (a gap taken, a lane in range, the pacing's minimum on both sides, none in the calm start, the squall's blow or the reef line, false on a full plan).
- [x] 2.2 `CrossingFardo.applied(plan, session, tuning, route, final, run_seed, left_index)` (host): the bale's beat when `SetPieceSites.rolled(the_bale, run_seed, left_index)` holds, not final, not a swim, the bale in the table and the run not marked `adrift`; its own dice for the gap and the lane; called in `Crossing.launch`'s host chain right after `CrossingBottle.allowed`; `CrossingFardo.mark(plan, session, tuning)` after the tiger's pass sets `adrift` when the plan still carries it. The island left comes from the travel keeper by method (`IslandTravel.journey_index()`, new); verify unit tests (pinned on, pinned off, final, swim, marked, seed 0 never, the mark only when it survived).
- [x] 2.3 The take: `Crossing.take_flotsam` hands the bale to `CrossingFardo.take` (the bag, else false and still floating; the run flag `agarrado`; the taker and when); `_touch_flotsam` skips the bale; the play state carries `fardo` (the taker), read by clients, rebound on reconnect; verify unit tests (aboard takes it, a swimmer's touch does not, a full bag leaves it, the flag on the host only, a client reads the taker).
- [x] 2.4 `CrossingFardo.line_for`: the sighting line from when its beat comes on the sea for `line_s`, the taken line from the take for `line_s`, nothing when it drifts past; `CrossingHud.current_line` lists it among the extras after the bottle's; verify unit tests (both lines at their moments, none when left, none on a plan without it) and `test_letra_entera` still passes.

## 3. Its owners

- [x] 3.1 `SmugglersData`: `comes_for_flag`, `met_flag`, `price_item` (empty by default); `SmugglersKeeper.is_gone`: a crew with `comes_for_flag` is gone unless that flag is set and `met_flag` is not (and not on the island it left); `_leave` sets `met_flag`; verify unit tests (the run's own smugglers unchanged: their roll and their island).
- [x] 3.2 The price: with `price_item`, `talk` offers when the talker carries it, the second talk takes one and sets the tow flag and the dealt flag; a talker without it hears `offer_empty` and loses nothing; `prompt` offers the pay prompt only to a talker carrying it; the robbery unchanged; verify unit tests (trade, no bale no deal, robbed with the bale, a Músico gets the deal).
- [x] 3.3 The arrival notice: when a crew comes ashore and its talk has `arrive_notice` lines, the host sends `arrived(npc_id)` to every peer, which shows it as a HUD notice; a joiner after it gets the ashore state with no notice; verify unit tests (the bale's owners tell it once a night, the run's own smugglers tell nothing).
- [x] 3.4 `resources/npcs/lancheros_del_fardo.tres` (beach, from island 1, no chain filter, `max_per_run` 0, dialogue `lancheros_del_fardo_talk`), `resources/npc_smugglers_lancheros_del_fardo.tres` (night, sight 5, deal chance 0.5, Músico and El Chino, rob 4 s, run 8 tiles, tow `fardo_tow` 0.6 and 60 s, the three new fields), `resources/dialogue/lancheros_del_fardo_talk.tres` (offer, offer_empty, deal_done, rob_talk, call_deal, call_rob, call_robbed, call_got_away, pay_prompt «Dar el fardo», left_notice, left_dealt_notice, arrive_notice; Cuban speech, Spanish then English); verify the content loads and the generic NPC and dialogue checks pass.

## 4. The run bot

- [x] 4.1 `tests/helpers/run_bot.gd`: the attentive rider skips the bale; the crossing note says "bale adrift" when the plan carried one; verify a bot unit run with the piece pinned leaves it.

## 5. Tests

- [x] 5.1 `tests/unit/test_el_fardo.gd`: the data, the draw, `add_adrift`, `applied`/`mark`, the take, the touch, the lines, the keeper's new fields, the price and the notice (unit, no shell).
- [x] 5.2 `tests/unit/test_el_fardo_solo.gd` (1 player, offline, the real shell): the crossing from island 1 meets the bale (pinned), the player takes it from the deck and reads the line; on island 2 the owners stand hidden by day; at night they come ashore with the notice, see the player and, on a deal night, the player trades the bale for the tow (the bale gone, the tow flag set, they leave, the met flag set); and a second run where the player hides all night and meets them on the next island.
- [x] 5.3 `tests/unit/test_el_fardo_net.gd` (host and client): the client takes the bale and both peers show the taken line; the owners' arrival notice reaches the client.
- [x] 5.4 `test_item_sources` reads the bale's set piece as its source; the item icon count; verify both pass.

## 6. Art, docs, balance and checks

- [x] 6.1 The bale's hand icon (`tools/art/fixes/items/fardo.png`, `tools/art/item_icons.json`, built into `game/assets/art/items/fardo.png`, licence blocks in both items `License.txt`) and the owners' look (`scenes/npc/looks/lancheros_del_fardo.tres`); verify the art checks and the four Python tool suites.
- [x] 6.2 `docs/ISLANDS.md` row 10 "Built by `el-fardo`", `docs/ITEMS.md` (the bale), `docs/BESTIARY.md` #35 (the bale's owners), `docs/CONTENT_MANIFEST.md` (`the_bale` done), `TASKS.md`; verify by reading them.
- [x] 6.3 Bands on the shipped journey (careful 1–20, four players 1–10) in frozen worktrees against this change's base, written into design D11; verify the numbers sit in the targets or say why not.
- [x] 6.4 Import twice, smoke, the full GUT suite in its three shards, the four Python tool suites and `openspec validate el-fardo`; verify all pass.
