# Design: de-que-fue

## Context

`SurvivalMeters` records the cause of the last loss of health (`_last_harm`) and a death keeps it. `harm(amount, cause)` already takes a cause, and creatures, thirst, hunger and drowning name theirs. Three paths did not: `Crossing._cut_swimmers` passed `DeathCause.OTHER` for both hazards, and `_add_raw` (every instant or timed meter change, which is how item effects take health) wrote `OTHER` for any loss. The coconut's knock also passes `OTHER`, but it stops at a floor and never downs or kills (island-generation "Falling coconuts"), so it is left alone. Bleeding, the cae-mal statuses and the background drains never take health below their floor or never touch health, so they name nothing, as before.

## Decisions

- **Fixed ids, not item ids.** `rock`, `debris`, `rotten` and `poison` are fixed ids like `thirst`. An item id as the cause would read "Murió (pescado crudo)" for rotten fish, which is wrong. A creature id stays a valid cause for an effect, so a sting written as an item effect can still name its creature.
- **The cause lives on the effect.** `EffectData.cause` is data: a new poison names `poison` in its `.tres` with no script change. `add`, `add_over_time` and `MeterOverTime` carry it to `_add_raw`. An empty cause records `other`, so nothing that names nothing changes.
- **The check enforces it.** `ContentValidator` walks every embedded part already. Each `EffectData` that adds a negative amount to health must name a cause, and any cause must pass `DeathCause.checked`. The podrido harm lives in `food_tuning.tres`, outside the catalog, so its test checks it.
- **Labels for "Murió (…)".** The summary row reads `Murió (%s)` and the run log keeps the label: "las piedras", "palos en el agua", "comida podrida", "veneno". The crossing calls them "¡Piedra al frente!" and "¡Palos al frente!", so the words match what the player was warned about.
- **Lines of their own.** A cause without lines falls back to `other`, whose first line says nobody knows what it was, which would contradict the label. Each new cause has at least 2 lines, as the test of every fixed cause asks.

## Reference games

- DCSS, `kill-method-type.h` `kill_method_type` (`KILLED_BY_POISON`, `KILLED_BY_ROTTING`, `KILLED_BY_WATER`, `KILLED_BY_TRAP`) and `ouch.cc` `ouch(dam, death_type, source, aux)`: every damage call names its kill method, with an aux text for which trap or which poison. Borrowed: every loss of health names a cause. Rejected: the free aux text; our causes are ids with handwritten, translated lines.
- Shattered Pixel Dungeon, `Hero.die(Object cause)` and `Dungeon.fail(Object cause)`, with `Poison.onDeath()` and `RockfallTrap` passing themselves: the thing that killed is the cause and has its own death message. Borrowed: the hazard names itself, and each cause has its own words.
- Brogue CE, `Time.c` `applyInstantTileEffectsToCreature` ("Killed by" the terrain's own description), `playerFalls` and `playerTurnEnded` ("Died from poison", "Starved to death"): terrain and poison are named as killers like monsters are. Borrowed: a rock is a killer with a name.
- Don't Starve Together, wiki page "Death": the death screen names what killed the player, creatures and non-creatures alike (hunger, cold, the dark). Borrowed in our own words: no death is shown as unknown when the game knows the cause.

## Risks

- A health loss added later as code (not as an effect) could still pass no cause and read `other`; the requirement says every loss names one, and the content check covers the data path.
