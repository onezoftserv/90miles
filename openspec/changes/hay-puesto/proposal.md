> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 4, second half). After `el-amarillo` (the man, his arrow and `stand_by_post`), `a-mano-alzada` (the vote that turns the arrow with friends), `y-la-balsa` (whose deck it asks), `vecinos-de-mar` and `quien-es-el-ultimo`. Written on 2026-12-23 against main at `e4d0c7bf`; check the file names again before starting.

## Why

With four aboard, three of them have nothing to do three quarters of the time. Alone, the raft is quiet between one danger and the next. And the arrow at the fork, which now has a price, still leads nowhere that matters to anybody but you. In Cuba nobody travels with an empty seat: whoever has one is asked, at every corner, *¿hay puesto?* Here there is always one on a raft. This gives it to somebody: a man with a pig who emigrates every December, a man who knows everything about the sea, and a groom who has run away from his own wedding photos.

## What Changes

- **In the man in yellow's runs, one of the three forks has somebody sitting by the arrow** who wants to go to one of the two islands. Point it his way and he gets up; point it the other way and he sits down again. He crosses with you once, by raft or by boat, and on the next beach he pays you by how the trip went.
- **The pig** gets nervous twice or so in a crossing, never while something is coming at the raft; with three or four aboard, twice as often, because there are hands for both. Somebody scratches him for a second and a half, or he squeals and everybody's Ánimo pays for it. Alone, that means letting go of the paddle.
- **The man who knows** calls every rock three seconds before the game does. One call in five is a guess, and there is a way to tell.
- **The groom** paddles on whatever side you do. Alone you steer like two; with friends you steer faster than any party can.
- **They eat nothing, cannot be hurt and count for nothing at the end.** Take the other road and nobody holds it against you.
- **It is remembered**: the libreta, the last page, the man in yellow, and the passenger himself, the next time.
- **Solo:** every one of the three is worth taking alone, and none needs a second pair of hands. **With friends** the pig gives somebody a job, the groom gives everybody speed, and the man who knows gives them something to argue about.

The other three passengers of the plan (the courier and her bundles, the couple, the inspector) and what the other raft asks for are a later change.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `journey`: ADDED "Somebody wants a lift".
- `npcs-dialogue`: ADDED "The passenger at the arrow", "What a passenger says", "The passenger pays"; MODIFIED "The man at the arrow" (of `el-amarillo`: his word about whoever waits).
- `crossing`: ADDED "A passenger aboard", "The pig gets nervous", "The man who knows calls the rocks", "The groom at the paddle", "How the trip went"; MODIFIED "Which job a press takes" (of `vecinos-de-mar`, as `felo-y-el-tareco` left it: the pig, while he is nervous).
- `coop-networking`: ADDED "The passenger on every peer".
- `endings-progression`: ADDED "A passenger's turn", "The passenger on the last page".
- `libreta`: ADDED "The passenger in the libreta".
- `content-data`: ADDED "The party box".
- `art-pass`: ADDED "The passengers and the pig".
- `audio`: ADDED "The pig is heard".

## Impact

- New: `scripts/npc/pasajero_deck.gd` (what the number deals), `pasajero_keeper.gd` (`Npcs/Pasajeros`: at the arrow and on the next beach), `pasajero_data.gd` and three files in `resources/pasajeros/`, `scripts/crossing/crossing_pasajero.gd` (his state at sea), `puerco_point.gd`, `scenes/crossing/crossing_pasajero_look.gd`; `resources/npcs/` and `resources/dialogue/` for the three, with their looks; the pig; `resources/items/cajita.tres`; two sounds. The drawings are done (`docs/v2/art/hay-puesto.md` and `hay-puesto-puerco.md`): three heads, three outfits and a rope, four gestures, the box, and the pig in five poses.
- Changed: `scripts/routes/island_routes.gd` (`departure_pasajero`), `scenes/shell/game_shell.gd`, `scenes/crossing/crossing.gd` (launch, play state, end), `scripts/crossing/crossing_steer.gd` (one more at the paddle), `crossing_result.gd`, `vecino_pass.gd`, `scenes/crossing/crossing_companions_look.gd`, `scripts/npc/sea_talk_keeper.gd`, `scripts/npc/npc_keeper.gd` (one question before placing), `amarillo_keeper.gd`, `scripts/npc/npc_look_data.gd` (the gestures a look keeps) and `npc_body.gd` (it plays them, with an offset and a flip of its own), `scenes/ui/interact_prompt.gd` and `call_windows.gd` (how far from each one a prompt and a word hang; the pig's point), El amarillo's lantern (its circle in the night), `scripts/run/run_snapshot.gd`, `lo_que_trae.gd`, `libreta_keeper.gd`, `resources/crossing_tuning.tres`, `crossing_text.tres`, `tests/hooks/pre_run.gd`, `tests/helpers/run_bot.gd`, `tests/manual/coop_full_run.gd`.
- Documents: `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/CONTENT_MANIFEST.md`, `docs/LORE.md`.
- About 3,000 lines: 950 of code, 650 of data and words, 1,050 of tests, 200 of documents, 150 of drawings' code. In two pull requests: everything that is not a job of hands, with the man who knows and the groom (2,000); then the pig (1,000).
- No sea changes: a crossing with a passenger is the crossing without him, beat by beat. It raises the seed's version ("the series"), because the same number now brings somebody more.
