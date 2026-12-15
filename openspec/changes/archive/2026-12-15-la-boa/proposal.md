# Proposal: la-boa

## Why

`docs/BESTIARY.md` row 30 lists the boa (majá de Santa María): "Lighthouse garden, hardwood hammock; `hidden_ambush` in trees; constrict: 10 dmg/s grab for 5 s; teammates hit twice to free; the grabbed player mashes to escape, 50% per second rolled before the damage, solo too." `GrabData` has been data since the creature schema, but no brain reads it: nothing in the game holds a player.

## What changes

- `HiddenAmbush` reads `CreatureData.grab`: a creature with one, on a landed bite, enters a new state HOLD instead of sinking. The held player is `pinned` (cannot move; the crossing's tie-down flag). Each whole second it first rolls `solo_escape_chance_per_s` if the held player pressed interact since the last roll (the mash), then squeezes for `damage_per_s`. `release_hits` blows from anyone else within `release_window_s` free them. It lets go after `max_duration_s`, or when the player dies or leaves; then it sinks for its retreat time.
- New creature `boa` (`resources/creatures/boa.tres`): one, in SCRUB beside the `old_garden` POI of the `lighthouse_caridad` chain. 10 a second for 5 s, 2 hits in 4 s free, 50% a second to mash free. Creeping past (crouched) is let be, as with the moray.
- Art: the moray's frames recoloured (leaves stirring for the hidden frames, a tan blotched head), plus a `hold` animation; a field note.

## Capabilities

### Modified
- `creatures-ai`: "Grab and rescue" (first reader) and "The boa".

## Impact

`HiddenAmbush` (HOLD, `held()`, `roll` hook, counters); one creature `.tres`, its art and note. No new sync: the creature's state replicates as before; `pinned` is host state the movement already reads.
