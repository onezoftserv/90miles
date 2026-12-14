# Design: la-tromba

## Decisions

- **A marked rock, not a new kind.** A waterspout comes down a lane, hits where it overlaps the vessel and cuts swimmers it passes, exactly like a rock. A new beat kind would touch every match over kinds (plans, sync, threats, the lookout, the Strait's pass picker, the run bot); a mark in the unused `extra` keeps all of that and changes only width, hit, call and drawing.
- **"Moving column", "steer perpendicular".** The sea already slides past the fixed raft; paddling moves the raft across lanes. So the column comes down its lane and the answer is to paddle out of it, sideways to its path, which is the bestiary's counter.
- **20 s warning.** The call comes 20 s ahead on the riders' line, naming the side, before the column is drawn on the sea (the sea's lead is shorter). Long enough for a lone rider to untie and paddle three tiles.
- **Only with a squall.** The bestiary ties it to squalls; one in two squally crossings, a little more each stage, rolled last so seeds keep every other beat.
- **60.** The bestiary's number, times the route's hazard factor like a rock.

## Reference games

- DCSS: tornado clouds that move and toss what they touch (`tornado` in `cloud.cc`/`spl-other`). Borrowed: a moving weather column to keep clear of.
- Brogue CE: hazards announced before they arrive (the `DF_` gas vents' warning flash). Borrowed: warn first, then the hazard.
- Shattered Pixel Dungeon: no weather hazards; nothing borrowed.
- Don't Starve Together (wiki page "Waterspout", from Shipwrecked): a moving water column at sea that damages boats it touches. Borrowed only as the idea of a column you steer around; nothing else.
