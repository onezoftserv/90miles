> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 4). Fifth in the building order, after `quien-es-el-ultimo`, `vecinos-de-mar`, `y-la-balsa` and `felo-y-el-tareco`. Written on 2026-12-23 against main at `b8f71c7a`; check the file names again before starting.

## Why

Three times a run the way splits, and it is the one thing the whole party decides together. Today the arrow turns for free. The two islands ahead differ, but nobody knows yet what each has, and the sea in front of both is the same sea: the dice of a crossing never look at where it goes. So the first arrow turns once out of curiosity, and the rest stay as they were.

This puts a paper on the arrow, and beside it a man who has read it. He is one of *los amarillos*, the inspectors who stop empty State cars and fill them with whoever is waiting at the roadside, and he was sent to a sandbar with no road. He reads you the small print of each heading, and it is always true: one is much shorter and has two sharks more, another has none and takes longer, on another the cutter keeps the water swept. The island you want may be down the road you do not.

## What Changes

- **A small print on each heading**, at the forks of islands 2, 3 and 4, in one run of two: what that road costs and what it gives, dealt by the run's number, never two alike.
- **Six prints:** along the drop-off (much shorter, two extra sharks), over the shoals (no sharks, long and weedy), with the cutter (swept clean), behind the cruise ship (more to pick up, more to dodge), with the other raft (company, if they'll have you), and nothing to report, which nobody believes.
- **It is told before it is paid:** on the notice row after landing, on the paper of the arrow, when the arrow turns, and by the man; and once more as the raft leaves. Whoever never reads it is never surprised by more than a crossing can always bring.
- **El amarillo**, beside the arrow. He was there before you, and he hitched a ride. He knows by which road you came and has something to say about it.
- **It holds for the raft and for every boat.** Whoever swims has no small print: "There's only prayer."
- **It is remembered**: a line in the libreta for each road, a postcard on the last page, and Ramón's green bananas.
- **Not in the first three trips of a new player.** Where somebody has come for your raft the paper is on the arrow, and the man is not.
- **A landed fish calls off one shark** and no longer every one still to come, which only shows where there are two.
- **Solo** it is one player's choice, at once, as today. **With friends** too, for now: the last hand on the arrow decides. The show of hands is the next change (`a-mano-alzada`).

The passengers who want a lift, and the other prints of the plan, come later.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `journey`: ADDED "The small print of a heading"; MODIFIED "The arrow post".
- `crossing`: ADDED "The price of a heading", "What was read is what comes"; MODIFIED "The run's seed deals its seas", "Crossing length", "Blood in the water", "The cutter closes the coast", "The other balseros' raft", "The radio brings the cutter".
- `guardacostas-stealth`: MODIFIED "The guard sees the cliff fire" (one scenario's words).
- `npcs-dialogue`: ADDED "The man at the arrow", "Ramón knows the man in yellow".
- `endings-progression`: ADDED "The man in yellow's turn", "The man in yellow on the last page"; MODIFIED "The host's next number" (as `felo-y-el-tareco` left it).
- `libreta`: ADDED "The heading in the libreta".
- `coop-networking`: ADDED "The small print on every peer".
- `art-pass`: ADDED "The man in yellow and his paper".

## Impact

- New: `scripts/run/rumbo_deck.gd` (what the number deals), `scripts/crossing/sea_price.gd` and six files in `resources/precios/`, `scripts/crossing/price_pass.gd`, `scripts/npc/amarillo_keeper.gd`, `resources/npcs/el_amarillo.tres`, `resources/dialogue/el_amarillo_talk.tres` and `el_amarillo_libreta.tres`, `scenes/npc/looks/el_amarillo.tres`, his drawings, which are done (`docs/v2/art/el-amarillo.md`): his head, his uniform and his clipboard, his lifted hand, the paper on the post and the lantern he has at night.
- Changed: `scenes/crossing/crossing.gd` (the copy of the tuning, the pass after the cutter), `scripts/crossing/crossing_tuning.gd` (a factor and a cap at the end of `length_at`), `crossing_troll.gd`, `crossing_result.gd`, `scripts/levels/island_travel.gd` (one question, `price_of(route)`), `rumbo_post.gd`, `rumbo_keeper.gd`, `scenes/ui/rumbo_words.gd`, `scripts/data/npc_spawn_rule_data.gd` and `scripts/npc/npc_keeper.gd` (standing beside the post; a line filled in on each peer), `npc_role.gd`, `scenes/npc/npc.gd` (a figure that moves, drawn off its cell), `scripts/npc/npc_look_data.gd` (the gestures a look keeps, if no change before it has added them), `scenes/ui/interact_prompt.gd` (a height of its own for whoever needs one), `scripts/run/run_snapshot.gd`, `lo_que_trae.gd`, `quien_sigue.gd`, `resources/hud_text.tres`, `tests/hooks/pre_run.gd`, `tests/helpers/run_bot.gd`, `tests/manual/coop_full_run.gd`.
- About 3,000 lines with tests, texts and documents, in two pull requests: the small print and the sea (1,800), then the man (1,200). For scale: the forks themselves were 1,403 (#225), four people without a role 1,413 (#368).
- No island is dealt differently and no crossing's own dice move. It raises the seed's version ("the series", change `la-serie`) if that exists by then, because the same number now brings other seas after a fork.
- `y-la-balsa` deals somebody for the raft to one run of two on one of his islands. Whoever raises that share looks again at the 400 numbers the chooser may draw for a first trip.
- No new autoload, no new file in the profile, nothing new sent between machines but one word in the crossing's result.
