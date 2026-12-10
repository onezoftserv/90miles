# Proposal: botella-al-mar

## Why

A crossing ends and the next island starts cold: nothing found at sea reaches forward. The study's row ("Botella al mar": a crossing points to a wreck on the next island) asks for a small thread between the two: a rare thing fished out of the water that gives the party a reason to walk the next beach, and a line of somebody else's story in the libreta.

## What Changes

- **A bottle on the sea.** Rarely (15 % of a vessel's crossings, 3 points more per ramp stage, at most one a run) the plan holds a bottle: a flotsam piece that drifts down a lane like any other and is taken the same way (a hold from the deck within reach, or a swimmer's touch). The prompt reads "[E] Agarrar la botella". It is no item: nothing goes in the inventory.
- **The note.** The rider who took it reads the paper inside in the sign-note card on their own HUD (one of the notes in data, picked by the run's seed); every rider's crossing line says "¡Una botella con un papel adentro!". When the card is put away, that rider's libreta keeps a line about it.
- **The wreck.** The next island the party reaches holds a wreck on a free stretch of sand away from the landing: a pole with a rag (drawn on every peer), a heavy find beside it (a drum) and two pick-ups (a rope, a can of food). A few seconds after landing each rider's libreta says which way it lies from where they beached (north, south, east or west).
- **Once a run.** A run that has found its bottle meets no other; the host takes it out of later plans.

## Solo

All of it is a one-player flow: one rider paddles to the bottle's lane, takes it, reads, lands and walks to the pole. The heavy find follows lo-pesao's own solo rule. Solo sends nothing. Tests run through the shell with exactly 1 player offline (`test_botella_al_mar.gd`).

## Numbers and words (provisional, all data: `game/resources/bottle_tuning.tres`)

| What | Value |
| --- | --- |
| Chance a crossing / per stage / a run | 0.15 / +0.03 / 1 |
| Wreck | `wreck_drum` (heavy), 1 rope, 1 canned food |
| Where | a free sand cell at least 8 tiles of walking from the landing, 2 clear of everything (the buried caches' rule) |
| Libreta line on the island | 8 s after landing |
| Notes | 2, Spanish and English |

## Calls made without the owner (review after playing)

1. The bottle is not an inventory item (no new icon); it floats with the broken bottle's icon until it has its own.
2. The wreck is found by the pole and the libreta's compass word, not by a map marker or a HUD pointer.
3. The study mentions a hand winch in the shallows; this change lays the wreck on the sand with a heavy find instead, using what lo-pesao already built.
4. The wreck is owed to the next island whatever it is, even after a failed crossing's rescue; an island with no free sand gets none and the debt stays for the one after.
5. The two notes are drafts for the owner's voice pass.
