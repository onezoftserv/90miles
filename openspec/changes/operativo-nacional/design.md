# Design: Operativo nacional

## Context

Read against main at `7106203d` on 2026-12-23; the facts with files and lines are in `/mnt/project-files/v2-specs/medidas/facts/law.md`, section 1, and the try of the rule in `v2-specs/medidas/tries/operativo.md`.

- **Who has a patrol** is three spawn rules of `resources/creatures/patrol_boat.tres`, matched by chain family. The third is the one of the mangrove, the reef and the rocky key, at a chance of 0.3. The lighthouse, the storm key, the shipwreck and the last bar match none. Over 400 numbers a trip has 2.6 patrolled islands of its 6; with this, 5.
- **What a patrol costs** is waiting. A boat sees every launch at dawn, by day and at dusk, also from beyond the horizon (`LaunchSight._sees`): 420 of the 720 s of a day. The bot stays 429 s on an island with a boat and 112 s on one without.
- **On the shipwreck it does not work.** Round the yachts no boat finds a way (`PatrolLoop.build`, 0 of 8), so it would never come and still forbid every launch; round the freighter its squad finds nowhere to land.
- **There are two hotels.** The half-built one (`hotel`) is a face of the storm key, and gets a patrol with the rest of its family. The all-inclusive of island 2 (`veintiseis_palmas`, "What a face leaves out" of `veintiseis-palmas`) has none by its own spec: it has a guard of its own.
- **`soltar-no-es-llevar`** left room for this: `RunKind.carries_on`, and Rodríguez's lines about the fuel being rationed.
- A boat at anchor (`PatrolRoute.State.ANCHORED`, of `el-chapuzon`) is already in sight, still, silent and watching nothing, and as it weighs anchor its crew's swim is over for good.
- **When a raft is up.** Of 40 trips of the careful bot the first raft stood at 395 s at the earliest (19:10) and at 525 s in the middle; a veteran's at 308 s (16:16) at best. From the second island on, with a raft that only wants mending, it is a matter of the first hour ashore.

## Goals / Non-Goals

**Goals:** a patrol on nearly every island that makes a day something to plan and not something to lie through; a rule met on the first beach; one joke that is also the way out.

**Non-Goals:** more boats on an island that has them; a boat on the wreck; going aboard a boat that is dry; robbing its fuel; a guard on foot without fuel; the American cutter or the Cuban one at sea, which have their own.

## Decisions

- **D1. The fuel is the medida.** "A patrol on every island" alone was tried first: thirteen landings of twenty against sixteen, six minutes more of trip, and all of them lying down. It asks the same of the player for longer, which is the first thing D1 of `las-medidas` says not to do. With a gap by day there is something to do about it: have the raft ready, stand near it, choose between leaving now with what you have or tonight with more. It works on islands 1 and 2 too, so the rule is met on the first beach: that day is a race against the loudspeaker.
- **D2. One hour a day, told beforehand.** A gap nobody announces is luck. Power cuts at home come with a schedule, so this does, over a loudspeaker, with an apology. It is told three times, each where one looks for it: the row at dawn, the strip of the day, the goal once the raft is up. The strip has no digits, so its mark is what turns "las 11 y media" into a place. There are four rows free under the strip, enough for when and not for what, so the mark is a fuel drum lying down whose length is the gap, and the goal row has the game's own can of fuel beside the words.
- **D3. Sixty seconds.** Long enough to get up, walk twenty steps, press and be off; short enough that somebody who was not ready does not get ready in it. The 20 seconds of coughing before it are for whoever forgot. See "Numbers".
- **D4. Between ten and three; on the first day, between four and six.** From the second island on one lands with a raft to mend, and before ten there would be no time for it; after three the night is near and nobody would care. The first day is another thing: no raft is up by three, so a gap at noon would be a show. A quick player's is up at about a quarter past four and night is at eight, so an hour between the two makes the first beach a race one can win. On whole half hours, so it can be said.
- **D5. Worked out, never sent.** `Combustible.tank(run_seed, day, clock) -> FULL, COUGHING, DRY`, with SHA-256 over `<number>|combustible|<day>` as the other decks of v2, and `left_s`. Every peer has the number and the clock. One hour for the day and not for each island: a raft that lands the same day finds the hour it was told. **Who has one** is `Combustible.here(layout) -> bool`, from data alone and the same on every peer: the island is not `off_graph`, its face does not leave out `patrol_boat`, and a spawn rule of `patrol_boat.tres` takes its chain family. The mark, the row at dawn and on landing and the row of the wreck ask this and never the boats that are there: after a capture there are none for 300 s, and a guest furnishes the island before the host's arrive. The goal and the prompt ask `LaunchSight`, as today.
- **D6. A dry boat has a state of its own**, `PatrolRoute.State.DRY`, appended after `ANCHORED` (the state is synced): in sight, not an alert, silent, its clock standing. Left in `LAP` a guest's boat would sail on by its own clock (`PatrolView.runs`); put in `ANCHORED` it could not be told from one that has stopped for a swim, and as the fuel came `Chapuzon` would end that swim for good. `is_in_sight_state`, `PatrolView.runs`, `PatrolSwell` and the danger music read it as they read `ANCHORED`. The tank is asked first in every state but two: `DOCKED`, for the squad's plan, its dinghy and its leaving are moved from there, and `ANCHORED`, whose crew goes on swimming and sees nobody meanwhile. Chase, lock and light are let go; the boat keeps where it stood on its lap. A joiner gets the state with the boat and the time left from the clock. `LaunchSight.seen_in` answers null while the tank is dry, before `busy_elsewhere`: the launch, the prompt, the goal, the wait and the stay's clock all read it. A boat away stays away and starts its horizon warning anew after. What `seen_in` turns false would start the clock of the stay (`stay_s`: the vigilance and the norte), so `CreatureSpawner` holds it in the gap as while one waits for the dark; `PatrolForecast` shows no time, and no row says that they watch the sea again before the fuel comes.
- **D7. The squad on the sand is not of this.** It came by oar, and its boat stays docked until it is back aboard; only then does it run dry, if the minute is not over. It keeps the gap from being a pardon: whoever has soldiers looking for them has to give them the slip first.
- **D8. Whoever lies waiting gets up.** The wait of `la-espera` ends when `Objective.raft_waits` turns false, and it does. Asleep at the pace of 20 the twenty seconds of coughing are one, so the notice as one gets up says what happened. From 12:00 to 15:00 the button gives a siesta and not a wait, raft or no raft, so whoever lay down at 12:10 would sleep through half of the possible hours while whoever lay down at 11:50 got up. So a siesta ends the same way when the raft is built and a boat would see it launch; with no raft built it is not cut.
- **D9. No new boat on islands 1 and 2.** They have theirs. A second one there only makes longer the wait everybody already has.
- **D10. The wreck and the last island.** "The fuel does not stretch that far" is a joke, a reason and the truth of the code at once. Whoever lands on the wreck or on the last island reads it, so nobody thinks the medida broke. At the all-inclusive and on the secret cay nothing is said: the one has its own guard, and nobody goes to the other on purpose. `docs/v2/daily-seeds-challenges.md` had left out the last bar only.
- **D11. No free miles.** More patrols mean more arrests, and an arrest with a good plea was a lift to the next island. With this medida the run does not carry on (`RunKind.carries_on` asks `Medidas.on(&"operativo")`), as in the daily, with the same lines.
- **D12. Nobody left behind in a hurry.** For a minute every screen shouts to leave, and a raft takes whoever stands within five tiles of the one who presses. So in the gap, and only in it, a launch without somebody warns first, with their name. **And one boat more, not two, for a party** on the islands this medida gives a patrol: with the first version four players were taken 36 times against 17, and two trips of six did not end in two hours, because the others stayed to fetch them. `CreatureSpawner` knows it from the roll it throws anyway (over the rule's own chance).
- **D13. What it makes easier is left as it is.** The guard's dinghy and the boat that stops for a swim need a patrol to appear, so their rolls find one nearly twice as often (338 to 631 and 163 to 307 of 400 trips have somewhere to happen). Both come once a trip, and stealing a dinghy from a national operation is the best thing that can happen in one. And the stay that brings the norte does not run while one waits for the dark, as today.
- **D14. `mas-letra-chiquita`'s `visita`** (a heading that sells a patrol drawn off by a fire) keeps the islands it is sold for. Read from the changed rule it would deal every trip's small print again.
- **D15. Caridad's line.** "At night he turns off the searchlight by the cay" is a lie with a patrol that lights it, so her pupil has been transferred. It is one line with a condition (`Medidas.on`, asked by the talk as a run flag the host sets as the run starts, `medida:operativo`).
- **D16. A dry boat is told by its crew.** A still boat with its lamp off is also one that lies in wait, and this one must be laughed at from the beach. So the three on board are seen: one shakes the drum for its last drop, one waits for it with a mug, the sergeant fans himself with his cap, and now and then all three look at the player. Three seconds before the fuel they clap. The boat is drawn from its side while it is dry, whatever way it was going: the end views have nobody on deck, and a boat with no engine lies across the swell. The cough is seen as well as heard, in the game's own pale smoke. And whoever has never seen a patrol boat does not count a dry one as the first, for the line they would say is that by day it watches the water.
- **D17. The bot** knows the hour: an attentive one with its raft at 60 or more goes to it as the engines cough, drinks first if it has to, and leaves in the gap. A novice only leaves in it if it happens to stand there. `--medidas=operativo`.

### Numbers

For the Duet chat (the merge does not wait): the chance (certain), the gap of 60 s, 20 s of warning, between 10:00 and 15:00.

Tried in a copy of the game with the run bot, alone, run numbers 1 to 20, each against itself without the medida (`v2-specs/medidas/tries/operativo.md`). In the copy the hour was one for the whole trip, on the first day too, always between ten and three. Careful / middling:

| | Today | A boat everywhere, no gap | With the gap of 60 s |
| --- | --- | --- | --- |
| Landed, of 20 | 16 / 7 | 13 / 8 | 12 / 8 |
| Minutes of a trip, median | 39 / 46 | 43 / 52 | 39 / 40 |
| Seconds on island 2, median | 287 / 416 | 287 / 416 | 137 / 216 |
| Seconds on islands 3 to 5, median | 120 / 152 | 394 / 461 | 203 / 229 |
| Lowest water of a trip, median | 32 / 25 | 26 / 7 | 28 / 24 |
| Arrests | 2 / 7 | 4 / 5 | 1 / 5 |

Without the gap the rule is a tax, three times the wait on the middle islands. The gap gives most of it back and makes island 2 quicker than today. The careful one lands less and the middling one does not: grade 2, and it goes on Saturdays.

**Why sixty.** On ten numbers, gaps of 30, 60 and 120 s landed 6, 5 and 8, which is noise; what tells is who used them. Of 86 with a boat about and a raft standing 44 were used, nearly half within two seconds of the engine dying and nine of 48 after thirty. Of the 42 let go, 38 had a squall, when the boats are in port anyway. **Water first:** all seven who left in a gap with thirst under 50 died of it. The bot of the build drinks before it goes (D17), and the loudspeaker saying the hour at dawn is what gives a person time to.

**Four together** built their raft so quickly that all five groups were gone from the first beach in its first gap, 136 to 281 s after waking, and one of five landed where two do without it. That is one more reason for the late hour of the first day (D4), which begins at 300 s; it is not measured.

## References

- **Shattered Pixel Dungeon** (`Challenges.SWARM_INTELLIGENCE`, `Mob.processSwarmIntel`): the enemies there call each other, always, on every floor. Borrowed: one rule that holds everywhere. Rejected: more enemies as the whole of a challenge; it is what the first try was.
- **Brogue CE** (`spawnPeriodicHorde` in `Monsters.c`, called from `Time.c`): what hunts you comes on a clock nobody sees. Rejected: the clock is on the screen here, for it is the way out.
- **DCSS** (`TimedMarker` in `dat/dlua/lm_timed.lua`; the portcullis that creaks quicker and quicker in `dat/des/portals/bailey.des`): a door that is open for a while, said aloud as it opens and heard as it closes. Borrowed: the announcement, and an ending one hears coming.
- **Don't Starve Together** (wiki [Nightmare Cycle](https://dontstarve.wiki.gg/wiki/Nightmare_Cycle), [Thulecite Medallion](https://dontstarve.wiki.gg/wiki/Thulecite_Medallion/DST)): a danger with a calm phase and signs of the change, and a thing one makes to know in which phase one is. Borrowed: that the calm is as regular as the danger, and one plans round it. Rejected: that knowing it has to be made first.

## Risks / Trade-offs

- **It may turn out easier than the game** on islands 1 and 2, which today have no gap by day. Measured under "Numbers"; if so the gap shortens there before anything else.
- **A minute is short for four people** who are spread over the island. The twenty of coughing and the goal's count are for them; the bot with four is measured in the build.
- **With the medida off, `Combustible` answers FULL** and nothing asks more of it: one test plays a day of a normal run and compares.
