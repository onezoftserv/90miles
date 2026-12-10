# Proposal: empapao

## Why

A swim and a squall end the moment the player leaves the water or the rain stops; nothing carries over. The DST study lists "Empapao" (wave 3, after the squall pressure, which is in main): being wet should stay with the player for a while, as a small good thing (the sun bites less) and a small bad thing (a fire is slower to light), so that "where do I dry off" becomes a choice between the noon sun, which is also the hour of Calor, and a fire, which is also what a patrol sees.

## What Changes

- **"Mojao", a synced status.** `DataEnums.Status.SOAKED` (appended). The host keeps a wetness from 0 to 100 on each player's `SurvivalMeters`: in the water (swimming, diving, wading; not a rider on a deck) it fills in 2 s, under a squall's rain with nothing overhead in 10 s. While it is above 0 the status is on. The status bit and the wetness are synced like the other meters.
- **Calor rises slower.** While soaked, a rise in Calor is 60% of itself. A fall is unchanged.
- **Wet hands.** While soaked, lighting a fire (the recipes `fire` and `small_fire`) takes 1.5 times as long, by friction or with a lighter. The HUD ring and the host's hold read the same synced status.
- **Drying.** Out of the water and the open rain a player dries at 1 a second: ×2.5 in direct sun during the midday hours, ×1.5 in direct sun at other hours, ×0.5 at night; within 3 tiles of a lit fire 4 a second more. A roof, a tarp or a canopy keeps the rain off.
- **Seen.** The meters window shows a "Mojao" row (a drop, the word, a bar that is the wetness) while soaked; a soaked figure out of the water has two small drips beside the shoulders, on every peer; drying shows the ordinary "Sin ropa mojá" float.

## Solo

Every rule is one player's own state. One offline player wades in, is soaked, sees the row and the drips, lights a fogatica slower, and dries in the noon sun or by their own fire. `test_empapao.gd` runs with exactly 1 player, offline.

## Numbers (provisional, all in `game/resources/soak_tuning.tres`)

| What | Value |
| --- | --- |
| Most wetness | 100 |
| In the water | +50 /s |
| Open rain | +10 /s |
| Drying | 1 /s; noon sun ×2.5, other sun ×1.5, night ×0.5 |
| By a lit fire (3 tiles) | +4 /s |
| Calor rise while soaked | ×0.6 |
| Lighting `fire`, `small_fire` while soaked | ×1.5 |

Fully soaked, a player is dry in 40 s at noon in the sun, 100 s in shade, 200 s at night alone, about 22 s at night by a fire.

## Calls made without the owner (review after playing)

1. A status with a level, not a seventh meter bar: it has no row until it applies.
2. Slower, never blocked: a soaked player can always still light a fire.
3. The lighter is slowed too (1 s to 1.5 s): wet hands, not wet tinder. Soaking carried tinder is not built.
4. No Ánimo cost for being wet and no slipping tools: our players are wet most of the time.
5. A rider on a raft's deck is not soaked by the sea under it; a squall at sea soaks a rider with no toldo.
6. The run bot is untouched and its pinned seed still has to win (see tasks.md).
