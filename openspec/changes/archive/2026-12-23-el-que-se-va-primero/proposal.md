# Proposal: el-que-se-va-primero

## Why
Two friends with 40 minutes, played on 2026-12-23 in two real windows. The host's save is careful, but the evening ends among people:

- One says goodbye and closes the game. The other plays two minutes more and saves. The first one is out of the run for good: 90 seconds after leaving, their part and everything they carried are erased, and another day they come in as a stranger. The menu said only "Tu balsero espera 90 s por si vuelves".
- "Guardar y salir" says that what was done on the island is lost, but not how much of the evening that is, and nothing ever says that a landing is the moment to stop.
- Another day the friend's game does not say whose computer has the run. If they are the one to host, a new one begins without a word.

## What Changes
- Whoever leaves on their feet and free keeps their part and what they carry, for that evening, another day or another island.
- A guest's menu says "Salir de la partida", what waits for them, and who saves.
- "Guardar y salir" gives the minutes on this island. After 25 minutes of play, a landing says that it is a good moment.
- The guest's title says who has the run, and asks once before they host another.

## Impact
- Code: `party_save_keeper.gd`, `run_save_keeper.gd`, `identity_registry.gd`, `guest_book.gd`, `pause_menu.gd`, `title_screen.gd`, `game_shell.gd`, `en.po`. No new network message; the file keeps its shape.
- Solo reads the minutes and the good moment. The rest needs a second player.
- No difficulty number moves: the bots never leave.
