## Why

Three random players at once, one of them dead and walking about as a crab, showed two things that only happen with others around.

- The crab wears its player's name, and it walks among the living all day. A hurt friend's name gives way to other names, to what is said and to the signs of the screen. The crab's never did: "Balsera 3" and "Balsero 2" were written one on the other, and half of the crab's stuck out from under what somebody was saying.
- The green cross that goes up beside whoever a companion looks after was at the shoulder for one frame out of seven and at the feet for the other six. Two pull requests of the 23rd were joined by hand in that file: one says where the cross stands, the other that it goes with the figure on a bad line, and the second undid the first in every frame between two of its pictures. With Dayana aboard, alone or not, it blinked every five seconds.

## What Changes

- A crab's name goes over the names of the friends it stands beside, a row at a time, and over those of the crabs nearer the viewer. It is not drawn while somebody else's words, the prompt or a window of the screen lie on it, the crafting list and a sign's paper among them (a hurt friend's name neither: it asked for all windows but those two). At a side of the picture it moves in, whole. The red chevron over who fell stands over it.
- Two dead friends who watch the same living one come up as crabs on two sides of them and not one on top of the other.
- The green cross stays at the shoulder of the figure and goes up from there, wherever the figure is drawn.

## Capabilities

### New Capabilities

### Modified Capabilities

- `ui-shell`: a crab's name gives way as a friend's does.
- `coop-networking`: two crabs called to one friend stand apart.
- `art-pass`: the cross of a companion's care stays beside the figure.

## Impact

`game/scenes/creatures/cangrejo_look.gd`, `game/scripts/animo/cangrejos.gd` (the side a crab comes up on), `game/scenes/ui/name_tag.gd` (its rule asked from outside), `game/scenes/ui/run_hud.gd` (the names the chevron keeps clear of), `game/scenes/art/tend_mark.gd`; tests `test_de_cangrejo.gd`, `test_body_tells.gd`, `test_lo_que_dan_solo.gd`. All but that side is drawing, on each screen for itself: nothing new travels, and no number of the game changes.
