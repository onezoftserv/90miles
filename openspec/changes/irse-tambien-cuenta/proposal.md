## Why

Since `aunque-se-caiga`, a guest whose line drops on the second island or later is paid for the run at once and sees what it was worth. Whoever leaves the same run on purpose gets nothing:

- **A guest who picks "Salir de la partida" alive**, or closes the window, goes to the title with no summary and nothing in the profile. If the friends finish without them (since `el-que-se-va-primero` that is a normal evening), the run they played for an hour never happened. Pulling the cable paid better than saying goodbye.
- **A host who abandons** gets nothing either, while every guest left behind is paid.
- **A lone player who gives up** on the fifth island is told "Este viaje se pierde" and it is true: no points, no skills, nobody they met. Dying on purpose paid better than leaving.

## What Changes

- Leaving or giving up a run counts what it was worth, from the second island on or with the player dead, as a lost line does today. The summary shows it: "Hasta aquí por hoy" for a guest who leaves a run that goes on, "Aquí lo dejaste" for a run given up.
- A guest who comes back into the run and finishes it still has one run, each island paid once. A run given up is over: it is in the log for good and its file goes like that of any run that ended.
- The confirm says so before: "Este viaje se pierde." only when it is.
- A lone player's summary of a run given up has "Otra vez", as after a death.
- No Experiencia level moves: the sea neither eases nor hardens for whoever leaves.
- "Guardar y salir" and a lone player's or a host's closed window stay as they are: that run waits, and counts when it ends.

## Impact

- Specs: `endings-progression` ("A run that goes on without its player"), `ui-shell` ("Abandoning a run"), `core-services` ("The solo run kept in a file").
- Code: `game_shell.gd`, `run_summary.gd`, `summary_screen.gd`, `summary_row.gd`, `recuerdos_keeper.gd`, `libreta_keeper.gd`, `pause_menu.gd`. Nothing new is sent between computers, and nothing in the simulation changes.
