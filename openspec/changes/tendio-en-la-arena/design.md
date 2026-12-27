# Design: tendio-en-la-arena

## How it was looked at
The figure of before and three new ones were drawn on the game's sand, by themselves and beside people who stand, and shown to five automated readers, a picture at a time, with no word of what they were; a sixth compared them. The chosen one was then filmed in the running game: falling to each side, by day and at night, in deep water and in the shallows, dragged over sand and through the sea, given water, and in a companion's grave. `docs/art-pass/tendio-en-la-arena/antes-y-despues.png` has sand and water, before over after.

## References
`reference/` is not in this copy of the project, so the three roguelikes were not read again. Ideas only, in our own words.

- **Shattered Pixel Dungeon** (`sprites/HeroSprite.java`, the `die` animation): the hero ends along the ground as one whole figure, head and body the same way. Borrowed: one figure, never a head of its own.
- **Brogue CE**: whoever falls is gone from the map and the log says it; there is nobody to run to. Rejected.
- **DCSS** (corpse tiles): a body on the ground is a tile of its own, painted for each kind. Rejected: 71 sheets of heads and clothes would each need hand-drawn cells, and a new hat could not be added by data alone.
- **Don't Starve Together** (Ghost Characters, in `docs/REFERENCE_DST.md`): the dead leave a skeleton and go on as a ghost. Rejected: here a friend is down and breathing for a while, and what one needs to see at once is that there is somebody to help, and who.

## Decisions
- **D1, the whole figure turns.** An upright face at the end of a lying body is what reads as a buried head: a face seen from the front belongs to somebody who stands. The first design kept it upright so that the eyes would be side by side at 16 px; seen beside others, two eyes one over the other in a face that lies say "on their back" at a glance.
- **D2, a rule and not a drawing.** Each pixel of the standing front frame goes to one place, the same for body, clothes, hair and what they carry, so every part there is and every part to come lies with no cell drawn by hand. Since no row is left out, no two parts can come apart.
- **D3, bent a pixel at a time.** A figure that is only turned is a toppled doll: straight, and touching the ground with its hat. The head lies 5 px lower than the plain turn, the face and shoulders 4 and the rest 3. Steps of one pixel keep neighbours together, outline and all. Rejected: a head bent up, which floats off its shadow; an arm thrown out, a thin stalk at this size.
- **D4, the feet apart.** The far foot goes one pixel away from the other. Together they read as one block.
- **D5, a shadow that shows.** The old ellipse lay almost whole under the figure, which looked as if it hung in the air. The new one is as long as the figure and comes out along its near side. It is a size of its own: v2's pictures use the old one for low things.
- **D6, 3 px lower in the game, not in the cell.** The widest hat fills its cell when it lies. The picture keeps that room and the game draws whoever lies lower, so that the head rests on the line the feet had.
- **D7, the boy lies by the same rule at his own rows**, for his head is three rows lower. The woman seven months pregnant needs nothing of her own.
- **D8, the water.** The head may go 3 px under, to the near cheek; the line is 4 px higher over the chest and takes the legs whole. Both eyes stay a pixel clear of it at the lowest of the bob.
- **D9, one figure for every death.** The grave drew the standing frame turned, eyes open. It draws the dead one now, with its head at the other end, as it was.

- **D10, v2 goes along.** Its hundred sheets of heads and clothes come from the same rules and are built again, and its two sleepers, on the hotel's chair and on Felo's mattress, lie the new way under the same towels and blanket. Only the boards with somebody lying are painted again.

## Alone
All of it is seen with exactly 1 player, offline: their own last stand, their death, their companions and the grave.

## What is left as it is
- The ropes of a raft tied against the hurricane were looked at in the same pass and read well.
- Whoever sleeps still sits with their head down: a sleeper is not somebody in need.
