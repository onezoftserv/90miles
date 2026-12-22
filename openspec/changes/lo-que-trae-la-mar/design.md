# Design: lo-que-trae-la-mar

*Lo que trae la mar*: what the sea brings, which on this trip is mostly trouble and now and then a dolphin.

## Decisions (each with its reason)

- **D1 A reader of its own.** `SeaSounds` plays what the vessel and its riders do; `SeaSigns` plays what comes at them. Both read the crossing every peer already holds, write nothing, and play through one `CueOut`.
- **D2 A danger with a way out is a loop that stops when you take it.** The rock ahead is heard only while `CrossingCourse.hits` says the vessel runs into it, the same rule that words the riders' warning. So a player hears that they have paddled far enough, without reading. It is louder the nearer it is, from its own side.
- **D3 Debris is not called.** Sticks take little and come often. If everything in the water had a warning, none would be one.
- **D4 The lunge comes just before the bite.** The strike lands with a hull knock in the same instant. A fifth of a second of rush before it makes the two read as one thing with a cause. A fin shooed in that fifth is heard doing both, which is what happened.
- **D5 The fin says "uh-oh".** Two low plucked notes, the second a third lower and sagging, as anybody says it. The famous film shark climbs a half step over and over; ours does not, on purpose.
- **D6 Whoever comes by carries their own sound.** The ids are on `EncounterTuning`, so a new encounter needs no code. A mood can put another sight sound in their place: the balseros you robbed do not bang their drum.
- **D7 The line is heard, not read.** The creaks come at a rate that follows the tension at every moment. Faster creaks mean let go. A lone rider can look at the shark and still fish.
- **D8 Night and fog are the bed's.** They have no moment to hook, so they are levels in `RunAmbience`. The horn in the fog is picked by the audio's own dice, never the game's, and nobody ever finds the ship.
- **D9 Florida is a party next door.** Not a fanfare: a bass line through a wall, a car horn, a city's hum. It is the first sound in the game that is not Cuba or the sea. It starts almost at nothing and is full at the shore. The false lights are only heard by the player who sees them, so two riders may disagree about what they hear.
- **D10 The Americans sound new.** Same rules, another engine: smooth, well oiled, with a siren that whoops. The joke is in the difference with the one at home.
- **D11 Fun.** The castaway whistles as one calls a taxi. What sinks says five glugs, the last one almost polite. The fish that gets away leaves a plop.

## Reference games

- **Don't Starve Together** (wiki "Hound/DST", "Guides/Hound Wave Survival Guide"): growls that grow louder announce a wave before anything is seen. Borrowed: the growing loop for the waterspout and the rock. Rejected: a warning that says only that something comes; ours says from where, because here the answer is a direction. (wiki "Sea Fishing Rod"): a line that parts if reeled while the fish pulls. Borrowed: the tension is the whole fight, so it is what is heard.
- **Dungeon Crawl Stone Soup** (`mon-ench.cc`: "You hear a distant and violent thrashing sound." only when the monster is out of sight; `beam.cc`: "You hear a splash."): borrowed, that what cannot be seen is told as a sound, which is the horn in the fog. Rejected: only what is out of sight is heard; here nearly everything is on the screen and there is no time to look at it.
- **Shattered Pixel Dungeon** (`AlarmTrap.java`: `Assets.Sounds.ALERT`; `VaultFinalRoom.java`: `CHARGEUP`): borrowed, one sound that always means "move now". Rejected: the same alert for every danger, since a fin is shooed, a rock is paddled round and a waterspout is fled.
- **Brogue CE** (`Combat.c`: "you hear combat in the distance"; `Items.c`: "You hear a piercing shriek; something must have triggered a nearby alarm."): borrowed, that a line about a sound may say what it probably means, as our written sounds do ("Piedra alante"). Rejected: words alone.

## Solo

A lone rider gets all of it, and needs it most: they paddle, watch, fish and plug alone, and what they are not looking at is now heard.

## Risks

- **Too much at once.** A bad minute can hold a shark, a rock and a leak. The rock's loop is the only new sound that lasts under a danger, it stops by itself, and everything rides under the mix's ceilings.
- **Nobody has listened yet.** The sounds were measured and read as spectrograms by two readers. The owner's demo page gets them.
