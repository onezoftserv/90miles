> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 3). Fourth in the building order, after `quien-es-el-ultimo`, `vecinos-de-mar` and `y-la-balsa`. Written on 2026-12-23 against main at `6d50a9e5`; check the file names again before starting.

## Why

Island 1 is where everybody is, and nobody there changes. La señora del cayo stands under a palm in half the runs, Marisol in a fifth, and in four runs of ten there is no one at all. A careful player builds the raft and leaves. And the raft's one place for something heavy, which can already be dragged, loaded and carried to the next island, is empty in every first crossing, because nothing heavy has ever lain on island 1.

This puts a man there with a different business each time, closed that same morning, and the one big useless thing he had bought for it. He would like you to take it. You have to drag it, it does something at sea, the sea wants it, and Ramón wants it too.

## What Changes

- **Felo**, under a palm of island 1 with a painted sign, in one run of two. Barber, gym owner, mattress maker, plumber, party photographer or sculptor, by the run's number: always up to this morning.
- **His thing lies beside him**, and it is a heavy find like any other: whoever wants it drags it, slowly alone and at walking speed between two. Nothing to accept and nothing to sign. Not taking it costs nothing but his opinion of you.
- **It rides on the deck, and everybody sees it.** It is tied down with one rope, once, or a swell takes it, unless somebody holds on to it. Alone, holding the thing means not holding the raft.
- **Three are used by hand at sea:** the barber's chair gives Ánimo to whoever sits in it, the bike with no wheels bails out the raft while somebody pedals, and the mattress gives energy back until a squall wets it. Whoever uses one is not paddling.
- **Three are seen by the cutter:** the toilet takes the edge off a squall and shows in a searchlight, tied down or not, and if they find you it can be thrown over, because they stop to pick it up; the backdrop is, from far away and once in the run, a yacht; the bust is saluted, just in case, and that buys a few seconds.
- **Ramón wants it**, whatever it is, wherever he stands: rope, salt and his blessing. He asks, and you say yes or "ni loco"; then he trades as always.
- **It is remembered**: in the libreta, and on the last page if you land with it. "You crossed ninety miles with a toilet."
- **Not in the first trip of a new player.**
- **Solo:** one player drags it, ties it and uses it in the gaps between one danger and the next. **With friends:** two carry it at walking speed, one sits in the chair while three row, and that is the argument.

The plan's other two businesses (the Russian fridge and the plaster cake), the other people who want the thing and pay better than Ramón, and the thing in the last picture are the change after this one.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: ADDED "Felo and his business", "Ramón wants the big thing"; MODIFIED "Choices in a talk" (as `con-su-dibujo` left it: somebody who trades may ask first and trade after).
- `player-movement`: ADDED "Felo's thing ashore"; MODIFIED "Delivering a heavy find" (as `lo-pesao-no-estorba` left it: his thing goes before any other find, and the raft's prompt says that it has no rope on it and what would stay).
- `crossing`: ADDED "The big thing on the deck", "Tied, held or gone", "A big thing used by hand", "What a searchlight makes of it"; MODIFIED "Which job a press takes" (as `vecinos-de-mar` left it).
- `endings-progression`: ADDED "Felo's turn", "The big thing on the last page"; MODIFIED "The host's next number" (as `y-la-balsa` left it: one more thing a new player is not up to yet).
- `coop-networking`: ADDED "The big thing on every peer".
- `libreta`: ADDED "The big thing in the libreta".
- `art-pass`: ADDED "Felo, his sign and his things".

## Impact

- New: `scripts/npc/felo_deck.gd` (what the number deals), `scripts/npc/felo_keeper.gd` (his talk, his sign, laying the thing), `scripts/npc/tareco_buyers.gd` (Ramón's offer), `scripts/interaction/tareco_row.gd`, `scripts/crossing/crossing_tareco.gd` and `tareco_point.gd`, `scenes/art/tareco_look.gd`, `resources/tareco_tuning.tres`, `resources/npcs/felo.tres`, `resources/dialogue/felo_talk.tres` and `felo_libreta.tres`, `scenes/npc/looks/felo.tres`, and the drawings, which are done (`docs/v2/art/felo-y-el-tareco.md`): his head and his clothes, his sign, the six things, their ropes, and each of them in the sea.
- Changed: `scripts/interaction/heavy_loads.gd`, `heavy_load.gd` and `resources/heavy_loads.tres` (six rows of weight 0, so no reef's dice move), `scenes/crossing/crossing.gd`, `scripts/crossing/crossing_swell.gd`, `crossing_cutter.gd`, `cutter_tuning.gd` with its two files and `crossing_result.gd`, `scenes/ui/crossing_hud.gd`, `scripts/routes/island_routes.gd` (what left on the raft), `scripts/npc/npc_keeper.gd` and `npc_role.gd` (one hook: the last word of a talk), `npc_choices.gd`, `trade_keeper.gd`, `scenes/ui/interact_prompt.gd`, for the drawings `scenes/crossing/crossing_cutter_look.gd`, `scripts/light/night_darkness.gd`, `scripts/player/body_look.gd` and `scenes/art/terrain_view.gd` (no bush under a thing), `scripts/run/run_snapshot.gd`, `resources/run_save_tuning.tres`, `lo_que_trae.gd`, `quien_sigue.gd`, `hud_text.tres`, `resources/npcs/ramon.tres` and `resources/dialogue/ramon_talk.tres`, `tests/hooks/pre_run.gd`, `tests/helpers/run_bot.gd`, `tests/manual/coop_full_run.gd`.
- About 4,200 lines with tests, texts and documents, in three pull requests: Felo with the things that need no hands (2,500), the three used by hand (950), Ramón (750). For scale: the short-wave radio with its battery was 1,848 (#300), the other balseros 2,348 (#340).
- No island or person already in the game is dealt differently. It raises the seed's version ("the series", change `la-serie`) if that exists by then, because the same number now brings somebody more.
- **Already in v1 (#578):** what rode beside the raft is laid off its work point, counts from any part of the raft, and the launch prompt names it.
- No new autoload, no new file in the profile.
