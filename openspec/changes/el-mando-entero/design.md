# Design: el-mando-entero

- **D1. The engine's actions, not our own.** Buttons, pickers and tick boxes answer `ui_accept` inside the engine, so the fix has to be there. `project.godot` repeats the engine's keys with A and B added. They stay out of the "no input on two actions" check, which has always left `ui_*` out by design.
- **D2. Focus held by the panel behind.** `Control.focus_behavior_recursive` turns the panel behind off in one place (`MenuLook.hold_behind`), instead of remembering each button's focus mode.
- **D3. Stopping alone.** The menu is what stops a solo run, so losing the window opens the menu: the player comes back to a screen that says why nothing moves. Coming back never starts the run by itself. It opens over nothing: not a run already stopped, nor a finished one.
- **D4. What the references do.** Shattered Pixel Dungeon, Brogue CE and DCSS wait for the player's turn, so a lost window costs nothing there; this gives our real-time solo run the same safety. Don't Starve Together (wiki page "Controls") keeps a hosted world running, as our co-op does. Nothing was copied.
