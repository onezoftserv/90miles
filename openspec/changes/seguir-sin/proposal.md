# seguir-sin

## Why

The next island waits for every living player. A friend who left the keyboard ashore keeps everybody else on the next
shore until thirst takes that friend, several minutes later. It was the second recommendation of
`docs/reviews/2026-12-23-the-careless-friend.md`: "Seguir sin Papo".

## What Changes

- When everybody else waits on the next shore and each one still ashore reads "En la luna", those who wait may press a
  key: "Seguir sin esperar a Papo".
- Papo's own screen calls him for 30 s: "¿Sigues ahí?", with the seconds, a bell and a taskbar that blinks. Any key,
  button, touch or move of the mouse stops it.
- With no answer he lands with the rest, alive, with what he carries and his meters as they were. Whoever travelled
  with him comes along.
- When he comes back he reads what happened, and the window stays until he has had time to read it.
- "En la luna" is said of fewer people who are there: any key or mouse in any window counts (the libreta, the bench, a
  menu), and nobody reads it at sea, where a lookout stands still, nor hidden while the guard or a raid is about.
- With exactly 1 player there is nobody to go on without, and the game waits for its player as before.

## Impact

- Specs: escape-routes, ui-shell
- Code: `seguir_sin.gd` (new), `luna_call.gd` (new), `idle_watch.gd`, `coop_session.gd`, `island_travel.gd`, `run_hud.gd`,
  `anima_control.gd`, `hud_text.tres`; the bad-line probe has an act for it (`bad_line.gd`, `bad_line.py`)
