# One count for everybody (`una-sola-cuenta`)

## Why

The open hand checks were played on 2026-12-22 in two real windows with real key presses. Almost all of it worked. Two things did not (a third, two players both called "Balsero", was fixed meanwhile by `dos-tocayos`):

- The summary's run length differed between the two screens (1:02 and 0:59), because each peer counted from when it entered the run. Somebody who joined late read only their own minutes.
- Two riders on a raft stand shoulder to shoulder, and the teammate's name was drawn over the last line of what the player said.

## What changes

- The host sends the run's length with the world state and with each sky resync, and every summary shows it.
- A speech bubble is drawn over name tags.
- The two-window rig used for the checks stays in the repo: `tools/net/two_windows.py` and `game/tests/manual/two_windows.tscn`.

## Impact

- Specs: coop-networking (two requirements added).
- Code: `coop_session.gd`, `game_shell.gd`, `speech_bubble.tscn`.
- One player: nothing changes; the clock is their own.
