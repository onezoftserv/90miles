# tambien-en-grande

## Why

The whole-run hunt of 2026-12-23 played a run in Spanish with the text size at "Grande" and read every picture. Notices, signs, talk, bubbles and cards were large. Three things a player has to read were still in the smallest letters of the game:

- the line on the crossing ("¡Piedra al frente! ¡Rema pa' la izquierda!"), which says what to do about the danger that is coming, and the coast guard's loudhailer there;
- what people and the coast guard shout over their heads ("¡Atención! Se observa humo en la costa."), and what companions say aboard;
- the libreta's line on the dark screen between two islands, alone on an empty picture.

`comodidad` gave the size to "the words read in a run" and listed what stays small: meters, clock, weight, digits, the sky panel and the menus. These three are on neither list; they were left out.

## What changes

- The crossing's line, the call windows and the libreta's line between islands follow the text size, like every other sentence of a run.
- With "Normal" nothing changes.

## Impact

- `game/scenes/crossing/crossing_hud.gd`, `game/scenes/ui/call_windows.gd`, `game/scenes/shell/screen_fade.gd`
- Tests: `test_tambien_en_grande.gd`; the tests that measure every shipped line now measure it in both sizes.
