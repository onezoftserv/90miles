## Reference games

- **Shattered Pixel Dungeon**: `ui/Window.java` (`onSignal`) answers "back" and returns true, so no listener under the window hears that press. Borrowed: the window that uses a press keeps it.
- **Brogue CE**: one key at a time is asked for (`nextBrogueEvent` in `IO.c`), so a press can never reach two places. Nothing to borrow: our movement reads what is held, not a queue of keys.
- **DCSS**: `flush_input_buffer` (`macro.cc`) throws the waiting keys away at a prompt. Rejected: it would also throw away a crouch the player is holding on purpose.
- **Don't Starve Together**: crouch does not exist there and its pause screen is read with its own buttons (wiki, "Controls"); nothing taken.

## Decisions

1. **The menu takes what was pressed this frame, not what is down.** A player who holds the trigger to stay low, opens the menu and closes it, is still low.
2. **In `resume()`, not in each page.** Every way back to play goes through it: B on the menu, on the map opened from play, and the map's own button. The pages say "back" without saying which button it was, so the menu asks the input itself.

## Risks

- None seen: a taken action does nothing only until its button comes up.
