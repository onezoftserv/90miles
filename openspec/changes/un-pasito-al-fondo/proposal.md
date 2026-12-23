> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 4, the end). After `hay-puesto` (the first three passengers and everything they stand on), `mas-letra-chiquita` (whose current one of these is kept from) and `vecinos-de-mar` (where two of these were met). Written on 2026-12-23 against main at `0df9e821`; check the file names again before starting.

## Why

*Un pasito al fondo* is what the driver of a full Cuban bus shouts: one little step to the back, there is still room. With three passengers and one of them a run, whoever plays every evening has carried all three in a week. This brings the other three of the plan. Each asks for something nobody has asked for at sea so far: that you paddle with care, that you carry a message across a deck four steps wide, and that you leave alone what floats by.

## What Changes

- **Six passengers, and two in most of the runs that have them**: one gets off on island 3 and, on island 4, another asks. Never two on the same beach.
- **The man with the TV shows**, whom you may have met at sea in an inner tube, brings the week's television in nine bundles, stacked in the middle of the deck. The stack leans when you paddle a lot to one side, when something hits the raft and when a swell goes under it. Put it straight, or eight seconds later the news falls in; a rope holds it until the next rock. Nobody was going to ask for the news.
- **The exes** got divorced nine years ago and still live together, with a line on the floor. They take two seats, one on each side, and do not speak: you carry what they have to say across the deck, and what you say is always kinder than what you were told.
- **The inspector on his day off** has one rule: what floats by belongs to somebody. Every coconut you fish out is a ticket. He also has a briefcase that scratches.
- **They pay as the others do**, by how the trip went: coconuts, a cooler in two halves, or two mangoes and one document with antennae.
- **Solo:** each was thought out for one pair of hands. The stack leans only by your own paddle or by what you did not dodge; the message has one end beside each paddle; and what the inspector asks for is that you do nothing. **With friends** one paddles and another holds the stack, one takes the message, and any of the four can ruin it for the inspector.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `journey`: MODIFIED "Somebody wants a lift" (of `hay-puesto`: two in a run, and who is kept from which heading).
- `crossing`: ADDED "The bundles lean", "Word from one to the other", "State property"; MODIFIED "A passenger aboard", "How the trip went" and "Which job a press takes" (as `hay-puesto` left them).
- `npcs-dialogue`: MODIFIED "The passenger at the arrow", "What a passenger says", "The passenger pays" (of `hay-puesto`).
- `coop-networking`: MODIFIED "The passenger on every peer" (of `hay-puesto`).
- `libreta`: MODIFIED "The passenger in the libreta" (of `hay-puesto`).
- `art-pass`: ADDED "The other three and what they bring".
- `audio`: ADDED "The stack creaks and the briefcase scratches".

## Impact

- New: `scripts/crossing/bultos.gd` and `bultos_point.gd` (the stack), `recados.gd` (the messages), `maletin_point.gd`; three files in `resources/pasajeros/`; `resources/npcs/` and `resources/dialogue/` for the three; two sounds. The drawings are done (`docs/v2/art/un-pasito-al-fondo.md`): four heads, four outfits and a bag, nine gestures, the stack in its poses, a bundle afloat, the briefcase, the message and the line in the sand, with the three `SpriteFrames` that play them.
- Changed: `scripts/npc/pasajero_deck.gd` (a list and no longer one), `pasajero_data.gd` (three jobs more, seats, the headings each is kept from), `pasajero_keeper.gd` (two people), `scripts/crossing/crossing_pasajero.gd`, `scenes/crossing/crossing_pasajero_look.gd`, `scenes/crossing/crossing_companions_look.gd` (two seats), `scenes/ui/interact_prompt.gd` (two points whose prompt goes under the rider), `scripts/crossing/vecino_pass.gd`, `crossing_result.gd`, `crossing_jobs.gd`, `scenes/crossing/crossing_hud.gd`, `crossing_hazards.gd`, `scripts/npc/amarillo_keeper.gd`, `scripts/run/lo_que_trae.gd`, `libreta_keeper.gd`, `resources/crossing_tuning.tres`, `crossing_text.tres`, `hud_text.tres`, `tests/helpers/run_bot.gd`.
- No new item, island or creature, and no beat of any sea moves.
- Documents: `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/CONTENT_MANIFEST.md`, `docs/LORE.md`, `docs/v2/new-content.md`.
- About 2,100 lines in three pull requests, one a passenger: the courier with the second arrow (800), the exes (700), the inspector (600).
- It raises the seed's version ("the series") three times, because the same number brings somebody else each time a file is added; released together, once.
