> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 3). Tenth in the building order, first of three pull requests, the other two in `el-frio-y-el-merengue`. After `felo-y-el-tareco`, `el-amarillo` and `y-la-balsa`. Written on 2026-12-23 against main at `0582f1f8`; check the file names again before starting.

## Why

Whoever takes Felo's barber's chair has one offer for it in the whole run: Ramón's, who pays worse than anybody and says so. So there is nothing to decide after island 1. The chair rides until the sea takes it or the run ends.

This puts people on the way who want it. Somebody ordered it from Felo before he closed, and Felo says who: that person pays best and stands on one road and not on the other, so the arrow has one more reason. Anybody else who lives by swapping would take it too, for less. And to be paid you have to drag it to where they stand, from the raft, on foot.

## What Changes

- **Somebody ordered it.** El Loco, Mirta, Tito, Caridad or the tourist, by the run's number, on island 3, 4 or 5. Felo names them in his first talk, and says that whoever orders pays best.
- **The page says so again** when it matters: on the island before, after the fork's line, with the thing on the beach. "Mirta 'tá en el cayo del arrecife, esperando el sillón de barbero, y paga bien."
- **You take it to them.** Three tiles from where they stand and out of everybody's hands, the talk ends with an offer: yes, or "Ni loco". Short of that, they say what is missing. Ramón is still the one who takes it where it lies.
- **Whoever ordered it pays about double Ramón's price; the other four would take it too, for a little more than his; the other balseros (`otros_balseros`) as well.** Each pays what they have, and says it before you say yes.
- **El Chino, Tomás and Garrido have a word to say about it,** and want none of it.
- **It is remembered:** the libreta there and then, and the last page in every ending, whether you landed or not.
- **Solo:** one player drags it at between a third and half of the speed, by the thing, so from the raft to the buyer it is a real walk, usually between 10 and 50 seconds; the norte's clock stands still while they do. **With friends:** two carry it at walking speed, and hot food is for everybody standing there.

The fridge, the cake and the thing in the last picture are the next change, `el-frio-y-el-merengue`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: ADDED "Somebody ordered it", "Whoever would take it", "What the rest say of the big thing"; MODIFIED "Felo and his business" (one more line in his first talk).
- `journey`: ADDED "The road to whoever ordered it".
- `endings-progression`: ADDED "The big thing, sold".
- `libreta`: ADDED "Who kept the big thing".
- `content-data`: ADDED "Felo's thing nearby", "Who would take the big thing".

## Impact

- New: `scripts/npc/tareco_buyer_deck.gd` (who ordered it, from the number), `scripts/npc/tareco_buyer_data.gd` and seven rows in `resources/tareco_buyers/` (Ramón's comes out of the code of `felo-y-el-tareco`).
- Changed: `scripts/npc/tareco_buyers.gd` (from one row for Ramón to seven, with a reach), `felo_keeper.gd` (the line), `scenes/ui/rumbo_words.gd` (the page), `scripts/interaction/heavy_load.gd` (its press yields to somebody with an offer), `scripts/npc/leccion_role.gd` (the lesson waits for an offer), `scripts/ai/creature_spawner.gd` (when the stay grows), `scripts/run/run_snapshot.gd`, `scripts/data/condition_data.gd` and `scripts/crafting/condition_check.gd` (one condition: Felo's thing lies on this island), the talks and the `.tres` of the seven people and of the three who only speak, `resources/run_save_tuning.tres`, `hud_text.tres`, `tests/manual/coop_full_run.gd`, `tests/helpers/run_bot.gd`.
- About 2,000 lines with tests, texts and documents, in one pull request. For scale: Ramón's son's photo was 1,748 (#229), and the companions who ask before joining 972 (#463).
- Nobody and nothing is dealt differently: the buyers are people who already stand there. It raises the seed's version ("the series", change `la-serie`) if that exists by then, because the same number now says one thing more.
- No new drawing, no new autoload, no new field in the profile.
