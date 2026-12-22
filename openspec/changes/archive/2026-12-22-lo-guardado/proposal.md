# Proposal

## Why

The profile (`user://perfil.cfg`: levels, points, skills, keepsakes, the album) and the settings (the player's name and the identity that lets them take their body back) were rewritten in place, the profile even in the middle of a run, each time a new creature was seen. A crash or a power cut during that write left a broken file; it read as an empty profile, and the next save wrote the empty profile over everything earned. An older build opening a newer build's profile did the same.

## What Changes

- A save is written whole beside the file and then put in its place; the file before it stays as a backup.
- A file that can't be read gives way to the backup.
- A file that can't be read, or that a newer build wrote, is set aside before anything is saved over it.
- Deleting the profile still starts afresh.

## Capabilities

### Modified Capabilities

- `core-services`: files kept between runs outlive a crash.

## Impact

`scripts/run/safe_config.gd` (new), `scripts/run/perfil.gd`, `scripts/ui/game_settings.gd`; tests in `test_lo_guardado.gd`. The files' own format and version do not change. Solo and co-op alike: each install keeps its own files.
