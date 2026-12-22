# Design: sin-apretar

## Reference games

- **Brogue CE** (`Movement.c`: `travel`, `rogue.disturbed`), **DCSS** (`delay.cc`: `interrupt_activity`) and **Shattered Pixel Dungeon** (`Hero.java`: `curAction`, `interrupt`): a long action is one command. The player asks once, the turns pass by themselves, and it ends when it is done, when the player does something else or when something happens. Borrowed: one press asks, and anything else the player does ends it. Rejected: ending it because a creature came into view. In real time the player watches the work and can walk off at any moment, and a build that stopped by itself every time a crab went by would take more presses than it saves.
- **Don't Starve Together** (wiki page "Controls"): chopping, mining and the like repeat for as long as the action key or the mouse button is held, and we found no option to press once. Kept from it: holding goes on working for whoever prefers it.

## Decisions

**D1. The host never knows.** `PlayerInput` shapes this peer's own intents, as `hold_to_break_free` does. A latched press is a button held, so every hold, stage, paddle and carry keeps its rule, its time and its cost, and co-op needs no message.

**D2. The HUD says whether there is something to go on with.** The prompt already mirrors the host's hold on every peer, frame for frame. It sets `PlayerBody.hud_keeps_press` while a timed hold fills or while the target answers `lasts_while_held`: the kinds that work for as long as the button is down (a staged site, a paddle, the hold-on point, the stern line, a drag, a carry). Everything else is over as the key comes up, so a tap that picks something up is still a tap, and two quick ones pick up two things.

**D3. Three ways to let go.** The next press, which does nothing else; walking after having stood still at the work (a press made on the run is not undone by the step under way); and the end of the work, a window that opens, a menu, a fall. Dragging and carrying go on while the player walks, since walking is the work.

**D4. A client waits half a second for the host's answer.** What a press puts into a site, or takes hold of, reaches a client a moment later; until then the press is kept.

**D5. Crouch and run apart.** Many players want one and not the other: turning crouch on and off is common, letting a build run by itself is not. A dive takes its own press: after the air ran out a latched crouch would keep the next dive from starting, and walking into the sea while low would dive and cost energy unasked. A run lasts through a change of direction and ends 0.5 s after the player stops.

**D6. Off by default.** Holding is how the game teaches itself, and a press that lets go by surprise is worse than a hold for who did not ask for it.
