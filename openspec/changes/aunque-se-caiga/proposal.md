## Why

In a co-op run only a run that ends on the host's screen counts. Tried with real shells: a guest reached the fifth island, learned to build and died of thirst, and then the host's game was gone. After "Volver" their profile had no run, no points, nothing learned and an empty log. The host's game keeps the co-op run as it goes, so it can be opened again, but nothing on the guest's screen says so, and when the host never opens it (or chose "Abandonar") the evening did not happen. A guest who dies and leaves instead of watching the rest loses it too, though their own run was over, and the menu tells them that their balsero waits for them. It is the worst way to end a night with friends: nothing to show and no reason to press play again.

## What Changes

- A guest who loses the host from the second island on, or dead, sees the run summary after "Volver": what they won, what is closest next, and that they can go on if the host opens the run again. It counts in their profile the moment the host is gone.
- A guest who leaves a run with their own player dead sees the same, and one who closes the window then keeps it too.
- If they do come back into that run, at once or another day, its end replaces that count, so nothing is paid twice, and tells what they had won before if they never read it.
- Two small faults found on the way, both with two windows of one computer: three keepsakes could end up chosen, and the host refuses everything from whoever brings three; and a keepsake one window had put on was taken off by the other.
- The host-lost screen says that the host may open the run again: the host's game keeps a co-op run as it goes, so a crash does not end it.

## Impact

- Specs: `endings-progression`, `ui-shell`.
- Code: `game_shell.gd`, `summary_screen.gd`, `summary_row.gd`, `host_lost_screen.gd`, `pause_menu.gd`, `run_summary.gd`, `perfil.gd`, `guest_book.gd`, `libreta_keeper.gd`, `recuerdos_keeper.gd`, `coop_session.gd` (the host's loss is told before the players go, not after).
- The host tells each client who comes in whether the body they get is the one they had (one key in the world state).
- Nothing changes for death, the 90 s, the host's save or what a point is worth.
