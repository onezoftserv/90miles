## Why

Much came into the game this week, and some of it says nothing. A fire of one's own draws the squad away and nobody watches the sea: that is the best news a launch can have, and it stands on the notice row in silence. When the squad comes back the ear is even told the all-clear, just as the sea stops being open. The same all-clear rings while the boat rows a friend away. A whole party on the ground has up to a minute and a half to drink a cup and hears nothing. The motor that four hands dragged along the beach goes aboard without a sound. And at sea people have nine times as many lines as before, and no voice, while everybody ashore speaks with an instrument.

## What Changes

- **The sea left open** by a guard drawn away is heard, a breath after the alarm that sent them. When it is watched again that is heard too, in place of the all-clear.
- **A friend rowed off** is a muted horn and oars that go away, in place of the all-clear.
- **A whole party on the ground** hears its seconds run, softly, and loudly at the end.
- **The heavy find** is heard lifted aboard before the raft goes.
- **The last of a kind** on the summary (every cay, every way off, every oficio landed) is the big prize. An ending nobody has read and a cay nobody has seen say no. A keepsake whose record the run has just completed is heard, softly.
- **People at sea speak** with an instrument, from where they are: the fisherman of channel 68, the other raft, and a castaway once he has words of his own.
- **What a dead friend's crab puts down** is heard, and in the lobby **the host's phone** that goes to another app, and that it is back.
- Three new sounds, all synthesised here. The rest is said with sounds the game had.

## Impact

- Specs: `audio`.
- Code: `GuardWord`, new, which `RunSounds` asks what the patrol's news is to the ear; `AlarmSounds`, `HandSounds`, `SeaSigns`, `CompanySounds`, `MenuSounds` and their numbers; `RunPrize.completes`; `Recuerdos.completed()` and `RecuerdosKeeper.completed()`, split out of what draws the goals page. Three local signals at places that already run on every peer: `LureWatch.told`, `Humareda.told` and `HeavyLoads.went_aboard`. `CrossingHud.shown_line` keeps the line on show. Data in two encounters and in `estrecho_tuning.tres`. Nothing in the simulation changes and nothing new is sent.
