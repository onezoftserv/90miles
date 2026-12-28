## Why

A run put away and gone on with, on the storm key: the player held the launch of an untied raft just as the hurricane came in. The storm took the raft out of the world, and in that same tick the hold reached its end and pressed the launch of a raft that was no longer there. The game wrote a script error ("Cannot call method 'get_first_node_in_group' on a null value") and the press was lost in it.

A hold asks whether its thing still exists. What is taken away is freed only as the tick ends, so for the rest of that tick the answer was yes.

## What Changes

- A hold ends, and does nothing, as soon as the thing it was on is out of the world, and not one tick later.

## Capabilities

### New Capabilities

### Modified Capabilities

- `player-movement`: what is taken away under a hold is not used.

## Impact

`game/scripts/interaction/interaction_hold.gd`; tests `test_interaction.gd`, `test_lo_que_iba_en_la_balsa.gd`. No number of the game changes and nothing travels over the network.
