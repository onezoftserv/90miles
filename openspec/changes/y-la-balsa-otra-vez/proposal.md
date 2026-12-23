> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 2, second half). After both pull requests of `y-la-balsa`, whose keeper, doors, marks and umbrella it uses, and after `se-vende-balsa`. Written on 2026-12-23 against main at `014ad954`; check the file names again before starting.

## Why

`y-la-balsa` puts two people beside your raft: a clerk who holds it and a man who sells it. By the twentieth run a careful player has met each of them four times. The plan has three cards more, and they are the ones where nobody means any harm: two people who only wanted to fish a little, a bird who found a flat place for her egg, and a sea that put the raft where the sea does not go. None of the three asks for papers or money. They ask for a shout, a nest, or a hand.

## What Changes

- **Lent.** You land and the raft is not on the sand: two people are out there on it with a rod. They left you their umbrella as a deposit. Shout, and they come at once and scrape the hull on the sand; swim out, sit with them until something bites, and they bring you back with a fish; wait five hours and they pay you rent, in fish.
- **With a tenant.** A booby is sitting on an egg in the middle of the deck, and she will not get off. She began a nest close by and gave up, because three gulls laugh at her. Finish her nest, have words with the three gulls, or wait until she gets tired of the view.
- **High and dry.** The raft lies up to eight steps inland, in the bushes or on the rocks. Two pieces of driftwood under it and it rolls; two people push it without them, and leave some of it on the way; and somebody always comes by.
- **As always, you may leave some other way**, and the raft stays with whoever has it, to be found for sale on the next island.
- **It happens as you land, when your back is still turned**: from the landing the raft is out of sight on nine islands of ten. Nobody has to walk away for it, and nobody escapes it by standing guard.
- **More runs have something for the raft: two of three, where it was one of two**, now that there are five things and not two.
- **Solo:** the loan and the tenant each have two doors that one player opens alone and the bushes one (two pieces of driftwood), besides waiting and besides another way off. **With friends** the nest, the gulls and the pushing go faster, and the pushing needs no wood.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `escape-routes`: MODIFIED "Somebody has your raft", "A held raft", "Waiting him out" (of `y-la-balsa`); ADDED "The raft lent out to fish", "The raft with a tenant", "The raft up in the bushes".
- `creatures-ai`: ADDED "The booby and the three gulls".
- `coop-networking`: ADDED "The three cards on every peer".
- `endings-progression`: MODIFIED "The raft's turn" (of `y-la-balsa`).
- `ui-shell`: MODIFIED "The goal row while somebody has the raft" (of `y-la-balsa`).
- `npcs-dialogue`: MODIFIED "Ramón heard about the raft" (of `y-la-balsa`), "The man with the sign" (of `se-vende-balsa`); ADDED "The two who fish and the man who looks for his dog".
- `art-pass`: ADDED "The raft out there, the nest and the rollers".

The libreta's line, the last page's, the wait lying down, what a kept run does and the raft left behind are rules of `y-la-balsa` that already speak of any card.

## Impact

- New: `scripts/world/prestada.gd`, `inquilino.gd`, `en_seco.gd` (a card each, on `RaftHolder`), `scenes/world/raft_afloat_view.gd`, `scenes/world/nest_place.gd`, `scripts/world/raft_push.gd` (the ropes' way of counting hands), `resources/creatures/boba.tres`, `resources/npcs/la_boba.tres`, `los_de_la_pesca.tres` and `el_que_busca_al_perro.tres` (names, voices and ending roles, no spawn rule); the booby on her egg, asleep, honking and flying with it, her nest in four steps and a gull laughing (three sheets, drawn already: `docs/v2/art/boba.md`), the rod with its line, the bait, two rollers and the trail (four sheets, a gesture, and the look of the man who looks for his dog with its two parts, drawn already: `docs/v2/art/y-la-balsa-otra-vez.md`); one sound of wood rolling.
- Changed: the looks of the five other balseros (`gestures`), `tools/art/structure_sheets.json`, `terrain_tiles.json`, `companions.json` and `gestures.txt` (what the page adds), `scripts/world/raft_deck.gd` (an order and not one name), `raft_holder.gd`, `scenes/structures/raft.gd` (`lent`, and a place that is not its site's), `scripts/art/raft_bed.gd` and `scenes/art/raft_fittings_look.gd` (the side and the drop of its site while it is dry), `scripts/ai/swoop_steal.gd` (a note that it was told), `scenes/player/player.gd` (seated on the raft, carried by the push), `resources/run_save_tuning.tres` (the doors' marks), `scripts/ai/creature_world.gd`, `scripts/routes/island_routes.gd` (refusals), `scenes/ui/interact_prompt.gd`, `site_arrow.gd`, `scripts/ui/objective.gd`, `scripts/light/light_keeper.gd`, `resources/raft_holder_tuning.tres`, `hud_text.tres`, `resources/dialogue/balsa.tres` and `ramon_talk.tres`, `en_venta.gd` (three calls), `tests/helpers/run_bot.gd`.
- Documents: `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/BESTIARY.md`, `docs/CONTENT_MANIFEST.md`, `docs/v2/new-content.md`.
- About 3,400 lines: 1,250 of code, 450 of data and words, 1,250 of tests, 450 of documents. Three pull requests, one a card: the tenant with what the three share (1,250), the loan (1,050), the bushes (1,100).
- The seed's version ("the series") is raised: the same number now deals another card in some runs.
