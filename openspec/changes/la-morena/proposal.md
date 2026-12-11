# Proposal: la-morena

## Why

The reef islands (3 to 6) have one sea creature, the reef shark, and the adversarial review counts 11 of 40 bestiary creatures built. `BESTIARY.md` designed the moray eel long ago as `hidden → strike → retreat`, but no brain existed for `HIDDEN_AMBUSH`. Don't Starve Together's tentacle is the same idea and one of its best-remembered hazards: a spot you learn to read and walk around, or fight on your terms. With `la-pelea` a player can now jab it first.

## What Changes

- **A new brain, `HiddenAmbush`** (`scripts/ai/hidden_ambush.gd`), for any creature with `behavior = HIDDEN_AMBUSH`. It waits HIDDEN in its hole. A player who is not creeping (crouched or crawling) and comes within its attack range makes it RISE over the data's `windup_s` (the drawn tell). If the player is still in reach, it bites once: damage and bleeding, through the world's existing `strike`. Then it SINKs for `retreat_time_s`. It never leaves its hole.
- **Struck in its hole** (`la-pelea`), it rises at once at whoever struck it. A sneak spear jab from two tiles (36) kills it unseen. A bare-hand slap (9) only wakes it.
- **The moray** (`creatures/morena.tres`): 20 health, a 15 bite with bleeding, a 0.7 s tell, 1.25 tiles of reach, 20 s in its hole after a bite, one raw fish when killed. Two or three on every reef island (one more from stage 4), in the shallows, reef flat or coral.
- **Drawn on every peer** from simple shapes (`CreatureMood`, `drawn_shape = &"morena"`): bubbles rise over its hole all the time, and its spotted head comes out as it rises and while it sinks. The generic windup tell (`creature-tells`) shows too.

## Solo

A lone player reads the bubbles, creeps past or goes around, or jabs first. Tests with exactly 1 player, offline: `test_la_morena.gd` (rules) and `test_la_morena_solo.gd` (morays on reef island 3 of run seed 1). State and windup reach clients through the creature's existing synchronizer.

## Calls made without the owner

1. The generated reefs have no reef-flat or coral cells today (island 3, seed 1: deep, shallows, beach, rock, scrub), so morays live in the shallows, where players wade. The reef-flat and coral cells stay in the rule for when the generator lays them.
2. No low-tide rule and no Navigation-only bubbles (BESTIARY's first draft). Everyone sees the bubbles: a hazard you cannot read is not engaging.
3. Creeping (crouch) past is the soft counter, like the hutía's. Diving past does not count: you are in its water.
4. No pulling of lobster traps triggers it yet (no lobster traps on the reef yet).
