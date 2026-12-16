# Design: el-generador-suena

## Decisions

### D1. WorldSounds reads the generator, the generator plays nothing
Every placed world sound is read by `WorldSounds` from state the peer already holds (the boatman's motor, the smouldering scrub, the tide); the generator's `state` reaches every client in its state messages. Reading it there keeps the sounds out of the simulation, works for a joiner (the first sight only seeds) and needs no RPC.

### D2. One cough for every change of running
A starting engine coughs before it catches and a dying one coughs as it goes, so one sound serves the start, the stop by hand, the dry tank and the apagón's cut. It is placed like every one-shot (`CreatureSoundTuning.placement`).

### D3. The hum is one loop, the loudest generator's
The audio service holds one player per loop id. Each frame the hum is asked at the level of the loudest running generator that names it (the placement's dB turned to a linear level) and from its side; with none running or none in earshot it is asked for 0 and fades out. On the ambience bus with the other loops: it is a bed under the hotel, not a warning.

### D4. Sounds are the data's, not the class's
The buoy's lamp is also a `Generator` (el-canal-68). A lamp does not hum, so the ids are on `GeneratorData`, empty by default.

## Reference games

`reference/` is not cloned in this checkout. No code, data, number or text is copied from any game; the sounds are synthesized by our own tool.

- **Don't Starve Together** (wiki "Ice Flingomatic", "Winona's Generator"): a machine that runs on fuel is heard while it runs and goes quiet when its fuel is spent. Borrowed: the sound tells the fuel's state.
- **Project Zomboid** (from memory, unverified): a running generator is heard from a distance. Borrowed in spirit only; here no creature or patrol hears it.
