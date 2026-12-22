# Proposal

## Why

`lo-guardado` made saves survive a crash of the game. Breaking the files on purpose showed three ways to lose progress still:

- **A file cut short read as whole.** Godot's ConfigFile takes a file that ends at almost any line as complete. In a sample profile, 685 of 863 places to cut it gave a profile that loaded without complaint and lacked its last sections (the points, the endings), and the next save made the loss final.
- **A full disk counted as a good save.** `ConfigFile.save` answers OK with nothing written, and that empty or short file took the good one's place.
- **A power cut could take the file and its backup together.** Both were written in the same second, and Godot can't make the system write to the disk now.

An older build also dropped, at its first save, any section a newer one had added, and nobody was told when a save failed.

## What Changes

- A saved file carries a mark at its start and its end, and one without its end is not read.
- What is written is read back before it takes the file's place; a save that can't be written changes nothing, and the run's summary says so.
- The file before is moved, not copied, and the one the launch found is kept apart until the next launch.
- With the file broken, the newest whole copy is read.
- What a newer build wrote and this one does not know is saved back as it was.

## Capabilities

### Modified Capabilities

- `core-services`: files kept between runs outlive a cut file, a full disk and a power cut.

## Impact

`scripts/run/safe_config.gd`, `scripts/run/perfil.gd`, `scripts/ui/game_settings.gd`, one line on the summary. Files of older builds read as before, and older builds read these. A save takes about half a millisecond. Solo and co-op alike: each install keeps its own files.
