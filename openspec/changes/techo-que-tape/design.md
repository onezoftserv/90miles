# Design

## Decisions
- **A mark on the place, not a new list of roofs.** The car is the only place in the game whose shade has nothing over it, but the next one should need no script: `open_to_sky` sits beside `shade_tiles` and `inside` in the place's data.
- **`is_roofed` stays as it was.** The night's domino table, the grave, the tide's band and the signal fire ask it where they may stand. If the car stopped being "roofed" for them, islands already dealt would move. Only what the weather does changes: `is_indoors` (rain) and `is_sheltered` (wind, harm, bolts). A patrol still loses sight of whoever is by the car, and a fire there still shows no smoke.
- **A flooded roof still shelters.** The rule of the hurricane says a roofed cell keeps the wind off, and it does with the sea on its floor. So the shack stays shelter for whoever is there; the goal just does not send anybody to it while a dry one stands.
- **Nobody is sent out into the storm.** Before the storm the goal moves a player from the shack to the hotel. Once it blows any roof will do: whoever is under one stays, and whoever is out goes to the nearest, sea on its floor or not. The run to the hotel costs more than the water in the shack.
- **A roof lasts, a pit does not.** The surge fills a pit on the beach and wets the shack's back room, behind its roof, and then neither shelters. So the goal holds a player only on a cell that will last: any roofed one once it blows, and before that one the sea leaves dry.
- **The sand the low tide lends counts as the sea's.** It is no ring of the land, and the surge covers it first.
- **The arrow points down.** At the edge of the picture it says which way; over the roof it says which one. It keeps off the windows by the rule it already had. The raft and another way off keep hiding it when they are on the screen: there is one of each, and their prompt names them.
- **Sleeping by the car stays allowed** on an ordinary night, as before, and never while the hurricane blows: nobody lies down in the wind, there or by a fire in the open. The refusal and its line were already those of the wait.
- **Woken by the sea under a roof, the player reads about the water.** "Aquí afuera el viento te lleva" told somebody under a good roof to go and find one, against the goal.

## Solo
The lone player is who was found standing by the car. The same goal is read by each player of a party for their own cell.

## Reference games
- Don't Starve Together (wiki: "Moisture", "Rain"): only a few things keep the rain off and a tree keeps it off in part; the game says so with the drops on the player and nothing else. Borrowed: shade and dry are two things. Rejected: finding it out by getting wet, because here it is a hurricane.
- DCSS names what a place does when it matters (`describe.cc`, the feature descriptions). Borrowed in spirit: the goal names a place that does what the goal says.
- Shattered Pixel Dungeon marks its target on the map with an icon over the thing itself (`TargetHealthIndicator.java`, `CharHealthIndicator.java`). Borrowed: a small mark over the thing meant.
- Brogue CE travels to a place by itself when told (`Movement.c`, `travelRoute`). Rejected: the run for the roof is the fun of it.
