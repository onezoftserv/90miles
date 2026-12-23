## Why

Five readers went through every screen of the game asking one question: what does it do under a finger? No other button was missing like the crab's, but some taps were lost and some words were not so. The worst: "Toca pa' levantarte" did nothing where the thumb always rests, and of two friends both on the phone, the one who came back first was thrown out of a run that was only waiting.

## What Changes

On a phone alone:

- Asleep, resting or at the dominoes, a tap anywhere gets the player up and presses nothing, also on the stick, on attack and on crouch. The menu and the map still open lying down.
- A friend's phone that comes back while the host's is away, and had heard so, waits with the others and joins once the host is back. A run that the phone has heard is kept for another day, or given up, is not joined again.
- Why a connection failed is said in the phone's own words. They were put in a file that nobody read again, so a phone spoke of Windows and of "esta computadora".
- The first run's page says that one runs past the ring, in the place of a button that is not on the glass, and that one tap works, as a phone is set up from its first launch.
- With a list open, the line over the bag says what is held and names no button: they are off the glass until it closes.
- The first and the last cell of a volume, and the lowest row of its pixels, pick the level and not what stands beside them.
- The whole of the capture's card goes on with a tap, for either hand.
- On a 16:9 phone a recipe's note ends before the back button.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `phone-play`: "Words for a phone", "Fingers press the game's own screens", "Back from a call", "Cards go on with a tap", "Buttons off what is read", "Settings, joining and credits for a finger".
- `libreta`: "How to play on the first runs".

## Impact

- `PhoneFrame`, `TouchControls`, `PhoneCall`, `PhoneWords`, `GameShell.join_again`, `RecipeNote.right_px`, `InventoryStrip`'s line, `LibretaKeeper.how_to_play_text`, two more lines in `hud_text.tres`. On a computer nothing changes.
