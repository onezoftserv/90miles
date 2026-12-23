## Why

On a phone's glass the buttons change with what the player is doing. Whoever has died and watches a friend was left without the attack button, and that is the one the screen names to become a crab, so with only a finger nobody could. The line over it named a gamepad's cross to change friends, and the two arrows beside the name stood there also with one friend alive, doing nothing. And the dive's hint asked for one press from somebody with a gamepad in hand on a phone, who has to hold.

## What Changes

On a phone alone:

- Dead and watching, the attack button is on the glass whenever it makes the crab or ends it.
- The two arrows are there only with somebody else to watch, and the line names them by their pictures.
- The dead player's three hands (point, warn, nudge) are lit all the time: whether there is anything to warn of or to nudge is for the host to say.
- Over a hole or a sunken hatch, the hint says to hold when a gamepad or keys are in hand.
- "Tus datos", the privacy page and the store's text say "quien hospeda" and "a solas", like the rest of the game.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `phone-play`: "Only the buttons that mean something".

## Impact

- `TouchControls`, `AnimaControl.offers_crab`, `RunHud.watching_text`, `DiveWatch`. On a computer nothing changes.
- The bot that plays with two thumbs starts its run again ("Jugar a solas"), waits for the summary's prizes and stops talking when its run is over.
