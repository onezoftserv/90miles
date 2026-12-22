# Design

## Decisions

- **D1 A bed belongs to a ground, not to an island.** `MonteAmbience` already reads the ground round the listener once a tile walked, so a bed is one more distance out of the same reading. The mangrove's river mouth, the lagoon's hammocks and any island still to come get theirs with no list of islands to keep.
- **D2 The cliff's waves are the surf on another ground**: multiplied by the surf's own fall with distance and turned to the sea's side. An inland cliff is silent.
- **D3 A voice is data on what stands there, and a speaker is where it comes from.** `PlaceSpeaker` plays nothing; `WorldSounds` on each peer reads the speakers of its session, as it reads the generators. A loop joins the generators' table, where the loudest source of a loop wins, so two of a kind never fight over one player.
- **D4 The gaps have their own dice**, like the thunder's (sound-pass D5). Two peers do not hear the bell at the same moment, and it does not matter.
- **D5 Not a noise.** The queue and the wedding do not draw creatures: that would be a rule of the game and a different change.
- **Rejected: the Músico's songs at the wedding.** `SaborMusic` owns those loops and sets them every frame, and hearing one means a Músico is playing with his effects on. The wedding has its own four bars.

## Reference games

- **Brogue CE** has no sound. **DCSS** maps messages to a player's own sound pack and has no places that sound. **Shattered Pixel Dungeon** has a music track a region and one-shots for events (`Assets.Sounds`), with no ambience tied to terrain. Nothing to borrow for the beds; from Shattered, the region's own sound as part of its look, which is the point of this change.
- **Don't Starve Together** (wiki pages *Swamp*, *Pig King*): a biome is known by ear, frogs and tentacles in the marsh, and a place with people is heard before it is seen. Borrowed: both ideas. The pages could not be opened from here, so this is from general knowledge and not checked. No sound, name or number was used.

## Measured

Loudest 50 ms with the bank level: the beds between -25.1 and -24.3 dBFS (target -25), the wedding -21.8 (songs, -21), the bell -18.9 and the tile -17.8 (cues, -18). They were measured and looked at as spectrograms; nobody has listened to them yet.
