## Why

The music that a run hears most is the music with the fewest tunes. The danger has one, a conga of 51 seconds: in a run of two novices it went round nearly four times while soldiers searched the island. The patrol's march is the piece that begins most often, nineteen times in a run, and it lasts 35. And every run in the world opens with the same tune on the same beach.

The conga also says less than it could. A squad that pokes the bushes on the other side of the cay had the same music as a shark at one's heels.

## What Changes

- **The danger has two tunes that take turns**: the street conga and, new, a mozambique. A danger that comes back within the minute goes on with the one it had. A new one has the other. In a long danger the band changes tune each time the piece has gone round once.
- **People who look for you are heard on tiptoe**: a guaracha with a creeping bass, a wood block that counts their steps and somebody who yawns. The conga comes in at once when anything is really after somebody near, and goes back on tiptoe a few seconds after nobody runs any more. A boat's light on you is the conga too, and so is a friend whom the guards hold for as long as they can be freed.
- **The patrol has two marches**, by the same turns: the parade ground's and, new, the town band's of a Sunday.
- **The first beach has two mornings**, by turns: each run that is counted in the player's log passes the turn to the other. A run given up on that same beach is not counted, and the next one opens as it did. The two songs of the night take turns in the same way.
- Four new pieces, and no other new sound.

## Impact

- Specs: `audio`.
- Code: `TuneTurns` (new), `DangerMusic` and its tuning, `Vitrola` and its tuning, one question to `Perfil` (`run_number`) and one line of the shell that asks it. `AudioManager` is as it was. Nothing in the simulation, the saves or the network changes.
- Data: four scores and their files, the sound bank, the mix, licences and credits.
- `sound_log.gd`, the tool that writes down what a run of the bot sounds like, lets the audio service run while the tree stands still.
