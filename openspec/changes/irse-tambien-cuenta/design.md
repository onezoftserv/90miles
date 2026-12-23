## Reference games

- **Brogue CE** (`gameOver` in `RogueMain.c`, `saveRunHistory`; the quit key in `IO.c`): quitting is an end like the others. The run goes in the history as "Quit" beside the ones that died, with its depth and its gold. Borrowed: giving up is written down with how far it got.
- **DCSS** (`end_game` in `end.cc`, `KILLED_BY_QUITTING`; the prompt in `main.cc`): a character who quits is scored and gets the same last screen, and the prompt says that it is for good. Borrowed: the last screen, and a question that says what happens to what you have.
- **Shattered Pixel Dungeon** (`WndGameInProgress`, erasing a run): the run is erased and nothing of it is kept. Rejected: there what stays between runs comes from badges earned on the way; here points and skills are only paid at the end, so erasing the end erases the evening.
- **Don't Starve Together** (wiki page "Character selection" and our notes, "When a player disconnects"): whoever leaves a server is saved in it as they are and finds themselves there again. Ours has that since `el-que-se-va-primero`; what is new is that leaving pays what was won so far, since the server may never open again.

## Decisions

- **Leaving on your feet pays what a lost line pays.** Same threshold (the second island, or a dead player), same count, same recount if they come back (`Perfil.recount_cut_run`). One function, `LibretaKeeper.counts_now`, answers both the shell and the question in the menu, so the menu never promises what the shell does not do.
- **Three ways a run is cut, one enum** (`RunSummary.CutBy`): the line fell, this player left, the run was given up. It picks the heading, the note, who is "Sigue de viaje" and who "Dejó el viaje", and whether a later end may take the count's place.
- **A run given up is final.** It is not marked `cut` in the log, so `recount_cut_run` never finds it (two runs may share a seed) and `RunSave.has_ended` does: should the light go out before the file is gone, the title does not offer a run already paid. For the same reason its file goes the way of a run that ended, after the profile is saved, and stays if the disk refuses the profile.
- **No Experiencia level moves.** A death eases the sea a step and a landing hardens it. Giving up is neither, and a step for it would make quitting on the second island the quick way to an easy game. The islands pay what they pay whoever dies on them, so giving up is worth exactly what a death there is, less the step. No number changes.
- **The heading does not scold.** "Hasta aquí por hoy" for a guest whose run goes on; "Aquí lo dejaste" for a run given up. The log says "lo dejaste ahí", beside "se cayó la conexión".
- **"Otra vez" only for a lone player.** A host who gave up closed the connection, so there is nobody to go again with and only the way home is there.
- **A lone player's or a host's closed window is not leaving.** Their run is written down as the window closes and waits (`la-pausa-larga`). A guest has no file: closing the window counts, as it did for a dead guest.
- **Not done: a summary for "Guardar y salir".** The run is not over, and points paid for half of it would have to be taken back or paid again on the other half.
- **Solo**: the whole change is played by exactly one offline player in `test_irse_tambien_cuenta.gd`; the lone player's case is the one with no way to be paid before.
