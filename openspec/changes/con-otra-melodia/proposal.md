## Why

The sea is where a run is most alone, and it has the least music. By day it has one tune and by night another, so every crossing of every run opens with one of the same two. A shark cuts that tune for good: it goes back to its first bar twenty-five seconds after the conga has stopped, and by then the shore is often in sight. The conga itself stays ten seconds after the fin has gone, and one that began on the beach comes along on the raft.

The biggest chase of the sea has no music at all. A patrol boat twenty tiles away has its march, and the coast guard's cutter comes, looks for them and runs after them over the calm tune of the night. Getting away from it, which is the best moment of a crossing, ends in nothing: the motor fades, and one wonders whether it worked.

And while friends arrive in the lobby, for two minutes or for fifteen, the title's tune goes round and round under people who are talking.

## What Changes

- **The sea has two tunes by day and two by night**: a punto of the countryside beside the day's, and a nengón, the old son of the hills, beside the night's. They take turns through a run, and the next run begins with the other one.
- **The calm night ashore has a third song**, a trova. The three go round from one night to the next. Until now nearly every night of a run had the same one.
- **The sea keeps its tune.** A shark comes, the conga plays, the shark goes, and three seconds later the same tune goes on from where it was.
- **What was after them stays behind.** The danger of an island is over as they push off, and that of the sea as they land.
- **The cutter has the march** from its call until it has passed or lost them, and as it loses them the sigh of "Nos perdieron" is heard, as it is ashore.
- **Whoever walks as a crab has the music of the beach**, though the friend they had watched has sailed.
- **The lobby has a tune of its own**, a danzón-chá at a domino table where one chair is still empty. It is long, softer than the title's, and people can talk over it.
- Four new pieces, and no other new sound.

## Impact

- Specs: `audio`. Six new requirements and nine that are brought up to date. Of those nine, one ("The shell's music outlives a run") has its newest text in `a-tono`, two in `que-la-musica-respire` and four in `otra-conga`, which are built and not archived, so those are archived first. `la-mar-con-lo-suyo` shares no requirement with this change.
- Code: `Vitrola`, `DangerMusic`, `DangerState` and the two tunings; one question more in `RunSounds` about the cutter, and in the three listeners that a crab is ashore; the shell's own music (`SoundBank.lobby_music`, `GameShell.play_shell_music`, `SoundWarmer`). `AudioManager` is as it was. Nothing in the simulation, the saves or the network changes.
- Data: four scores and their files, the sound bank, the mix, licences and credits.
- `sound_log.gd`, the tool that writes down what a run of the bot sounds like, counts a listener's seconds as the game's.
