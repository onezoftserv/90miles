# Each with their own name (`cada-cual-su-nombre`)

## Why

The open hand checks were played on 2026-12-22 in two real windows with real key presses. Almost all of it worked. Three things did not:

- Two players who never chose a name are both "Balsero": in the lobby, over their heads, in the notices ("Se fue la señal de Balsero.") and on the summary, where nobody can tell who died of what.
- The summary's run length differed between the two screens (1:02 and 0:59), because each peer counted from when it entered the run. Somebody who joined late read only their own minutes.
- Two riders on a raft stand shoulder to shoulder, and the teammate's name was drawn over the last line of what the player said.

## What changes

- The host gives a joiner whose name is taken that name with the first free number: "Balsero 2".
- The host sends the run's length with the world state and with each sky resync, and every summary shows it.
- A speech bubble is drawn over name tags.
- The two-window rig used for the checks stays in the repo: `tools/net/two_windows.py` and `game/tests/manual/two_windows.tscn`.

## Impact

- Specs: coop-networking (three requirements added).
- Code: `coop_session.gd`, `game_shell.gd`.
- One player: nothing changes; the name and the clock are their own.
