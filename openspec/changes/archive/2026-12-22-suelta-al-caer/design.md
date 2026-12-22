# Design: suelta-al-caer

## Reference games

- **Shattered Pixel Dungeon**: `RadialMenu.java` (`update`) keeps the option a stick last pointed at after the stick returns to its centre, and ignores the mouse until it is moved. Borrowed: both ideas. Changed: ours forgets the phrase after 1.5 s, because the press that picks is also the one that closes the wheel, and a player must be able to close it saying nothing. `Window.java` (`onBackPressed`): back closes the window on top and nothing else. Borrowed for the map: the menu under it was never opened by the player.
- **DCSS**: `delay.cc` (`stop_delay`, `interrupt_activity`) ends a long action the moment its actor cannot go on with it. Borrowed: going down ends whatever the press held.
- **Brogue CE**: `rogue.disturbed` (`Combat.c`, `Time.c`) stops travel and rest the same way when something happens to the player. Borrowed: the same.
- **Don't Starve Together** (wiki page "Don't Starve Together", our notes in `docs/REFERENCE_DST.md`, "When a player disconnects"): a leaver's body and items are kept for them. We found nothing about how long a client waits for a server that has gone silent. Kept: our 90 s, of which the client now loses at most 30 s before it can ask to come back.

## Decisions

**D1. Letting go belongs to going down.** `PlayerBody.set_downed(true)` cancels the hold itself. A dropped player's body no longer steps, so a rule that waits for its next step would never run.

**D2. The rest is short and only after work that lasts.** 18 frames (0.3 s) after a paddle, a drag, a stage or a fish ends by itself with the button up and the player standing. The length is a judgement: about how late a thumb comes when the bar fills, and shorter than the pause before a press made on purpose. A hold that fills once (a pick-up, a bandage) has no rest, so quick presses at several things are never eaten. A player who walks has let go already, so nothing rests.

**D3. The line's press lasts for a fish, not for a cast.** After the cast's own hold the point waits 0.5 s for the host's answer, then lasts only while something bites or fights.

**D4. The client hangs up.** ENet doubles its wait at every retry, so its own time-out depends on how bad the line was before it broke: 53 s and more than 60 s measured on a line with 80 ms, 30 ms of jitter and 2 % loss. The client already counts how long the host has been silent (`vuelve-a-entrar`), so at 30 s it closes the line itself and everything goes on as when the host hangs up. 30 s is what the host gives a client (`NetPeers.TIMEOUT_MAX_MS`); a host busy building an island is silent for a second or two.

**D5. The map's own button is a way in and out.** The menu under the map is only how the map is drawn. From the menu's "Mapa" it still goes back to the menu.

**D6. The checks play, they do not call.** `one_press_coop` and `pad_run` send gamepad events and read the prompt, the windows and the state. The run bot decides the errands and the pad does them, so a button that does not do what the prompt says is a line in the report. They are run by hand: a whole run takes five to ten minutes. `--safe` refills a meter about to end the run, because the check is about the buttons and not about how well a bot survives.

## Looked at and left

- A gull on a palm is shooed first and the coconut taken with the next press: the prompt says so.
- The raft's repairs and fittings need no hold: they go on by themselves after a press for every player.
- A press that begins and ends inside one drawn frame is lost. It takes less than 33 ms at 30 frames per second, faster than a thumb.
- Vibration needs a real gamepad.
