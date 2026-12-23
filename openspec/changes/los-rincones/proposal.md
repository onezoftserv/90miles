## Why

The review of every sound left a list of small things, each worth a second of silence somewhere. A reef that crackles with life is as quiet as sand. Inside the wreck one hears the beach. The lighthouse, the quarry, the unfinished hotel and the family's porch look like places and sound like nothing. A cup of water is ready, a trap is full, the plane's box hits the sand, somebody reaches the top of the tower: no sound. A camp piece that a player takes down dies with the sound of an animal.

Whole runs written down showed what repeats: a build is the same knock up to thirty times in a row, and an open wound sounds its alarm once a second, 165 times in one run.

## What Changes

- **Places have their own air**: the crackle of the reef flats, the iron of the wreck (with the surf outside its plates), the river on the island that has one, the secret cay where no compass settles, the wind across the lighthouse, pebbles in the quarry, a loose door in the hotel, a rocking chair on the family's porch, bees in the old garden.
- **What works by itself is heard**: a cup ready in the still or the rain catcher, a trap that filled, the plane's box as it lands.
- **People**: the view from the tower, a hat or fins going on and off, the patrol's crew splashing about while they swim, and the name of the next act.
- **What comes apart sounds like a thing**: nails and boards when a player takes something down, wood and water when the hurricane takes it.
- **A long job is not one knock**: a build and a raft job are sawn, knocked and nailed by turns.
- **An open wound is heard every 12 seconds**, not every second.
- **What got lost comes up a tier**: steps on a raft's planks and the turtle's sigh, found by mixing whole runs as the game does (`tools/audio/run_mix.py`, new).
- 18 new sounds, all synthesised here.

## Impact

- Specs: `audio`, `art-pass`.
- Code: `game/scripts/audio/corner_sounds.gd` and its numbers (new, one a peer beside `CompanySounds`); `PlaceBed.only_on` and `MonteTuning.surf_shares`; `DeathPuff.of_thing`; `WorkFxRow.phrase`; `HurtCueTuning.drain_sound_gap_s`. Five places name a voice in their data. Nothing in the simulation changes.
