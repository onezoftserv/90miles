## Context

`tests/manual/perf_probe.tscn` runs headless with saving off, so it sees neither cost. `screen_probe.tscn` runs the shell in a small real window that never takes the focus, saving on, and prints the frames, the late ones and what they spent their time on.

One save on the biggest reef, median of 30: 14.1 ms, of which gathering the run 0.9, making it text 0.4, writing and reading back 7.2, reading the file and its copy 2.5, the renames about 1.5, the lock 0.7.

## Decisions

- **D1. Only the save of the beat goes behind** (`RunSaveKeeper._process`), the hurt and the capture included, since both only make the beat come at once. A first save, leaving the run and the phone's pause still wait for the disk: somebody needs the answer.
- **D2. The thread gets text, never the run.** `ConfigFile.encode_to_text` runs on the main thread, so nothing shared can change under it.
- **D3. One save on its way for each file.** A beat that comes before the last save is done waits its turn; `read`, `write`, `forget`, a report and the keeper's own leaving wait for it (`RunSave.settle`). High priority, so an island being made on the other threads does not hold it back.
- **D4. The marks, the copies and the turn between two windows stay** (`lo-guardado`, `guardado-entero`, `dos-ventanas`): the same steps in the same order. `_saved` has a lock, because the profile may be saved on the main thread meanwhile.
- **D5. A list of the winnable parts by hand was refused:** a new hat must stay one `.tres`.
- **D6. Not read on a thread:** `load()` on a pool thread leaks an object a call in Godot 4.7.2.

## Reference games

Borrowed from Shattered Pixel Dungeon: the save between floors is made on the thread of the loading screen (`InterlevelScene.create`, `Dungeon.saveAll`), so the picture goes on. Borrowed from Brogue CE: what is written while playing is prepared in memory and sent to the file in one go (`Recordings.c`, `flushBufferToFile`). Refused from DCSS: `save_game(false)` in the middle of play waits for the disk (`files.cc`), which a game of turns can do and this one cannot.

## Risks

- A crash in the few milliseconds of a save loses that save, as before: the file before it is still whole.
