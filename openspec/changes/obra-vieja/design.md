# Design: obra-vieja

## Context

`WorkFx._read_sites` keeps each build site's progress as last seen and lands ticks while it rises. A site seen for the first time only seeds, which was meant to keep a joiner from seeing old work land. On a synced client the site's copy first appears through the entity spawner (a bench site) or the level (the raft site) at progress 0; the host's real progress comes through `receive_state`, either pushed when progress moves or as the reply to `ask_for_state`. A `WorkFx` bound before that reply seeds 0 and counts the reply as a rise.

## Decisions

- **The site knows, not the view.** `BuildSite` already handles the host's state, so it keeps a local flag set on the first accepted `receive_state` and answers `holds_state()`. The host, a solo peer, an unsynced site and a site out of the tree always hold it. The flag is not synced and changes nothing in the simulation.
- **Skip, don't seed.** `_read_sites` passes over a site that does not hold the state, so the seed is the host's first state. A site already being worked when the joiner arrives starts ticking on the push after that, a twentieth of a second of work later at most.
- **Rejected: seeding the first nonzero progress.** A fresh site at 0 that a teammate starts working is a real rise from 0, and skipping it would hide the first tick of every build.
- **Rejected: a delay after binding.** A timer guesses at the round trip; the flag is exact.

## Reference games

No game mechanic changes, and nothing is borrowed from or rejected in Shattered Pixel Dungeon, Brogue CE, DCSS or Don't Starve Together.

## Risks

- PR 253 (`faena-ajena`) edits `work_fx.gd` too, in `_read_holds` and a new `_add_shown`, and changes the "Work lands visibly" requirement. This change touches only `_read_sites` and adds its own requirement, so the two merge without overlap.
