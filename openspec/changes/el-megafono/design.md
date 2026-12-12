# el-megafono: design

## D1. The engine is the patrol motor, read from the pass

`CutterSwell.level(crossing, bank)` is pure, like `PatrolSwell.level`: it reads `CrossingCutter.phase` (the plan's cutter beat, the crossing clock, the synced spot and outcome) and returns the `patrol_motor` loop's level on top of its bank level:

| Phase | Level |
| --- | --- |
| no cutter, in port (a squall), away | 0 |
| called (`lead_s` before the sweep) | from `motor_low_db` to `motor_high_db`, steady in dB over `lead_s` |
| sweep, chase, ram | `motor_high_db` |
| passed, lost | `motor_high_db` falling linearly to 0 over `cutter_fade_s`, from the outcome's time (or the sweep's end on a client that has not heard the host's outcome yet) |

`RunSounds._step_patrol` sets the loop to the louder of the island's boats and the cutter of the crossing this peer rides (`riding()`: a live crossing it is on, not dead). While the cutter is the louder, the loop is panned to `CutterSwell.pan` (`cutter_pan` toward the beat's side, west negative); otherwise to the centre. A pan is only asked for when it changes (`AudioManager.loop_pan`), so an island with no cutter never makes the motor's side bus.

## D2. The loudhailer counts the lines line_for shows

`CutterSwell.hails(crossing)` counts the loudhailer lines started by now, worked out as `CrossingCutter.line_for` works its index out, so the two never disagree on a line's first step:

- the call and the sweep: lines start at `called_at + line_s + k * line_s` (`called_at = beat.time_s - lead_s`), the last one before the spot or the sweep's end, whichever comes first;
- the chase: one more `line_s` after the spot, while the chase still runs.

The count only grows while the pass runs, so `RunSounds` keeps it per crossing in a `ChangeWatch` and plays `loudhailer` on each rise, panned to the cutter's side. The riders' own lines (`warn_start`, `called_*`, `spotted`, `passed`, `lost`) never count. The arrest line (`caught`) comes with the ram, and the ram ends the crossing in the step it comes (`Crossing.catch_all`), so `RunSounds._on_crossing_ended` plays it from the result: a caught result plays the loudhailer and not the arrival. A client whose spot arrives a little late may hear a sweep line the host's riders never saw; it also showed that line, so sound and text agree on each peer.

## D3. The siren

`cutter_siren` is a new one-shot made by `tools/audio/sfx.py` from `tools/audio/sounds.json`: a key-up crackle, then a square wave in a horn speaker's band (high-passed at 520 Hz, low-passed at 3.4 kHz, crushed to 6 bits) sweeping 640 to 1250 Hz, down to 700 and up again, with a triangle an octave under it, 1.4 s. It sits in the mix's alarm tier at its target (-14 dB). `CutterSwell.spotted` turns true when the host's spot reaches this peer; `RunSounds` plays the siren once on that change, panned to the cutter's side, from a second `ChangeWatch`.

## D4. Who hears, and the joiner

Every peer whose player rides the crossing, from state it already holds: the beat is in the plan every rider has, the clock runs on every peer, and the spot and outcome travel in the crossing's play state ("cutter"). The first sight of a crossing only seeds both watches, and on a client every change seeds for `CLIENT_SETTLE_S` (the watches take `RunSounds.settle_s`, like the vessel watch), so a joiner or a fresh launch hears no old line or siren.

## D5. The simulation

Nothing is written, no random number is drawn and no RPC or synced property is added. `test_el_megafono.gd` runs the same pass (a rider standing until the ram) with and without `RunSounds` and compares every step's clock, cutter state, rider state, position, captivity, meters and vessel. The Strait's final crossing places the same `CrossingCutter` (`EstrechoPass`), so it is heard the same way with no code of its own.

## Reference games

- **Don't Starve Together** (wiki pages *Hound/DST*, *Darkness*, *Pirate Raid*; in our own words): a hound wave is announced by growls that grow louder before it arrives, the darkness attacker is preceded by a sound as it starts, and pirate raids are boats that come for players at sea. Borrowed: the threat's sound rising through its warning before it acts (the engine through the call), and a distinct alarm the moment the threat commits (the siren at the spot). Rejected: a spoken character comment as the warning (the riders' lines already show as text, and the loudhailer is the cutter's own voice).
- **Shattered Pixel Dungeon** (`core/src/main/java/com/shatteredpixel/shatteredpixeldungeon/levels/traps/AlarmTrap.java`, `activate()`): the alarm plays one alert sound at the moment the level's mobs are called to the spot. Borrowed: one alarm sound tied to the moment of being found, not a running loop.
- **DCSS** (`crawl-ref/source/shout.cc`, `noisy()` and the `MSGCH_SOUND` "You hear..." messages): a noise has a loudness that ambient noise and distance reduce before it reaches the player. Borrowed: loudness that follows how close the threat is (the call's rise). Rejected: falloff by distance across the sea frame, since the cutter is always within earshot of its own crossing.
- **Brogue CE** (`src/brogue/Combat.c`, `combatMessage` "you hear combat in the distance"): events out of sight are reported as something heard. Borrowed: sound as the tell for what is not on screen yet (the engine and the loudhailer before the cutter shows). Brogue has no audio, so as in sound-pass every cue here also has its line or its beam on screen.
