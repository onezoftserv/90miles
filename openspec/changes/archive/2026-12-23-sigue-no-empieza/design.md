## Reference games

- **Shattered Pixel Dungeon** (`scenes/StartScene.java`, `windows/WndGameInProgress.java`): a slot with a run in it opens a window whose button is "Continue", never "Start". Borrowed: the word changes with what the press does.
- **DCSS** (`startup.cc`, the saved games in its menu) and **Brogue CE** (`MainMenu.c`, "Load Game" beside "New Game"): the same two words apart.
- **Don't Starve Together** (the wiki's "Server Creation"; `docs/REFERENCE_DST.md`): a world that exists has "Resume World" where a new one has "Generate World". Borrowed.

## Decisions

1. **"Seguir el viaje"** is already the title screen's button for the solo run and has its English ("Continue the run").
2. Only the host has the button; a client still reads that it waits.

## Solo

A host alone with a kept run of its own sees it too; the test plays it with 1 player.
