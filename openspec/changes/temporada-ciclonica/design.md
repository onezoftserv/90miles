# Design: Temporada ciclónica

## Context

Read against main at `7106203d` on 2026-12-23; the facts with files and lines are in `/mnt/project-files/v2-specs/medidas/facts/claws.md`, second part, and the try of the rule in `v2-specs/medidas/tries/temporada.md`.

- **A squall is not rolled.** A hidden pressure brings it (`scripts/world/squall_pressure.gd`, `resources/squall_pressure.tres`): felt 90 s before it is warned, warned 60 s before it falls, 120 s long, then 180 s of rest. Two hundred numbers of 40 minutes have 2.0 of them today, the first at 14 to 18 minutes. At a rise of 1.0 they have 5.0, the first at 6.3 to 7 and the rest 7.3 to 8.2 apart, with a quarter of the time under rain.
- **On land it is a gift.** Boats and planes stay in, nobody sees a launch, a catcher fills three cups, 25 kinds of things are laid again, coconuts fall. Against it: an uncovered fire is out in 5 s.
- **Its own card asks for a rope that does not exist:** "Amarra la balsa y busca refugio." A raft can be tied on the storm key only (`Raft._ties_open`), and nothing happens to one anywhere else.
- **The one the sky has promised never comes at sea.** `CrossingPlan.roll` asks if a squall is warned or falling, and rolls one of its own if not. One that is felt, the state in which the player's knee aches, counts as none. More frequent squalls would leave that hole where it hurts: whoever hears the knee and launches is safe.
- **`storm_damage(loss, floor)`** and `tied` exist on the raft, for the hurricane. The raft has one job at a time: a mend somebody left half fed refuses any other.
- **Rope is not scarce.** Of the careful bot's 40 trips an island chain lays 24 ropes in the middle, takes 12 and leaves the rest lying. A mend gives back 35 for a rope and a stick, in ten seconds.

- **On the first island the raft is not up yet:** in 19 of 20 trips the first squall fell before it was built. So that night shows the rain, and the rule about the raft is met on island 2 or 3.

## Goals / Non-Goals

**Goals:** a sky that asks something every seven minutes; three answers with a price each; the oldest reflex of anybody who has lived through a season; more of what the rain gives, because the loss is only fair beside it.

**Non-Goals:** more hurricanes; stronger squalls; more of the crossing's own (raising their chance punishes the one who waited for a clear sky); harm to boats, camps or people on land; wind that moves things.

## Decisions

- **D1. The raft is what is at stake.** It is the only thing on an island one can neither carry nor hide. A squall at sea takes 30, and so does one on the beach from whoever left it loose: one number for both, a little less than a mend gives back. Fifty was the first idea, a mend and a half, so that forgetting would cost clearly more than remembering; tried, it left the middling bot landing two of ten where it lands four, and thirty left it as it was. What the rope saves is then a stick and seven seconds, and the raft at the one moment when a mend is not on hand; shrugging is an answer too. There are three better ones, and each has its price: the walk back with the rope; the sea, with the squall on top and the guard still out by day (the boats go to port only when the rain falls); or standing by the raft for the first drops, to leave in the rain with nobody watching.
- **D2. Never below 30.** A launch asks for 30. A raft that was fit to leave stays fit to leave; one that was not, loses nothing. Nobody is stranded by the weather.
- **D3. One rope.** Two, as for the hurricane, is most of a mend, and with a squall on every island it would be the only thing rope is for. One rope is no price either: the price is being at the raft in those two and a half minutes. On the storm key it is one too while this is on: two prices for one job is one line too many.
- **D4. A tie lasts until the raft sails.** Tying again for each squall would be a chore. What makes one stay is dear enough: the norte grows with it.
- **D5. Tied from when it is felt**, not before: a clear sky has nothing to tie for, and the job would sit in the raft's list all game long. Two seconds before the rain falls it is late, as with the hurricane. The tie closes a mend that somebody left half fed, for the only rope of the island may be inside it.
- **D6. What is felt goes along.** `WeatherCycle.breaks_in_s()` (new; it hands on `SquallPressure.breaks_in_s`, which the code has: the seconds until the squall is **warned**, plus what is left of a fog that is warned, for the pressure stands still meanwhile) is read when the plan is made. The plan gets `SQUALL_WARN` at that moment and `SQUALL` `warning_lead_s` (60 s) later, both or neither: with the blow alone the sail would give nothing from the first second. The crossing's own roll is thrown and not used. If it does not, the party outran it and it falls on the next beach. Without the medida the hole stays as it is: closing it for everybody moves the numbers of v1, and that is for whoever keeps the difficulty. A box goes to the list.
- **D7. What to do is on the goal row,** and early: while one is coming and the raft is loose, "Amarra la balsa, o zarpa ya". It comes after the player's own fall, "at sea" and the hurricane's steps. By day with a patrol, or while somebody has the raft (`y-la-balsa`), "set off" would send people into the searchlight, so there it asks for the rope alone. A raft at 30 or less loses nothing and wants its mend, so there the row stays what it was.
  A squall over a raft half built says once why nothing happened to it, for that is where nearly everybody meets the first one.
- **D8. The count.** Five squalls with one line ("¡Se cayó el cielo!") is one joke told five times. From the second one each has its own, and by the sixth it has moved in. The pressure's own count misses the squalls a crossing or the Strait rolled, and guests do not have it: the host counts them as they are warned and the number goes with the sky, as the forecast does. The lines about the guard and about launching inform, so they stay, once a run each: the first two islands always have a patrol, and with those lines every time "Turbonada número dos" would never be heard there.
- **D9. The bot** ties when it has the rope and a squall is felt, goes if the raft is ready and the crossing is long enough to outrun it, builds a catcher when it has a tarp and four pieces of driftwood, and otherwise waits. `--medidas=temporada`. Without the catcher its numbers say more about the bot than about the rule.

### Numbers

For the Duet chat (the merge does not wait): the rise (1.0), the loss (30), its floor (30), one rope.

Tried in a copy of the game with the run bot, alone (`v2-specs/medidas/tries/temporada.md`), each run number against itself without the medida:

| | Careful | Today | Middling | Today |
| --- | --- | --- | --- | --- |
| Only more squalls | 14 of 20 | 16 | 5 of 10 | 4 |
| **30, one rope, the felt squall goes along** | **13 of 20** | 16 | **7 of 20** | 7 |
| The same with 50 | 12 of 20 | 16 | 2 of 10 | 4 |
| Half of what the raft has, two ropes | 9 of 20 | 16 | 1 of 10 | 4 |
| 15 and two ropes | 5 of 10 | 8 | | |
| The chosen one, by a bot that never waits for the sky | 7 of 10 | 8 | | |

A little harder and mostly longer: fifty minutes against forty-one, nearly all of it waiting for the rain to pass, which is thirst and hunger. In a trip 2.4 squalls found the raft tied and 1.4 loose. The price of the rope is what decides: at two the bot tied 29 times of 100, at one 63. Leaving is a real answer, for whoever went under any sky did no worse than whoever waited; that is why the goal says "o zarpa ya". Grade 2, and it goes on Saturdays.

What the knee gives, over 120 seas for each second: from the first island whoever leaves within a minute of it meets no squall at sea, and from the fourth within half a minute; with it warned, everybody does. Today it is 14 and 22 of 100 at any of those seconds, felt or not.

## References

- **Shattered Pixel Dungeon** (`Challenges.DARKNESS`, `RegularLevel.java`): a rule that takes the light and lays torches. Borrowed: it takes and it gives. Rejected: a permanent state; this one comes and goes, with a clear sky between.
- **Brogue CE** (`updateEnvironment` and the gases and floods of `Time.c`): an environment that turns on the player for a while, with a warning on the map. Borrowed: that what warns is the place. Rejected: that it can kill by itself.
- **DCSS** (the clouds and tides of the Shoals, `dgn-shoals.cc`): a tide that comes in and goes out by its own clock, whoever is there. Borrowed: regular enough to plan by.
- **Don't Starve Together** (wiki [Rain/DST](https://dontstarve.wiki.gg/wiki/Rain/DST), [Seasons](https://dontstarve.wiki.gg/wiki/Seasons)): a season chosen in the world's settings, longer, shorter or none; rain that puts out fires and wets what one carries. Borrowed: "more of one season" as a way to play, which is the most used of theirs. Rejected: wet things.

## Risks / Trade-offs

- **It may be easier than the game** for somebody with a rain catcher. It is why the raft pays. The bot of the try had none; with three free cups a squall in its place no run was lost to thirst, and it landed as many. The build measures it with one.
- **A quarter of the time under rain** is a quarter of the time with no candle to cook or boil on. Roofs and catchers are worth more; the hotel and the family's house, much more.
- **Fewer fogs and heat waves,** because nothing else is rolled while a squall is warned or falls.
