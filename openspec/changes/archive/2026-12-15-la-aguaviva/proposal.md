# Proposal: la-aguaviva

## Why

The reef shallows are where every player wades, and only the moray makes them dangerous, from a fixed hole. Don't Starve Together's water has hazards that move by themselves (its jellyfish drift and sting whoever touches them), so a safe path is never the same twice. BESTIARY already describes the Portuguese man o' war (*agua mala*) with a `drift_trap` behaviour that has no brain yet.

## What Changes

- **El agua mala** (`creatures/aguaviva.tres`): a blue float with a pink crest and trailing threads, drawn from shapes. 2 health, 8 damage, 0.6 tiles of touch, 6 s rest, 6 tiles of leash. Spawns 1-2 per reef island in the shallows, more from stage 3.
- **Its brain, `DriftTrap`** (`Behavior.DRIFT_TRAP`): drifts through water only at 0.35 tiles/s with a slow wandering heading, turns back off the shore and towards home beyond its leash. A player in the water (wading or swimming) who touches it is stung, then it rests. Struck, it is pushed away fast for 2 s; a bare-handed strike also stings the striker. It never chases.
- **The sting** (`CreatureWorld.sting`): damage and the STUNG status, which now lasts `stung_s` (30 s) and drains thirst `stung_thirst_factor` (×1.5) faster (`survival_tuning.tres`).
- **"Picao"** on the meters panel while stung (a status row like "Sangrando" and "Mojao").
- A sight line, an apunte (its perk marks it while it drifts), and the BESTIARY entry updated to what is built.

## Solo

Everything is one player's. `test_la_aguaviva.gd` and `test_la_aguaviva_solo.gd` run with exactly one player, offline.

## Calls made without the owner

1. No paralysis: there is no rule that stops a player's strokes, and one that leaves a swimmer helpless near a shark needs its own change and a hand test. The sting is damage plus a thirst burn instead.
2. 8 damage, not 10: it is everywhere in the shallows and cannot be avoided by crouching.
3. No wind or tide yet: the weather has no wind direction; it wanders instead.
4. The "Picao" row has no time bar: the sting's time is the host's alone (not synced), so the bar stays full while it burns.
5. A bare hand is stung (DST's jellyfish hurts the hand that grabs it): the fight now has a reason to carry a tool.
