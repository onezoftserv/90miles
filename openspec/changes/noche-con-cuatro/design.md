## Context

A slow computer owes the world 60 steps a second whatever it draws, so a step made cheaper counts more than once in each picture. That is why the creatures' thinking comes before their drawing.

## Decisions

1. **The same questions in another order**, the cheapest first. Rejected: thinking every other step, or sharing one choice of food among crabs, since both change who takes what and when.
2. **`Crossing.is_any` for the common case.** Rejected: remembering the list of players for a step; a bite can kill in the middle of one.
3. **A tell draws while it shows and once more to clear itself.**

Solo: the same savings hold with one player.

## Reference games

As in `computadora-humilde`: Shattered Pixel Dungeon, Brogue CE and DCSS think in turns and have no such cost. Don't Starve Together's sleeping far creatures (wiki, "Entity sleep") stay rejected: the night's thieves come from out of sight.
