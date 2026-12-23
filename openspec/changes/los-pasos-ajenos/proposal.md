## Why

This is a game about hiding from soldiers who walk, and none of them has feet. A squad crosses the sand two tiles from your bush and the only steps in the game are your own. Friends and companions glide beside you just as quietly. And when a player lies down to sleep, for the longest stretch of the night, nothing says that anybody is asleep.

## What Changes

- **Soldiers have boots**: a heavy step for each stride, up to 13 tiles away, from their side, so a player in a bush can hear the squad come and go.
- **Friends and companions have feet**: a teammate's and a companion's step on the ground they are on, softer than your own, up to 8 tiles away.
- **Whoever sleeps snores**: each sleeper after a while and then now and then, every one at their own pitch. A whole raft crew asleep is a small choir.
- **The dead friend who came back as a crab** has feet too, seven of them by the sound, and tells the jokes with their own instrument, much higher.
- Three new sounds with ten takes, all synthesised here.

## Impact

- Specs: `audio`.
- Code: `game/scripts/audio/company_sounds.gd` and its numbers (new, one a peer beside `GuardSounds`). Nothing in the simulation changes: what guards hear is still `StepNoise`'s.
