## Why

"Otra vez" is the button with the focus, and in solo it starts the next run at once with the same oficio and the same look. So a first landing says a new oficio is open, "pick it before you set out", over a button that sets out without asking. A hat just won can only be tried on from the title's settings. And from the second landing on a win opens nothing, although the profile already counts which oficios have made it across.

## What Changes

- A lone player's summary has "Tu oficio" and "Tu pinta" beside "Recuerdos". They open the same windows as the lobby, over the summary. "Otra vez" stays focused and immediate.
- "Para el próximo viaje" opens with what the next run sets out with: "Sales de Pescador. En tu bulto: Foto de la familia." It changes as the player changes it.
- The first landing with each oficio is a prize, with how many are left to take across.
- The oficio window marks with a little flag the oficios that have landed, and says how often.

## Impact

- Specs: `endings-progression`, `ui-shell`.
- Code: `summary_screen.gd/.tscn`, `oficio_screen.gd`, `run_prize.gd`, `recuerdos_keeper.gd`, `game_shell.gd`. No difficulty number changes.
