# Design

## The key
Holding on and untying share [E] and the same spot, the lashings. While a swell is called, `RescuePoint.usable_by` refuses the lashing point to a tied rider, so the prompt goes and a hold already under way stops. It lasts at most the swell's 6 s (more with a lookout). A tied rider had nothing to do untied in that time: the plan keeps every other beat away from a swell.

A squall keeps its untie. Its near call lasts 10 s and a rock often falls in it, so untying to paddle is a real choice. Only the words change there: "Here it comes! Stay tied."

Rejected: making [E] hold on for a tied rider too. It would do nothing, and would teach that the rope is not enough.

## The line
el-aviso-primero took a swell's call away once the rider held on, as done. It is not done until the wave lands, so the row says to keep holding. With "Un toque en vez de mantener la tecla" on, the words are still true: a second press lets go.

## Reference games
- Shattered Pixel Dungeon, `Hero.getCloser` with `rooted`: a held hero's step is refused with a shake and no turn lost. Borrowed: a harmful press in a held moment does nothing.
- Brogue CE, `playerMoves` (`Movement.c`): it asks before a step into lava or a known trap. Same aim. A question is rejected because the sea does not wait.
- DCSS, `check_moveto_terrain` (`player.cc`): the same confirmation, with the danger named in words. Borrowed: say what the danger does to you.
- Don't Starve Together (wiki: Boats, Mast): an action button changes what it does with what is near. That is the trap here, so the harmful meaning leaves while the danger lasts.
