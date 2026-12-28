# Design

## Decisions
- **The code follows the text for the dolphins.** The route's price is 75 energy, a dawn and clear weather, and what it buys, in the libreta, on its card and in its own spec, is a sea with no shark. The plan already had none and the tiger stayed away; only the creatures that ride along were rolled without asking the route. The rule reads the route's own number (`shark_multiplier` 0), so a new route with none gets it too. The rest of the sea rides along as before: the whale, the bloom, the birds.
- **A roof is still what the game says where there is one.** "In the shade" would be shorter and would send people under the palms, which give none by the rules; that is why the words said "a roof" to begin with. So the words follow the island: `TerrainQuery.shade_kind()` says whether it has a roof, only mangroves, only the beached car, only a pit, or nothing. The roof goes first even when a root is nearer, because it is the one that also keeps the rain off.
- **It is looked for once.** Reading a whole island takes 5 to 8 thousandths of a second where there is no roof to find, and the hint is asked four times a second, so the answer is kept for as long as the ground is the same. Only a pit comes and goes, and that is asked each time.
- **With no shade there is no hint.** The last bar has none on any run; the blue hole and the yachts have none unless the run stands a roof there (the bus stop, the bad-weather hut, the rental shack, the club's shed), and then it is a roof like any other.
- **The heat's own lines** had a set for an island with no shade, and among the mangroves the usual ones played, most of which name a roof. They now go by the roof. A burn's lines name none, and those of somebody who bleeds ask for shade, which roots give, so both go by the shade as before.
- **"Saved up to here" stays owed.** The clock of the evening is not started again when the line is not said, so the next island says it if the file is free by then.
- **The hurricane.** `StormExposure` asks only for a roof or a dry pit, and the wind pushes whoever lies down as much as whoever stands. The lines are read by whoever talks to a companion, mostly while both wait under a roof, so an order to come in would be to do what is done: each says where to be, with the joke that was theirs or one of the same trade.
- **Caridad.** Her lamp can be lit that same night. The lighthouse without power is true on every night of every run.
- **Read cold.** A Cuban and somebody who only reads English read the new lines without the reasons.

## Solo
Everything here is met with exactly 1 player, offline; the tests are of one. With a friend the only new thing is the line that says how to join them in the shade.

## Reference games
From memory: no source or wiki page was read again for this one.
- Brogue CE and DCSS describe a monster or a terrain from the same data the rules read, so the description cannot fall behind. Borrowed where it was cheap: the words for the shade ask the ground, and the sharks ask the route. Rejected for the rest: a handwritten joke cannot be put together from numbers.
- Don't Starve Together names a specific danger and lets the player find the shelter. Rejected for the siesta: here a place that looks like shade (a palm) gives none, so the line has to say which one does.
