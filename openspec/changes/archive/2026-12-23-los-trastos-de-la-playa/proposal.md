## Why

The owner asked for a full pass over the art, "looking at each thing by itself". The things people use, leave and read on the beach were drawn to fit a 16 px tile, not to be used by a person: a workbench as low as a step, a chest like a jewel box, a family's bed shorter than any of the family, a rain catcher shorter than its owner, and signs in a square so small that one had to walk up to them to learn they were signs.

## What Changes

- **Thirty-eight pictures redrawn**, each at its size beside a person of 16×28: the bench, the chests, the rain catcher, the still, the pot, the rack, the fish trap, the bundle, the cooler, the bed, the hammock, the fridge, the board with its sail, the marker of a thing to build, the caches and pits, the domino box, the manual, the flowers and the candle, the bottle's wreck, the cairn, the posts, the tide's mark and the seven signs; and the pebbles, the rope's end and the drag mark that lie on the sand.
- **One painter.** `tools/art/trastos.py` draws them all from code, the same bytes every run. The bench, the catcher and the plain sign no longer come from an outside pack.
- **What is dug or pegged out is ground**: the pit, the hidden cache and the plot of a thing to build lie in the sand with no line round them, and move to the decals.
- **The flowers adrift on the crossing are a picture of their own**, cut and lying flat, not the tuft that grows on the shore.
- **The tide mark is a staff**, taller than a person, with the water climbing its painted face. It is sorted among the people, so one can stand in front of it or behind it.
- **A board on the crossing** is drawn longer than the two tiles its rider stands on, so its ripple and its wake start at its drawn ends.

## Impact

- Specs: `art-pass`, `weather-daynight`.
- Code, drawing only: `tide_keeper.gd` (the mark's view), `crossing_art.gd` (a board's wake), `crossing_boards.gd` (its water line), `tendedero.gd` and `jaba_abierta.gd` (how far apart what they hold is drawn); `hueco.gd`, `sepultura.gd` and `buried_cache.gd` (only where their frames lie). Data: the frames, the sea sights' cut-outs, two shadows.
- Looks only: no cell, reach, seat, hold, collision or state moves.
