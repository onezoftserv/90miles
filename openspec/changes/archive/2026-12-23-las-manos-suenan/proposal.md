## Why

Players spend most of a run with their hands on something, and the hands are nearly mute. Nailing a wreck back together takes a minute of silence. So do digging a grave, bailing a boat and holding a line in the surf. A tool that breaks just is not there any more, and the player finds out when they swing it. A full bag refuses with a line of small text. Eating makes no sound, in a game about hunger. A teammate who dives is gone without a splash.

## What Changes

- **Repairs sound like their tools**: a hammer on wrecks, cars and generators, a saw on oars, rags pushed into seams, sand for pits, graves and caves. Each has several takes.
- **Holds that throw no chips** are heard too: bailing by the scoop, tying ropes, the net going out, the spear going in, a knock on wood when a dig finds something, a chest's lid, water poured.
- **What the bag knows**: a tool wearing out, a thing set down or handed over, no room for one more, a fish landed and a try that brought up nothing.
- **What a use is**: eating, drinking, bandaging, taking apart, mixing, opening.
- **Bodies**: anybody going under and coming up for air, anybody lying down.
- **Around**: a heavy find lifted, dragged and dropped, a branch cut in the mangrove, a flare, a net over an animal, a hat the wind takes, the maracas, a wall coming down, and the dominoes lock.
- A step done on a boat being repaired sounds like a job done; it used to munch.
- 33 new sounds, all synthesised here.

## Impact

- Specs: `audio`.
- Code: `game/scripts/audio/hand_sounds.gd`, `hand_sound_tuning.gd` and `hold_sound.gd` (new, one a peer beside `IslandSounds`), `creature_sounds.gd`; a signal on `WornWatch` and a reader on `LightKeeper`; the work rows, the noises that have a sound, the bank, the mix and `tools/audio/sounds.json`. Nothing in the simulation changes.
