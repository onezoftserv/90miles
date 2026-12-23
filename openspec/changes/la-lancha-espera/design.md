# Design: la-lancha-espera

## References
Only a rule already decided is restored (`guardacostas-capture`: "While docked, the light follows a player it sees"). Nothing is borrowed from or rejected in the reference games.

## Decisions
1. **The same answer as `spot`.** Noise, smoke, flares and the light already knew a docked boat; the water rule was the one way round it.
2. **Only while the light is on nobody.** The water rule looks every tick, so with two swimmers it would call a line every tick.

## Measured
Four attentive bots: with the bug, two captives sat in the dinghy for about ten minutes, and one died of thirst there; with the fix the squad leaves when the design says. The sample is too small to say whether more runs land. The careful solo bot, which seldom swims in the guard's sight, played seeds 1 to 20 exactly the same with and without the fix (12 landed).
