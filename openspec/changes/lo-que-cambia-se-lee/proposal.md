## Why

Found on a whole run of three, in Spanish with large letters, looking for words over words (seed 9890): "-5 Energía" stood for a second and a half half hidden under a companion's "¡En el patio no hay olas, animal!". What changes for a player keeps off the bubbles, the prompt and the HUD's windows, and goes when one of them comes over it. The windows of what is called out were never among them: a line was born under a call, and one that a call came over stayed there, cut in two. On the same run "+1 Cuchillo" lay under the arrow to the raft: the lines keep off the arrows to the friends, and not off that one, nor off the smoke and the rag inland.

## What Changes

- What changes for a player is written clear of a call's window, as it is of a bubble, and fades when a call comes over it; one that nobody can have read yet is written again beside it.
- It is written clear of every arrow and sign at the picture's edge: the raft's, with its picture, the smoke and the rag too.
- The mark over a friend's head that says what they do goes up over a call too, as over any words.

## Capabilities

### Modified Capabilities

- `survival-meters`: "Change floats over the body". Its text starts from the one in `cada-flecha-su-nombre`, which is archived first.

## Impact

`game/scenes/ui/change_floats.gd`, `run_hud.gd`. Drawing only, on each peer by itself: nothing is sent and no number of the game moves. `test_la_corriente_net.gd` waits for the host's word before it reads the client's first line at sea, as the game does.
