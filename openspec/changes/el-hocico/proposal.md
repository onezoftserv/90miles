# Proposal: el-hocico

## Why

la-pelea gave players a swing, but a swimmer facing a reef shark still has only one answer: get out of the water. BESTIARY has always said "spear hits in the nose cause a 15 s retreat", and the creature data has a `WEAPON_HIT` counter trigger that nothing reads. Don't Starve Together lets a player who reads a tell punish it; the tiger already works that way, and its smaller cousin should too.

## What Changes

- `PatrolCircleStrike.on_struck`: a hit while its fin is up (`windup` above 0) with a weapon named by one of its `WEAPON_HIT → FLEE` counters sends it away (LEAVE) for the counter's `duration_s`, and it ignores the striker that long. Any other hit is the base rule.
- `reef_shark.tres` gets that counter: the spear, 15 s.
- The first reader of `WEAPON_HIT` counters, so later creatures can name their own weapons in data.

## Solo

One player can do it: `test_el_hocico.gd` has exactly one player.

## Calls made without the owner

1. Spear only, as BESTIARY says: it gives the spear a reason over the knife in the water.
2. Only during the tell: a hit before the fin rises does not count, so it is a read, not a button.
3. No Combat skill gate: la-práctica's Combat skill has no award yet.
