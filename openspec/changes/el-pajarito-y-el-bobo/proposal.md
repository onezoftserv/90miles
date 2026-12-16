# Proposal: el-pajarito-y-el-bobo (the crossing's two harmless birds)

## Why

`docs/BESTIARY.md` lists four birds; the gull rides the final crossing and the frigatebird steals the catch, but the songbird (#37) and the booby (#38) are still only test fixtures. The `ambient` machine, the crossing creature roll and the sighting effects that they need have been built since `creature-perch-ride`, so the two can ship as data. One thing is missing: the BESTIARY's songbird "flies off at any noise", and `ambient.gd` has never listened to the noise bus.

## What changes

- Two creature files, `pajarito` and `pajaro_bobo`, with the `ambient` behavior, one CROSSING spawn rule each, +5 Ánimo once a day to each rider who sees them, a sight line, a journal note each and hand-made art (`tools/art/fixes/creatures/`, built by `creatures.py`).
- The songbird: 10% on a mid or far crossing (leaving island 3, 4 or 5) at dawn. The booby: 15% on any crossing past the coast (mid, far or final), and it leaves once the weather is a squall.
- `ambient.gd` listens to the session's noise bus when its creature has a NOISE counter that answers FLEE or REMOVE: a noise that reaches it (it lies within the noise's radius, and the radius is at least the counter's `min_noise_radius_tiles`) sends it off. The songbird has one; the booby does not.

## Out of scope

- The galleguito's production file and its beat (`balsero-lore` 9.2).
- A forecast condition that would send the booby off before the squall arrives (the BESTIARY notes it as not proposed).
- Balance numbers beyond the BESTIARY's first draft.
