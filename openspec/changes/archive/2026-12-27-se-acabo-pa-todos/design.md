## Reference games

- **Brogue CE** (`IO.c`, the confirm of "Quit and abandon this game?", and `saveRunHistory` in `RogueMain.c`): what is abandoned is said to be gone before the press, and the history keeps "Quit" apart from "Died". Borrowed: a run given up has words of its own wherever it is told, also for the friends of whoever gave it up.
- **DCSS** (`end.cc`, `non_death`): quitting, winning and leaving are set apart from deaths by the cause itself. Borrowed for the row of whoever went home.
- **Shattered Pixel Dungeon** (`WndGameInProgress`): giving a kept run up is asked once and leaves nothing behind that offers it again. Borrowed: the friends' titles stop offering it too.
- **Don't Starve Together** (wiki, "Dedicated Server"; our notes in `docs/REFERENCE_DST.md`, "When a player disconnects"): a world outlives whoever hosts it, so a player who loses it can only wait. Not taken: here the run is its host's, and the host can say that it is over.

## Decisions

- **One message for both ways out.** `receive_put_away(kept)` already existed for "Guardar y salir", with its answer and its wait. A second message would need the same queue, the same answer and the same limit.
- **The words that have not been answered are counted, not just the friends.** A host may confirm "Guardar y salir" and then "Abandonar" while the first word is on its way. The answer to the first would pass for the answer to the second, and the host would leave before the friends know which.
- **The last way out wins, and only that one runs.** Each has a number; the one that finds another after it stops. When the run ended by itself meanwhile, neither runs: it has its own summary.
- **Once told, it is done.** A host who closes the window in those 3 s has given the run up, not left it for later: somebody has already read that it is over, and has been paid for it.
- **At most 3 s, as when it is saved.** The host sees their run stand still for that long only if a friend's line is dead. A host alone and a lone player tell nobody, so nothing waits and their summary shows in the same frame, as before.
- **Whoever was not told keeps the old words.** A line that fell and a host who gave up look the same from there, and "it may go on" is the kinder of the two mistakes.
- **"Quien hospeda", and no blame.** The heading is the journey's ("Hasta aquí llegó el viaje"), the note gives back what was won, and the last line of the window laughs at the sea, not at the friend.
- **One computer, two windows.** The guest's entry in the log is marked as a run its host called off, so the host's own, which knows better, stays.
- **"Se desconectó" and not a kinder death.** It is what happened. The line under it and the picture stay.

## Risks

- A guest on a slow line may see the run stand for a moment before the window: the host's game goes on while it waits, as it does for "Guardar y salir".

## How it was checked

Two real copies of the game, one hosting: given up, saved, and the window closed. The three read differently, all three are paid, and only the last two may go on.
