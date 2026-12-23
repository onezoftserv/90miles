## Reference games

- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Arrival portal and character select", from the wiki): each player picks their survivor on their own screen as they enter a world, and nobody else's choice closes it. Borrowed: everybody finishes what is theirs before the next run, at their own pace.
- **Shattered Pixel Dungeon** (`GameScene.java`, `gameOver`; `WndGame`, `Rankings`), **Brogue CE** (`RogueMain.c`, `gameOver`) and **DCSS** (`end.cc`, `end_game`): one player, who leaves the last screen with their own key press and never before. Borrowed: the last screen is closed by its reader and by nobody else.

## Decisions

- **The client joins the new lobby at once, behind its summary.** The order of a rematch does not change (the old run is freed, then the call, then the new lobby), so a run the host starts early still reaches everybody, and the host's 10 s for a client that never asks still holds.
- **The host may start without waiting.** Making the host wait for a friend who left the room is worse than losing a summary that can be read again in Recuerdos. The host sees who is still reading and decides.
- **One message, for the host's eyes only**: a client in the lobby says it is reading, and says when it is done. The host takes it only from a player in its lobby and in the lobby's phase.
- **"Al bote"** and not "Al lobby" or "Listo": it is where the party is going.
- **The profile is read again when the player's body appears** (`Perfil.refresh`, which exists for two copies of the game): the run's keeper read it when the lobby opened, before the player chose.
- **A client still inside its run when the call comes** (their summary had not shown yet) goes to the lobby as before.
- **Solo**: exactly one offline player has no lobby. "Otra vez" starts the next run, and the summary already has Recuerdos, "Tu oficio" and "Tu pinta" (`antes-de-zarpar`). One player hosting alone gets the lobby's row.
