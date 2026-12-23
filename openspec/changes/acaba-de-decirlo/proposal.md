## Why

Ten different parts of the game put words in the player's mouth: the sky, the squall felt in the knee, the tide, the norte, the hurricane, the wind that takes a hat, the smoke far off, the island they land on, the animals, their own body. Each came with its own change, and each new line threw out the one before it. "Con esta lluvia no hay guardafronteras. Si nos vamos, es ahora" was on the screen for half a second.

## What Changes

- What can wait waits: the sky's, the tide's, the landing's and the far-off signs' lines are said once the line over the player's head has been read.
- What cannot wait still cuts in: a danger, an answer, a phrase to a friend, the water coming into the cave. A line of the first kind that is cut short is said again after it.
- A line that has waited fifteen seconds is old news and is not told. So is what was being said when its speaker goes to sea or lands.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `ui-shell`: one more requirement.

## Impact

`coop_session.gd` (`say_in_turn`, `say_next`), `speech_bubble.gd` (what waits behind it), and the watchers in `scenes/ui`. Each peer's own screen: nothing is sent.
