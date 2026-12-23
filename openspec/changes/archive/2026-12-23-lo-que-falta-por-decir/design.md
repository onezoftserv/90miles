# Design

## D1. A tap where no ring is
`InteractPrompt` already tells a tap to hold where a ring fills. Paddles, ropes and braces last as long as the button is held and have no ring, so nothing told. They say the same line, also to somebody who has filled rings before: there is no ring to remember here. Not in the one-press mode, where a tap is the hold.

## D2. The sea in sight
`Crossing.swim_rect()` is the crossing's sea less the strips under the HUD: 108 px at the top (the goal, the crossing's bar and two rows of notice) and 50 px at the bottom (the bag and its line). The host clamps every rider to it and each body's `room` is cut to it, so a client's own prediction stops at the same line. What floats keeps to it as well, so it is never lost under the bag.
Rejected: moving the camera with a swimmer (rocks and shouts are read against the vessel's place), and fading the HUD over them (it is what they need to read just then).

## D3. Names of what the sea takes
The wire said when a thing sank and not which. The host notes the item of each rider's that went in last and the one that sank last, as it happens, and sends both beside the times. A peer guessing it from what still floats was tried and dropped: with two things lost a second apart, or a danger's line over the row, it named the wrong one. The name is the one its reader knows, so an unknown fruit goes in under its look's (`PlantLooks.name_of`).

## D4. The landing's wear
`LandingWear` compares the raft's points at the end of the crossing with those a second after the landing (a client may hear them late) and waits for a free notice row. It says it once; what the raft loses ashore is another matter.

## D5. Pages wait
The card asks the run HUD, by name, whether the viewer is in trouble: down, or in the water on a crossing. The page keeps its time, as with a danger called.

## D6. Solo
Everything here is said to the one player there is; nothing needs a teammate.

## D7. Reference games
- Brogue CE: an item in deep water says "%s float%s away in the current!" with the item's name (`Time.c`). Borrowed: the name.
- DCSS: resting is refused by one check with its own reason (`can_rest_here`, used in `main.cc` and `delay.cc`). Borrowed: the reason, not only the refusal.
- Shattered Pixel Dungeon: the trade window is about one item, shown with what can be done with it (`WndTradeItem`, which extends `WndInfoItem`). Borrowed as a hint in the window we have. A window with the whole bag was rejected: the hand is the offer everywhere else in the game.
- Don't Starve Together (our notes in `docs/REFERENCE_DST.md`): a player overboard loses what they held in plain sight. Nothing further to borrow; its camera follows the player, which D2 rejects.
