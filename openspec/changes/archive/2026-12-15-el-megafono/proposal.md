# el-megafono

## Why

The coast guard cutter (`el-guardacostas`) is the boss of act 1 and comes back as the last pass of the Strait (`el-estrecho`), and it is silent. Its call, its loudhailer and its chase are only text in the crossing's line window and a drawn beam, while the island patrol, a smaller threat, already has a motor that swells before it shows and a loudhailer on each alert (`sound-pass`, `patrol-sounds`). el-guardacostas left it open as task 4.4 and a-bordo as 5.2 ("the cutter's engine and loudhailer sounds"). Worse, a ram ends the crossing with the arrival chime, the sound of landing safe, for a party that has just been taken.

## What changes

- **The engine.** The cutter runs the patrol motor loop the island boats use. Through its call (`lead_s`, 8 s) it rises steadily in dB from the bank's `motor_low_db` to `motor_high_db`, as a patrol boat's horizon warning does; it stays high through the sweep and the chase; after a pass or a loss it fades to silence over a new bank number, `cutter_fade_s` (4 s). The loop takes the louder of the cutter and the island's boats, and while the cutter is the louder it is heard from the cutter's side (new bank number `cutter_pan`, 0.6; west left, east right).
- **The loudhailer.** The existing `loudhailer` one-shot plays on each new line the cutter's loudhailer speaks, exactly the lines `CrossingCutter.line_for` shows: one each `line_s` (3 s) through the call and the sweep after the riders' own call, until the spot or the sweep's end, and the chase's hail `line_s` after the spot. The riders' own lines (the start's warning, the call, "¡Nos vio!", a pass, a loss) never play it.
- **The siren.** A new generated one-shot, `cutter_siren` (a tinny horn-speaker wail, up, down and up, 1.4 s), plays once when the cutter spots the vessel: the chase's tell, paddle for the dark side.
- **The arrest.** The ram ends the crossing in the step it comes, so its arrest line ("Quedan detenidos") is played from the crossing's result: a caught result plays the loudhailer, from the cutter's side, and no longer the arrival chime.
- **Pure reading.** `CutterSwell` (new, `scripts/audio/`) works the level, the count of lines, the spot and the side out of the pass each peer already holds (the plan's cutter beat, the crossing clock, the synced spot and outcome). `RunSounds` plays them. No synced property, RPC, autoload, random number or simulation change; the Strait's final crossing uses the same `CrossingCutter`, so its last pass is heard with no extra code.
- Data: `cutter_siren` in `tools/audio/sounds.json`, the bank, the alarm tier of `tools/audio/mix.json` (at its target, -14 dB), `assets/audio/sfx/License.txt` and `CREDITS.md`; `cutter_fade_s` and `cutter_pan` in `SoundBank` and `sound_bank.tres`.

No player-facing text.

## Solo

Everything is heard by the peer whose player rides the crossing, from state that peer holds, so one offline player hears all of it and nothing needs a teammate. `test_el_megafono_solo.gd` launches the raft from the coast cay through the real shell with exactly 1 player, offline: ignoring the cutter, they hear the engine from its side, every loudhailer line, the siren once and the arrest, never the arrival; tied down, they hear the sweep's lines, no siren, and the engine fade after the light passes.

## Calls made

1. **The same motor as the island patrol, not a new engine sound.** It is the same coast guard and the same kind of boat; the loop already sits in the cue tier of the mix, and two motors never run at once (the island boats are not at sea).
2. **A siren only at the spot.** One sound for the one moment the riders must act differently (paddle for the dark side before the ram). A horn on every sweep line was rejected: the loudhailer already marks them, and the siren would stop meaning "seen".
3. **The arrest line comes from the result, not the line count.** The ram finishes the crossing in the same step, so a peer reading the pass never sees a frame with the outcome and a live crossing; the host's result reaches every rider, so every rider hears it once. A captive hears no arrival chime.
4. **No distance falloff across the sea frame.** The cutter is always within earshot of its own crossing; the rise through the call is the "it is coming" cue, the side is the "from where" cue.
5. **Heard only while riding.** A peer on another crossing, or dead and spectating, hears nothing of it, as `RunSounds` already does for a raft hit.
