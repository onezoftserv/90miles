> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 3). Tenth in the building order, after `quien-da-mas` and `donde-caimos`. Written on 2026-12-23 against main at `0582f1f8`; check the file names again before starting.

## Why

Felo has eight businesses in the plan and six in the game. The two that were left out are the two that do something on land: one is what every gull goes for, and the other is paid for on every beach. And what you land with has its line on the last page and is not in the picture above it, so whoever crossed ninety miles with a toilet has nothing to show for it.

## What Changes

- **The Russian fridge.** It cools nothing. In a squall at sea it fills with rain, two cups for each rider, the first thing it has ever had inside but a sock. It weighs like Russia: one player drags it slower than anything else, two of them carry it at a walk that is not the usual one, and every landing with it aboard loosens the raft more, though never past what a launch asks.
- **The plaster cake.** Three tiers. While a gull has it in sight, it goes for the cake and never for your food: beside Felo from the first minute, and wherever it lies after that. On the last crossing the galleguito bites it and not your lunch. Every squall at sea takes a tier off, and with none left it fools nobody.
- **What you land with is in the picture**, any of the eight: on the sand behind the party, by the pier with the chairs, in line at the pay phone.
- **Solo:** the gulls of island 1 take two or three of a lone player's first coconuts; while they have the cake in sight they take none. On the crescent that is from the first minute; on the twin bars, only once it is over by the raft. **With friends:** the same gulls for everybody, two cups of rain each.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: MODIFIED "Felo and his business" (as `quien-da-mas` left it: eight of them).
- `player-movement`: MODIFIED "Felo's thing ashore" (two more, and what two people carry).
- `creatures-ai`: ADDED "A cake no gull can resist".
- `crossing`: ADDED "The fridge fills in a squall", "What a fridge does to a landing", "The cake goes tier by tier".
- `endings-progression`: MODIFIED "The big thing on the last page" (two more, and beside its picture), "The ending's picture" (as `donde-caimos` left it).
- `libreta`: MODIFIED "The big thing in the libreta" (a fridge that filled).
- `coop-networking`: MODIFIED "The big thing on every peer" (three moments more).
- `art-pass`: MODIFIED "Felo, his sign and his things".

## Impact

- Changed: `resources/heavy_loads.tres` (two rows of weight 0), `scripts/interaction/tareco_row.gd` and `heavy_row.gd` (one field: how fast two carry it), `heavy_loads.gd`, `scripts/crossing/crossing_tareco.gd` and `crossing_tuning.gd`, `scenes/crossing/crossing.gd` (`_squall`), `scripts/levels/island_travel.gd` (`arrival_integrity`), `scripts/ai/swoop_steal.gd` and `perch_ride.gd`, `scenes/ui/perch_watch.gd`, `scenes/ui/rumbo_words.gd` (a page before the fork's), `scripts/npc/felo_deck.gd` and `felo_keeper.gd`, the drawn birds at sea (`scenes/creatures/wildlife_view.gd` and `wildlife_critter.gd`), `resources/run_save_tuning.tres`, `scripts/art/ending_art_data.gd` and four files of `assets/art/endings/`, `scenes/shell/ending_picture.gd`, `tests/manual/capture_finales.gd`, `resources/npcs/felo.tres`, `felo_talk.tres`, `felo_libreta.tres`. For the drawings, which are done (`docs/v2/art/el-frio-y-el-merengue.md`): Felo's four sheets with their new cells at the end (six of the two things, two ropes, five pairs at sea, two signs) and their rows of `structure_sheets.json`, `sign_looks`, `scenes/art/tareco_look.gd` (which cell shows, and the heights of the prompt and of "¡Sin amarrar!" by it), `scenes/creatures/creature_look.gd` (the galleguito's picture goes to the cake and back) and `scenes/ui/speech_bubble.gd` (words over a head with a gull on it).
- About 1,650 lines with tests, texts and documents, in two pull requests: the picture (about 280, it needs only the flag and can go first), and the two things (about 1,370).
- Two numbers in eight of Felo's bring another business; who is met, where and what else is dealt does not move. It raises the seed's version ("the series", change `la-serie`) if that exists by then.
- No new autoload, no new field in the profile, no drawing left to make.
