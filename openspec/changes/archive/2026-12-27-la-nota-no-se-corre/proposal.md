## Why

`la-nota-en-su-sitio` keeps the libreta's page where it is when a note is ticked, so that Enter never changes a note the player does not see. Two ways were left. In a co-op run the page goes on being written while it is open, and the days, errands and things to make stand over the notes: each new line pushed the lit note down, and one at the foot went off the page. And alone, up and down scroll the page and leave the highlight behind, so Enter ticked a note that was out of view.

## What Changes

- What is written over the lit note no longer moves it on the screen.
- Enter on a note that was scrolled out of view shows it first. The next press ticks it.
- The mouse, a finger and the order of the notes stay as they are.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: "A list goes where its highlight goes".

## Impact

- `game/scenes/shell/libreta_page.gd`. Nothing is sent or saved.
- `test_lo_que_quedaba_suelto.gd`, with exactly 1 player, offline.
