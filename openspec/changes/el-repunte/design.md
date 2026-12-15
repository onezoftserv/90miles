# el-repunte: design

## D1. One more thing WorldSounds reads

`WorldSounds` (el-griterio D1) already reads, each frame, state this peer holds and seeds on first sight. It now also reads the island's `TideKeeper` (`TideKeeper.of(session)`): `low`, `king`, `bar_step` and `surge_level`. A keeper it has not seen before (a new island) only seeds. These fields are written on every peer from the shared clock, the run flag, the host's bar steps (`receive_bar_step`) or the synced sky, so every peer hears the same tide. No RPC is added and the keeper is not edited.

## D2. Placement

The turn is placed (la-bulla's `CreatureSoundTuning.placement`) at the cell nearest the listener among `TideKeeper.band`, `chamber`, `rim` and `pools` (`WorldSounds.tidal_cells`); the king tide at the nearest of `TideKeeper.flood`. The last tide's steps and the hurricane's surge are played unplaced. The chamber splash plays unplaced, like the swell's swept splash.

## D3. The sounds

`tide_flood`: a low brown-noise swell that grows over a second, a hiss with a slow tremolo (laps) and three small wash-ups that grow. `tide_ebb`: a hiss that falls away over two seconds with a short low rumble, four falling gurgles and three drips. `tide_surge`: a heavy brown-noise rush that builds and spills, a rising sub tone and a long wash. Bank levels sit on their tier targets (`tools/audio/mix.py --report`).

## Reference games

- **Shattered Pixel Dungeon**: water is a terrain with a step sound (`Assets.Sounds.WATER`); levels have no tide. Borrowed: nothing beyond a water sound tied to the ground it comes from.
- **DCSS**: the Shoals' tide (`dgn-shoals.cc`) moves water over the level's land on a timer and is told only by the changing map and messages, with no sound file. Borrowed: one cue as the water turns, not a constant loop. Rejected: a text message (the band's drawing already tells it).
- **Brogue CE**: has no sound; its flooding traps are told by drawing and the message log alone. Nothing borrowed.
- **Don't Starve Together**: in its sea content the waves and the shore are an ambience bed, and threatening sea events are announced by a rising roar before they land. Borrowed: the rising surge for the sea climbing over land. Rejected: a tide ambience loop (the surf and sea beds already play).
