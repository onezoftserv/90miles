> v2. The seventh of the ten changes of the challenges (`docs/v2/README.md` has the order). After `las-medidas`, which it is a file of. Written on 2026-12-23 against main at `7106203d`; check the file names again before starting.

## Why

Everything a Cuban drives had an owner before, and comes with something wrong that one learns to live with. This raft comes with a hole. It is not a new hole each time: it is the hole, always in the same place, and by the third crossing one knows it by its first name.

A hole that opens by the clock was tried first and is a chore: every ten seconds the same two seconds of plugging, and it sank the careful bot in six runs of ten. So this one answers to what happens at sea. Plugged, it stays plugged until something hits the raft, and then the plug pops out. Going round the rock is worth more than it was, and somebody has to be near the hole when the swell lands. A rag pushed in ashore buys the first hit.

## What Changes

- **The raft leaves with a hole**, in a place of its own, and it lets in water twice as fast as an ordinary leak. Two seconds of holding plug it, as any leak. It is in two white boards somebody nailed on before, and its plug is a corn cob on a cord.
- **Every hit knocks the plug out:** a rock, driftwood, a shark, a whale that dives, a swell that lands, a squall. Never two holes of this kind at once; what an ordinary piece of debris opens is besides.
- **A rag ashore:** one rag and three seconds at the raft, by anybody. The hole stays shut, and the first hit takes the rag and not the plug. The mechanic's caulking counts as one.
- **Now and then there is a fish in it.** Whoever plugs it keeps it. Call it rent.
- **Only rafts.** A boat, a car, a board or a turtle has no hole, and whoever finds one leaves it behind for that crossing. Every raft of the run has it.
- **Solo:** the same hands paddle, watch and plug. With friends it is the first job aboard, and it goes round: whoever plugged it last takes twice as long the next time.

## Capabilities

### Modified Capabilities

- `medidas`: ADDED "Balsa de segunda mano", "A rag in the hole".

## Impact

- New: `game/resources/medidas/balsa.tres`, `game/resources/hueco_tuning.tres` and its class, `game/resources/recipes/raft_trapo.tres`, one sheet, `assets/art/fx/hueco_balsa.png` (the hole open, plugged and with a rag, its water, and the plug, the rag and the fish that leave it), drawn already: `docs/v2/art/balsa-de-segunda-mano.md`; and the look that shows it, `scenes/art/hueco_look.gd`.
- Changed: `scripts/crossing/crossing_leaks.gd` (a leak with a place and a pace of its own), `scenes/crossing/crossing.gd` and `scripts/crossing/crossing_swell.gd` (what counts as a hit), `scripts/crossing/crossing_snapshot.gd`, `scripts/audio/sea_sounds.gd`, `scenes/crossing/crossing_hits.gd` and `scripts/npc/sea_talk_keeper.gd` (they read a leak), `scenes/structures/raft.gd`, `scripts/data/recipe_data.gd` and `scripts/crafting/crafter.gd` (the rag and its job), `scripts/routes/island_routes.gd`, `scenes/shell/game_shell.gd`, `scripts/crossing/crossing_result.gd`, `scripts/levels/island_travel.gd` and `scenes/levels/sandbar_island.gd` (the rag goes to sea and back), `scripts/run/run_save_keeper.gd` and `scripts/run/run_save.gd` (it copies what the island had key by key), `scenes/crossing/crossing_hud.gd` (the leak's line is not for the hole, which has its own), `scenes/art/raft_fittings_look.gd`, `scenes/crossing/crossing_hazards.gd`, `scenes/crossing/crossing_tow_look.gd` and `scenes/crossing/crossing_wreck.gd` (the hole on the deck, its own water, in tow and going down), `scenes/ui/interact_prompt.gd` (its words go under the raft), `resources/hud_text.tres`, `tests/helpers/run_bot.gd`.
- A run without this medida changes in nothing.
- Documents: `docs/GAME_DESIGN.md` §8 and §14, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`.
- About 880 lines: 360 of code (100 of them the look), 370 of tests, 150 of texts, data and documents. One pull request.
