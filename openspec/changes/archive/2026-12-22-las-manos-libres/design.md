# Design

## Told when it is quiet
A tip at the launch would land on the opening pages and the first rock. This one waits for a spell in which the sea asks nothing, which is when there is time for it, and any call takes the row back at once (`danger_line`, el-aviso-primero). A frame counts for at most a quarter of a second, so a hitch is not a quiet spell.

Rejected:
- A prompt on the bow. The watch is a place and not a button (coop-hands D8), and a prompt would compete with the paddles and the leaks.
- Making the watch stronger. That is tuning.
- Remembering it across sittings. A reminder of one line on the first quiet crossing of an evening costs nothing, and the profile gains no field.

## Whom
Even places in the crew hear of the bow first, odd ones of the line, so two idle friends get different jobs. A job somebody is at is not offered, and one taken while the row names it leaves the row. The line is offered only to someone who can cast it (`CrossingTroll.can_fish`).

## Reference games
- Shattered Pixel Dungeon, `Dungeon.java` / `Guidebook` pages and `GameScene.flashForDocument()`: a page flashes when it first matters and never blocks play. Borrowed: one thing at a time, when it matters.
- Brogue CE, `flavorMessage()` and `updateFlavorText()` (`IO.c`): a line under the map says what you stand on, in the same place every time, and gives way to real messages. Same place, same idea.
- DCSS, `hints.cc` (`learned_something_new()`): each hint is marked as given and does not return. Borrowed: `told` and `learned`.
- Don't Starve Together (wiki: Boats, Oar, Mast, Steering Wheel): a boat gives each of the crew a thing to stand at, and the thing is large and looks like what it does. Our deck is six tiles, so the mark is small; the ring makes up for it while it matters.
