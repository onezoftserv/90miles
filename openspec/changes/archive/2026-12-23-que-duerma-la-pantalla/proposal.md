# que-duerma-la-pantalla

## Why

The game keeps a phone's screen lit for as long as it is open. In play that is right: a player who waits behind a bush does not touch the glass. But a phone put down with the menu open, or on the title, stays lit until its battery is empty, and it draws the whole island meanwhile.

## What Changes

On a phone alone: after 3 minutes on a menu with no touch, key or gamepad, the phone may put its screen out in its own time, as with any other program. The run is written as always when the game goes out of sight. In play, with friends in the run and in a lobby that waits for them the screen stays lit.

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same**: only `PhoneFrame` uses `PhoneNap`.
