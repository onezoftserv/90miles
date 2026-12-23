## Why

Since `aunque-se-caiga`, a guest whose line drops on the second island or later is paid for the run at once and sees what it was worth. Whoever leaves the same run on purpose gets nothing:

- **A guest who picks "Salir de la partida" alive**, or closes the window, goes to the title with no summary and nothing in the profile. If the friends finish without them (since `el-que-se-va-primero` that is a normal evening), the run they played for an hour never happened. Pulling the cable paid better than saying goodbye.
- **A guest whose host picks "Guardar y salir"** is paid only if they are there the evening that run ends. If the friends finish it without them, or never open it again, nothing.
- **A guest who presses "Salir" while the host is on the phone**, or whose own call lasted longer than the host's game, gets nothing.
- **A host who abandons** gets nothing either.
- **A guest whose host leaves on purpose** gets nothing in the real game, though `aunque-se-caiga` promised it: the host's game took the players away before it hung up. Only a crash paid.
- **A lone player who gives up** on the fifth island is told "Este viaje se pierde" and it is true: no points, no skills, nobody they met. Dying on purpose paid better than leaving.

## What Changes

- Leaving or giving up a run counts what it was worth, from the second island on or with the player dead, as a lost line does today. The summary shows it: "Hasta aquí por hoy" for a guest who leaves a run that goes on or whose host left it for later, "Aquí lo dejaste" for a run given up.
- A guest who comes back into the run and finishes it still has one run, each island paid once. A run given up is over: it is in the log for good and its file goes like that of any run that ended.
- The confirm says so before: "Te llevas lo que ganaste.", and "Este viaje se pierde." only when it is.
- A lone player's summary of a run given up has "Otra vez", as after a death.
- No Experiencia level moves: the sea neither eases nor hardens for whoever leaves.
- For the host and a lone player, "Guardar y salir" and a closed window stay as they are: that run waits for them, and counts when it ends. Only one that has no file (another window's run is in it) counts as its window closes.
- A disk that was full when the run was left gets it on the way out of the summary, as after a death.
- A companion who was still travelling is not counted as lost in a run that somebody left.

## Impact

- Specs: `endings-progression` ("A run that goes on without its player", and "Otra vez" on a host's summary), `ui-shell` ("Abandoning a run"), `core-services` and `coop-networking` (when a run's file goes); one scenario each in `libreta` and `ui-shell` that took a run given up for one that never counts.
- Code: `game_shell.gd`, `run_summary.gd`, `summary_screen.gd`, `summary_row.gd`, `recuerdos_keeper.gd`, `libreta_keeper.gd`, `run_save_keeper.gd`, `perfil.gd`, `perfil_merge.gd`, `puntos.gd`, `pause_menu.gd`. Nothing new is sent between computers, and nothing in the simulation changes.
