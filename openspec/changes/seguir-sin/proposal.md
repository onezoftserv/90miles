# seguir-sin

## Why

The next island waits for every living player. A friend who left the keyboard ashore keeps everybody else on the next
shore until thirst takes that friend, several minutes later. It was the second recommendation of
`docs/reviews/2026-12-23-the-careless-friend.md`: "Seguir sin Papo".

## What Changes

- When everybody else waits on the next shore and each one still ashore reads "En la luna", those who wait may press a
  key: "Seguir sin esperar a Papo".
- Papo's own screen calls him for 30 s: "¿Sigues ahí?", with the seconds, a bell and a taskbar that blinks. Any key,
  button, touch or real move of the mouse stops it, and does nothing else. A nudged table is nobody.
- With no answer he lands with the rest, alive, with what he carries and his meters as they were. The living
  companions still on the island come along, but one who was asked to stay.
- On the journey's last island the run ends for everybody, as when the last friend crosses.
- When he comes back he reads what happened, and the window stays until he has had time to read it.
- "En la luna" is said of fewer people who are there: any key or mouse in any window counts (the libreta, the bench, a
  menu), and nobody reads it at sea, where a lookout stands still, nor hidden while a squad or a raid is about.
- With exactly 1 player there is nobody to go on without, and the game waits for its player as before.

- A goal that names friends may be wider than the goal row's band; it keeps the row and the middle.

## Impact

- Specs: escape-routes, ui-shell
- Code: `seguir_sin.gd` (new), `luna_call.gd` (new), `idle_watch.gd`, `coop_session.gd`, `island_travel.gd`, `run_hud.gd`,
  `anima_control.gd`, `hud_text.tres`; the bad-line probe has an act for it (`bad_line.gd`, `bad_line.py`)
