> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 1). Second in the building order, after `quien-es-el-ultimo`. Written on 2026-12-22 against main plus #529, #539 and #541; check the file names again before starting.

## Why

Nobody is met on the first crossing, and on the second few people are: the sea is where a run's first ten minutes go by with rocks and driftwood. A player with 20 runs crosses it in a hurry. These are people who are not on the trip of their life. For them it is Tuesday: one is fishing, one is delivering the week's shows, one is waiting for a ferry that has only its ship missing. Each asks for one small thing, and the run remembers what they were told.

## What Changes

- **Eight neighbours**, one in every second run, on the crossing that leaves island 1 or, when there was no room there, island 2: the man fishing on a slab of foam, the courier with *el paquete* (the week's shows and films, passed from house to house on a disk), the man waiting for the ferry, the beach inspector on a pedal boat, the manatee, the swimmer whose support boat got lost, the ice seller, and an empty raft with a note.
- **They come alongside.** 15 seconds of the crossing are kept clear of rocks and driftwood for them: they come up on one side, stay beside the raft for 4 seconds and drift off. They talk in a bubble of their own.
- **You answer at the rail**, with a one-second hold on their side of the deck: give the thing, or pick one of two answers. The paddle is a little further along the same rail, so nobody gives their coconut away by rowing. The manatee asks for nothing but room.
- **Saying nothing is an answer too**: they say goodbye and nobody loses anything.
- **It is remembered:** a line in the libreta on the next island and, if there is a landing, one on the last page.
- **The run's number deals them** and nothing else does, so the daily and a clave have the same one for everybody. `quien-es-el-ultimo` gives each its turn, and keeps them out of a new player's first two trips.
- **Solo:** let go of the paddle and hold the button; the stretch is clear, so nothing hits you meanwhile. (A fishing line you left out at the stern may still get a bite.) **With friends**, somebody has to be the one who gives up the food, and the first answer is the raft's.

Two more of the plan's ten, the two in the rowboat and the bottle that answers, need somebody or something to turn up on a later beach. They are `vecinos-que-vuelven`, the next change.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crossing`: ADDED "Neighbours at sea", "A stretch kept for the neighbour", "Answering a neighbour", "What each neighbour asks and gives", "The manatee's lane"; MODIFIED "Which job a press takes" (a neighbour's answer stands with the paddle).
- `coop-networking`: ADDED "The neighbour on every peer".
- `endings-progression`: ADDED "A neighbour's turn", "The neighbour in the ending"; MODIFIED "The host's next number" (of `quien-es-el-ultimo`: a new player's first two trips have no neighbour).
- `libreta`: ADDED "The neighbour in the libreta".
- `art-pass`: ADDED "The neighbours' looks".

## Impact

- New: `scripts/crossing/vecino_tuning.gd`, `vecino_deck.gd`, `vecino_pass.gd`, `crossing_vecino.gd`, `vecino_point.gd`, `scenes/crossing/crossing_vecino_look.gd`, `resources/vecinos/` (one file a neighbour, and the pass's numbers), `resources/dialogue/vecinos.tres`, `resources/npcs/vecinos.tres` (only for its ending lines), one sheet with ten drawings, done already (`docs/v2/art/vecinos-de-mar.md`).
- Changed: `scripts/crossing/crossing_beat.gd` (a kind of its own, last), `scenes/crossing/crossing.gd`, `scripts/crossing/crossing_result.gd` and `scripts/run/run_snapshot.gd` (who was met, for the libreta), `scenes/ui/interact_prompt.gd` (a point may say itself what is missing, and aboard that line goes under the hull, where the prompt stands), `scenes/ui/speech_bubble.gd` and `scenes/net/coop_session.gd` (a bubble may be laid wider with the large letters and keep off a place), `scenes/ui/run_hud.gd` and `scenes/crossing/crossing_hud.gd` (the riders' complaints wait while a neighbour is there), `scripts/run/libreta_keeper.gd`, `scripts/run/lo_que_trae.gd`, `quien_sigue.gd` and `recuerdos_keeper.gd`, `resources/hud_text.tres`, `tests/helpers/run_bot.gd` (it makes way for the manatee), `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/ISLANDS.md`.
- `CrossingPlan.roll`, `EncounterTuning` and the flotsam table are not touched, so no other beat of any sea changes but in the 15 seconds. The stern line's bites and the scenery of a crossing with a neighbour are dealt again, because they are dealt from the plan.
- About 1,900 lines: 620 of code, 480 of data (half of it the 170 texts of `lines.md`), 550 of tests, 250 of documents.
- Raises the seed's version ("the series", `docs/v2/daily-seeds-challenges.md`) if that exists by then.
