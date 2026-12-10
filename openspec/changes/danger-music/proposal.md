# Proposal: danger-music

## Why

The game has no music, and nothing in the sound tells a player that the calm is over. A crab that turns on you, the raid marching out of its nest, soldiers on the beach and a fin beside the raft all sound like the sea and the night they happen in. The study's "Danger music" row (wave 2: "a real threat engaging changes the music; a patrol-distance layer merges in") asks for the switch now, before Milestone G brings the music itself: a state machine that knows when a threat is engaged, so whatever is composed later only has to be dropped into the sound bank.

## What Changes

- **A danger state per player, worked out on each peer.** `DangerMusic` (one per peer, under the HUD beside `RunSounds`) reads what the host already syncs and decides whether a real threat is engaged on this peer's own player:
  - a creature in a listed state within 7 tiles (a crab chasing or pinching, a raider pinching, a shark circling or striking, a soldier chasing);
  - a creature in a listed state anywhere on the island (a raid wave marching, stealing or holding; a patrol boat on alert, searching or chasing; soldiers ashore searching, walking, chasing or escorting);
  - at sea, a warned shark fin that was not shooed, until 2 s after its strike.
  Warnings are not threats: the raid gathered at its nest, the boat on its lap or on the horizon and the dinghy rowing in keep their own cues.
- **It holds.** A threat must last 0.4 s to start the danger; the danger plays at least 8 s and ends only after 10 s with no threat; calm lasts at least 3 s. A creature that started the danger keeps it out to 11 tiles (not 7), so stepping back and forth across the edge changes nothing.
- **A patrol layer.** A second stem follows the nearest patrol boat in four steps: growing to half over its horizon warning, by distance while it is in sight (silent at 30 tiles, full at 8), full while its squad's dinghy is out. A step changes only when the level is a quarter of a step past the edge. Under the danger stem it drops to 0.6. No patrol layer at sea.
- **Two stems, generated.** `music_danger` (two bars at 120 of our own pattern in A minor: a low anticipated bass, a broken chord, two sticks, a shaker) and `music_patrol` (a low held fifth that breathes over a slow double drum beat), 4 s loops made by `tools/audio/sfx.py` from `tools/audio/sounds.json`. They are placeholders for Milestone G's music and quote no song.
- **`AudioManager.set_music_level(id, level)`**: like `set_loop_level`, but a stem the bank does not list is silent and warns nobody, and every request is reported (`music_level_set`). `calm_id` is empty today; a calm bed added to the bank and named there plays whenever there is no danger.
- **All numbers and the list of threat states are data**: `game/resources/danger_music_tuning.tres`. A state is named "<Behavior>.<STATE>" (the brain's own names), so a new creature needs a line, not a script.

## Solo

Everything is one peer reading its own player: a solo player offline hears the same switch from the same state (`test_danger_music_solo.gd`, `test_danger_music_crossing.gd`, each with exactly 1 player). No rule needs a teammate. In co-op each peer decides for its own player, so a player fishing across the island does not hear the chase of another, but both hear an island-wide threat.

## Calls made without the owner (review after playing)

1. **Per player, not per party.** The near threats are judged against this peer's own player. One shared danger for the whole party would be one more line in the tuning's island-wide list.
2. **The stems are on the Ambiente bus.** There is no Música bus and no music volume setting yet; both belong with Milestone G's settings.
3. **The danger starts when a threat is engaged, not when the player hits something.** The study says "hits or is hit"; the creature states cover being chased and bitten, and there is no synced "the player attacked" state to read without adding one.
4. **No bigger track for the hurricane and the last crossing** (the study's second sentence). That is a composition, for Milestone G.
5. **The placeholder stems are synthesized.** They read as tension, not as son montuno; a real recording replaces them by editing the bank.
