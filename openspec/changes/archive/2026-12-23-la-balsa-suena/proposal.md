## Why

A crossing is where the game is most itself, and most of it is silent. Paddling is what the player does from the beach to the next island, and no paddle is heard. A boat with a motor crosses without one, and so does the 1950s car whose own text says half the cay hears it start. A rock, two sticks, a squall and a waterspout give one same knock. Falling in, being tied down and launching say nothing, and the raft coming apart, the worst moment of a crossing, sounds like a stick hitting it.

One thing is worse than silent. An open leak takes half a point of the hull a second, and `RunSounds` hears any fall as a hit: with two leaks open the game knocks up to eight times a second, shakes the gamepad and writes "Golpe al casco" for as long as the player looks for the hole.

## What Changes

- **`SeaSounds`**, one a peer beside `WorldSounds`, reads the crossing the player rides and plays what the vessel and its riders do: the launch, each stroke of a paddle as the hands pull, a hit by what struck, the raft coming apart, floating again and mended, a leak that opens with a squirt, runs until it is plugged and closes with a pop, and whoever falls in, climbs back, is tied down or let loose.
- **A leak is no longer a hit.** What the open leaks explain is not heard as a knock, on the host or on a client.
- **Each route says what it sounds like**, as data: how it leaves, its voice under way (a motor's loop, two oars, a dolphin that gossips, an old turtle that sighs), what a hit on it is made of, and the step on its deck. The car is tin; planks are planks, and no longer sand.
- The cutter's ram is heard, under its bullhorn. A party carried past its island lands to the same arrival tune, lower and tired.
- 24 new sounds, all synthesised here.

## Impact

- Specs: `audio`.
- Code: `game/scripts/audio/sea_sounds.gd`, `sea_sound_tuning.gd` (new), `run_sounds.gd` (hits leave it), `patrol_cues.gd` (steps aboard), `RouteData` (five fields, in its 16 files), the content validator, the work tells (plugging and lashing the wreck tick), the sound bank, the mix, `tools/audio/sounds.json`. Nothing in the simulation changes.
