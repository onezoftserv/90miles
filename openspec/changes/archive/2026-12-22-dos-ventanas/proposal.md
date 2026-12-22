# Proposal

## Why

Two copies of the game open on one computer (the owner's way to try co-op on a laptop, or a player with two runs going) share the profile and the settings. Each read them once and saved its whole copy, so the last one to save wiped what the other had earned.

## What Changes

- A save first looks at the file: when another copy saved it since, what each side changed is put together. Ids add up, counts add up, and an option goes to whoever changed it.
- One run played in both windows, host and client, counts once.
- Points spent in one window are gone from the other when it spends.
- The copies take turns to read and save.

## Capabilities

### Modified Capabilities

- `core-services`: files kept between runs can be shared by two copies of the game.

## Impact

`scripts/run/perfil_merge.gd` (new), `perfil.gd`, `safe_config.gd`, `puntos.gd`, `libreta_keeper.gd`, `game_settings.gd`, `recuerdos_screen.gd`. The profile gains the last run's seed, and so does each logged run. Files of older builds read as before. A save takes about a millisecond.
