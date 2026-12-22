## Why

v2 brings logros, and gives a v1 player the ones they already earned (`docs/v2/steam.md`). Five of them ask for things the game sees and does not keep: how a landing was lived, which favours were finished, which scenes were lived, whether El Tigre was driven off and spared. A run played before they are counted can never be counted afterwards, so the counting has to be in v1.

## What Changes

- At a run's end each install adds to its lifetime counts, once a run each: a landing its player lived through; one with nobody of the party ever taken by the coast guard; one with no animal killed or caught for its meat; every favour finished; every feat (a boss killed or driven off, a pack broken); every choice taken in a set piece; and a night of dominoes played until dawn.
- The host marks four things in the run's flags for it: that somebody was caught, that an animal was killed or caught for its meat, each feat, and the whole night at the dominoes. Flags already reach every player and whoever joins later. The first two stay done when an island is begun again from a kept run.
- Nothing on screen changes, and nothing reads the counts yet.
- **Solo:** the same, with one player. The dominoes night already seats a companion.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `endings-progression`: ADDED "What a run leaves counted".

## Impact

`game/scripts/run/lifetime_counts.gd` (new), `run_record.gd` (four names), one call in `recuerdos_keeper.gd`, two flags in `run_save_tuning.tres`, and a line where each thing happens: `coop_session.gd`, `capture_scene.gd`, `domino_night.gd`, `creature.gd`, `passive_flee.gd`, `nest.gd` and `trap_keeper.gd`. The profile's file keeps its version: counts are a list it already has. No message changes.
