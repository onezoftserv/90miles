# Design: el-bote-amarrado

## Context

`docs/ISLANDS.md` §7 gives the storm key's escape routes: "Raft (rebuilt after the storm), tarp sail (the post-hurricane wind is perfect), the family's boat if you helped them tie it down". Its POI table adds the family house ("Los cubanos de Bahamas; a bed …; hurricane warning") and the dune ("Dig in with hands or oars"). `el-ciclon` built the key and left "the family's bed and their boat (tie it down, take it); digging in with an oar" in `TASKS.md`.

What exists:
- **The storm key** (`chains/storm_family.tres`): routes raft and tarp sail guaranteed, Papo's launch (`wreck_repair`, starter POI `varadero`) at a chance of 0.5, route count 2 to 3. The family's house (`casa_de_la_familia`) is the signature POI. It stands (`PoiData.stands`), on scrub at least 5 tiles from the water, with a 3×3 roof and its porch facing west. Rosita stands at its door and talks from `dialogue/rosita_talk.tres`, by run flags and the weather.
- **The hurricane** (`HurricaneKeeper`, a session child on every peer): warned at the landing on the host's sky, it comes in 150 s later and blows 240 s. `ties_open()` holds while it is warned and more than `TIE_CLOSE_S` (2 s) away. `sea_closed()` holds while it is warned or blowing, and `IslandRoutes.start_for` refuses every start then. `SandbarIsland._on_hurricane_came_in` runs on each peer when its own sky brings the storm. On the host it takes the stills and catchers and smashes an untied raft.
- **Carriers** (`RouteSighting`, `IslandRoutes`): a SIGHTING route's carrier floats on the shore water nearest its starter POI. A tended carrier (`free_hold_s`, care steps) is freed by a hold, then fed, then ridden. The care is the host's (`share_care`), sent to every client and to a joiner (`send_progress`). A tended carrier leaves with its riders and is gone. `los-remos` lets a route start at a POI the island already stands, with nothing placed again (the keeper's dock).
- **Run flags with lines** (`el-canal-68`): a run flag set in play shows its `HudText.flag_lines` line on every peer, never on a join.
- **The raftless kit** (`las-noventa-millas`): a party that lands on the final bar with no raft finds 2 inner tubes, 6 ropes and 6 driftwood in its raft site, up to what its raft needs.
- **Pits** (`el-ciclon`, `la-pala`): the hand pit (`hueco_a_mano`) and the shovel's pit (`hueco`, dug with the shovel oar) are the same structure (`Hueco`), and a dry pit shelters from the wind and the harm (`GridTerrain.is_sheltered`). The shovel pit has no test on the storm key.

## Goals / Non-Goals

**Goals:**
- The family's boat as the doc has it: help tie it down before the storm, ride it after.
- A reason to listen to Rosita and to spend some of the warning on someone else's belongings.
- Solo first, every peer the same, and no island's ground, finds or draws moved.

**Non-Goals:**
- The family's bed. It changes rest (a whole day slept, everything restored), so it is a change of its own (next in the queue).
- Rosita's husband as an NPC body, or a quest log. The boat is his, and Rosita speaks for the family.
- Staying with the family "forever" (an ending). Endings are the endings thread's work, and that thread is finished, so this needs the owner's word.
- A run-bot rule (D9).

## Reference games

- **Brogue CE**, `src/brogue/Movement.c`, `freeCaptive()`: a shackled captive is freed by the player's turns spent beside it and becomes an ally who fights for them. **Borrowed:** help given with one's own time at someone's place, repaid later by what they do for you. **Rejected:** an ally that follows and fights. The family stays home; the repayment is one ride.
- **Shattered Pixel Dungeon**, `actors/mobs/npcs/Ghost.java`, `Ghost.Quest` (`given`, `complete()`): a resident asks for help and pays when it is done. **Borrowed:** the asker says what is needed and what comes of it, and the reward waits for the danger to pass. **Rejected:** a quest given and handed in by talk. The tie is done at the boat, and the reward is the boat itself.
- **DCSS**, `crawl-ref/source/god-companions.cc`: companions are tracked so they persist across levels. **Rejected:** nothing of the family's leaves the key but the ride, and the boat goes home with the husband.
- **DST** (wiki "Anchor"): a dropped anchor holds a boat against wind and waves. In "Hurricane Season" (Shipwrecked) the season's storms wreck what is not secured. **Borrowed:** a boat must be made fast before the storm, or the storm takes it. **Rejected:** wind pushing a boat about. The boat is either tied or lost, decided once, when the storm comes in.

## Decisions

**D1. A carrier route, tended by a tie.** `routes/bote_familia.tres` is a SIGHTING route like Papo's launch and the keeper's rowboat. Its care is one hold, `free_hold_s` 8, and it has no care steps. A new flag, `RouteData.storm_tie`, says the freeing is a tie against the island's hurricane:
- The carrier offers the tie (`RouteSighting` enabled at stage FREE) only while `HurricaneKeeper.ties_open()` holds on that peer.
- On the host the completed hold ties it only if `ties_open()` still holds on the host's sky. A client's hold that ends inside the 2 s margin ties nothing, as the raft's job does (`Raft`: `tied = tied or _ties_open()`).
- With no hurricane on the island it is never tied. The route is offered only on the storm key, which always has one.

Why a hold with nothing spent: the family has the rope. The cost is the time and the walk to the shore during a warning that is also needed for the raft's tie, the shelter and the gathering before the storm takes things. Why 8 s: longer than the raft's tie (3 s, with your own rope) and the rowboat's bailing (8 s). It is a two-person job done by one helper. Why the `free_*` stage and not a new stage: the stage machine, its prompts, its sync and its joiner state already exist; a tied boat is simply a freed carrier.

**D2. The loss when the storm comes in.** On the host, `SandbarIsland._on_hurricane_came_in` calls `IslandRoutes.storm_came_in()`. That function loses every offered carrier whose route is a storm tie and which was not freed: `share_care(route, false, fed, true)`, gone on every peer. It also sets the run flag `<route>_perdido` (`bote_familia_perdido`). The tie sets `<route>_amarrado` on the host when it completes. Why flags: the line on every peer comes from `HudText.flag_lines` with nothing new sent; Rosita's talk can read them (D6); and they name the route, as `rode_with_<npc>` names its skipper. Why not on each peer's own `came_in`: the loss is a host decision, like the raft's smash. Clients hear it through `receive_care`, and a joiner through `send_progress`.

**D3. Where the boat is.** The chain row names the family's house as the starter (`starter_poi_id` `casa_de_la_familia`, guaranteed, `starter_required`). The house already stands, so `PoiPlacer.place_starters` starts the route at its anchor with no draw, no cells taken and nothing laid (`los-remos`). `IslandRoutes.place_sightings` floats the boat on the shore water nearest the house. The house is at least 5 tiles inland, so the boat is a short walk off, usually on the lee shore its porch faces. Why the house: the boat is the family's, moored by their door, and a starter that is already standing moves nothing else on the island.

**D4. The storm key's route count.** 2 to 3 becomes 3 to 4. The boat's row is guaranteed, so the same draw of the count leaves the same number of rolled routes. `randi_range` with the same span consumes the dice the same way, so Papo's launch rolls exactly as before. The island's text gains `bote_familia` in its `routes` line and a `start` line at the house; its rows, POIs and pick-ups are unchanged (the unit test compares the whole text over run seeds 1 to 100, and the hotel's over 1 to 20). One thing could move: carriers are floated in offer order, and the boat (guaranteed) comes before Papo's launch, so the launch keeps 4 tiles from the boat. Measured by hand over run seeds 1 to 200 with the standard drawn: the boat floats 8.2 tiles from the house's anchor on average and 12 at most; Papo's launch is offered on 53 of those keys, and the boat moves it on none.

**D5. The hotel leaves the boat out.** `ChainVariantData.absent_route_ids` lists route rows of the chain that the variant's islands do not roll. `ChainVariants.generating` drops them from the copy's table before the variant's own rows join. A variant that lists any changes generation. The hotel lists `bote_familia`, so its table is again the raft, the sail, Papo's launch, the almendrón and the board, its count 3 to 4, and its text and draws as before. Why a list on the variant and not a field on the row: the variant already says who is absent (`absent_npc_ids`: Rosita), and the boat is absent for the same reason.

**D6. The ride.** Once the storm has passed, the sea opens and the tied boat takes everyone within 6 tiles (capacity ALL).
- **The vessel:** a boat (BOAT) of 160 integrity, 60 to 75 s at sea before the ramp's scaling, with threats, sharks and squall damage at 0.5 and no dump. These are the mangrove skiff's numbers, the other small working boat.
- **Not beached** (`vessel_kept_on_arrival` false): Rosita's husband takes the boat home. The party lands on the next island with no vessel. That island is the final bar on every shipped path (island 6), where the raftless kit waits.
- **The raft stays** on the storm key.

Why that cost: the boat is the safest crossing of the leg, and it leaves the party to build on the bar under the last tide (`las-noventa-millas`: a lone player only puts in the work). The choice is real: a tied raft (25 integrity lost to the storm) sails on with its fittings and stove; the boat is safer but leaves them behind. Its prompt while the sea is closed says why, as the raft's does (D8).

**D7. Lines.**
- **Flag lines:**
  - `bote_familia_amarrado`: "Amarraron el bote de la familia. Cuando pase el ciclón, el marido de Rosita los saca de aquí." / "The family's boat is tied down. Once the hurricane passes, Rosita's husband will take you out of here."
  - `bote_familia_perdido`: "El ciclón se llevó el bote de la familia." / "The hurricane took the family's boat."
- **Rosita** (no digits, four rows, the spoken contractions):
  - **A greet line** appended to her warning greeting (all three already said in turn): "Y el bote de mi marido 'tá ahí en la orilla, suelto. Ayúdame a amarrarlo, que él solo no puede, y cuando pase esto él los saca de aquí."
  - **A chat state while warned and the boat not yet tied** (not `bote_familia_amarrado`): one line in her pick, "El bote, mijo. Si el ciclón lo coge suelto, lo tira pa' Bimini."
  - **After the storm, tied** (`huracan_paso` and `bote_familia_amarrado`, priority above her after-talk): "El bote aguantó gracias a ustedes. Cuando digan, mi marido los lleva hasta la última barra. Más allá no se mete, que allá 'tán los americanos."
  - **After the storm, lost** (`huracan_paso` and `bote_familia_perdido`): "Se llevó el bote. Bueno, un bote se hace otra vez. Lo que no se hace otra vez es la gente."
- **Prompts** (`hud_text.tres`): `free_bote_familia` "Amarrar" "el bote" / "Tie down" "the boat"; `route_bote_familia` "Zarpar en" "el bote" / "Sail" "the boat".
- **Arrival lines** (`survivor_one_liners.tres`, state `bote_familia`), two, as every route has: "El viejo ni miró pa'trás. Dio la vuelta y se fue pa' su cayo." and "Sin balsa y sin bote. Ahora sí que hay que inventar." The second says what the landing means.

**D8. The prompt says the sea is closed.** A carrier ready to ride on a key whose hurricane is warned or blowing adds the rough-sea refusal line to its prompt (`InteractPrompt`, beside the raft's own). It holds for Papo's launch on the key too. A launch asked then is refused as before.

**D9. Run bot: no rule.** The bot launches only the raft and never tends or rides a carrier (not the turtle, the dolphins, the launch, the skiff or the rowboat). Teaching it a tie and a boat launch would be a new kind of bot work for one route. The bands pair the storm key before and after this change on the same seeds, so they show the change moves nothing the bot does. The boat's effect is argued in D6: one safer leg against a raft built under the last tide.

**D10. Digging in with an oar.** `docs/ISLANDS.md` "Dig in with hands or oars": the hand pit is `el-ciclon`'s; the shovel oar (`shovel_oar`, a DIG tool) digs `la-pala`'s pit, `hueco`, which is offered in any weather and is the same `Hueco` structure. A solo test digs it on the dune while the storm is warned, stands in it when the storm comes in, and checks no push and no harm. Nothing is built; the follow-up is struck in `TASKS.md`.

**D11. Art.** `bote_familia.png`, six 48×32 frames drawn for this change (own work): a small wooden boat of mismatched wreck planks with an outboard. Two frames moored loose on one slack bow line (`sunk`, the FREE look). Two more the same for `bailed` (never shown: the route has no care steps). Two tied fore and aft with its tarp lashed over (`mended`, the RIDE look). The hand source goes in `tools/art/fixes/creatures/`, the recipe in `creature_sheets.json`, and the `SpriteFrames` in `sighting_art.tres` `route_frames`. The crossing uses the fishing boat's open deck (no `route_decks` entry): it is a fishing boat.

**D12. Bands.** Heading `storm_family` on the shipped journey, this tree against main, the same seeds: careful 20, veteran 10, four players 10, novice 10. Expected identical runs (D4, D9); any pair that parts is read before anything is tuned. Measured 2026-12-15 (seeds 1–20 careful, 1–10 the rest; the base was `el-reparto`'s tree, whose game is the one this change is built on): all 50 pairs played the same run on both sides, 41 of them through the storm key. Careful 12/20, veteran 7/10, four players 5/10, novice 0/10 on both sides; losses the same (thirst 13, crabs' raid 5, drowning 4, hunger 2, a rock 1, one four-player run stalled on island 5). Nothing tuned.

## Risks / Trade-offs

- **The boat makes the leg too easy** → it is one leg, it costs the raft, and it is earned only by a party that listens and walks to the shore in the warning. If owner playtests find it too strong, the tie can take the party's own 2 ropes (one number in the data, and the care step machinery already exists).
- **Papo's launch could move on a few keys** (D4) → measured: on none of 200; were a later shape to move it, the bot never uses it, and a carrier 4 tiles further along the shore changes no rule.
- **The storm key's text changes** → anything keyed on its hash (its art key) is re-read. Its rows are unchanged, and the finds seeded from the rows do not move.
