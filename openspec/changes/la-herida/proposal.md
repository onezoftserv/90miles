# Proposal: la-herida

## Why

The owner's list of unbuilt v1 pieces (2026-12-13) names player weapons. TASKS' `player-weapons` asks for an attack that reads `weapon_class`, `weapon_damage`, `weapon_reach_tiles` and `hit_effects` and fires the creatures' `WEAPON_HIT` counters. `la-pelea` built the swing (class, damage, reach, wear, sneak hits) and `el-hocico` the `WEAPON_HIT` counter of the one creature that has one (the reef shark's spear). What is left is `hit_effects`: the broken bottle, "the desperate weapon", carries 10 s of bleeding that nothing runs, so today it is a worse knife.

## What Changes

- A weapon's hit effects land on the creature it struck and that lived: each `APPLY_STATUS` whose status bleeds a creature (`PeleaTuning.creature_drain_per_s`: BLEEDING 1 health a second) cuts it for the effect's time. The broken bottle's 8 damage and 10 s cut are 18 in all, against the machete's 20 and the spear's 12, paid out slowly.
- A cut does not add up: a new one keeps the longer time and the stronger rate.
- Bleeding runs whatever the creature does (asleep, tangled, fleeing, a boss), and it can kill: a death by bleeding is a kill like any other (loot, the run's count, the puff, a feat). The bleeding itself never turns the creature on anyone.
- Every peer sees a bleeding creature drip (a synced `bleeding` bit; red drops under it; drawing only).

## Capabilities

### Modified Capabilities
- `creatures-ai`: ADDED "A cut bleeds", "Bleeding drains and kills like a blow", "Every peer sees the drip".

## Solo

Nothing needs a teammate. `test_la_herida.gd` and `test_la_herida_solo.gd` have exactly one player, offline.

## Calls made without the owner

1. 1 health a second for a creature's bleeding (a player's is 0.1, BLEEDING's own rule since `bleeding-and-sabila`): the bottle's 10 s is then worth 10 damage, so it nearly matches the machete over time and two bottle hits kill the moray (20). A player's 0.1 a second would make the cut worth 1, which is nothing.
2. No stacking (SPD keeps the larger bleed, Brogue stacks poison): five bottle hits stacked would bleed 5 a second and make the 5-use bottle the best weapon in the game.
3. Bleeding can kill and that death is a kill: a cut moray that swims off and dies drops its loot where it dies.
4. Hit effects of any other kind (a meter, a status no creature bleeds from) do nothing on a creature: they are a player's.
5. A generic `WEAPON_HIT` reader waits for the creatures that bring more counters (content-batch-1's bull shark and hammerhead): the reef shark's is read by its brain since `el-hocico`, and no other creature has one. The TASKS line is closed by `la-pelea`, `el-hocico` and this change.
