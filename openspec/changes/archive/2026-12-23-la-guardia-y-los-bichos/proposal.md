## Why

The game is about hiding from soldiers, and the soldiers are silent. One sees you and runs, and only the music knows. The eye that fills over your head, the most watched thing on the screen while it fills, has no sound. Handcuffs close without a click. The patrol boat plays the same squawk when it has seen you and when it reads out the hour. The animals are uneven: some have a good voice and others borrow. A crab that gives up, a nest that wakes and a colony of birds that grumbles all rattle like the broken compass. The crocodile rises with the moray's sound. The shark's bite has a sound that nobody ever heard, because its strike and its retreat fall in the same tick. Three animals are mute.

## What Changes

- **The hunt is heard**: a soldier's whistle as he runs, the eye filling (a nervous string that grows with it), stepping into cover while a guard is about, and the relief when they lose you.
- **Caught and free**: handcuffs, for anybody they take, and two bright notes for anybody who gets away.
- **The patrol's call says what it is**: three excited barks when it has seen somebody, two bored syllables for the rest.
- **The ones who watch**: the informer and the lady of the committee bang a saucepan, and the inspector whistles.
- **Every animal has a voice of its own**: the crocodile and El Viejo, the feral dogs' howl and the breath before one darts, the stray that takes to you, the crab nest, the colony (and its babble at rest), the crabs of the raid marching to a lazy conga, a crab that gives up, the gull that laughs at whoever it robbed, the pelican and the wings that hang over a line, the small bush bird, the booby, the manchineel's sap, and the squeeze of a boa or a crocodile's grip.
- **The shark's strike is heard**, with its fin rising before it.
- The danger music also comes in for the feral dogs' chase, the hammerhead under the raft and whoever is in a grip.
- 26 new sounds, all synthesised here.

## Impact

- Specs: `audio`.
- Code: `game/scripts/audio/guard_sounds.gd` and its numbers (new, one a peer beside `AlarmSounds`); `creature_sounds.gd` (a loop by state, and a sound for one turn from a state to another); `CreatureData.state_loop_ids`; the patrol's two ids in the sound bank; a thief's own sound in `AlarmSoundTuning`. The rest is data in 18 creatures and one place. Nothing in the simulation changes.
