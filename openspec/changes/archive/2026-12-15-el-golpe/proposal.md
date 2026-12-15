# Proposal: el-golpe

## Why

Two follow-ups were left open on combat's look and sound: la-pelea 4.2 ("a swing pose in the player frames: an arc is drawn today") and la-morena 2.1 ("a bite sound and a splash as it sinks"). A swing showed a white arc and a lunge of the body (el-rebote), but nothing of what was swung: a spear and a bare fist looked the same. The moray rose with its bubbles and hiss, then bit in silence. Several art lines in TASKS.md were also stale: the patrol boat's hull frames, the dolphin pod, the moray's frames and the swing sound are on main already.

## What Changes

- **The tool sweeps with the swing.** The host sends what was in hand as the swing began (`show_swing`'s new `weapon_id`), and every peer's `SwingArc` draws that item's icon at the arc's leading edge, turned along it, from above the shoulder through to the end of the sweep. A bare hand draws the arc alone.
- **The moray snaps.** A new generated one-shot `moray_bite` (a jaw snap, then a small splash) plays as the moray sinks after its bite (`state_sound_ids` SINK), in the alarm tier like the shark's lunge.
- **Stale lines closed.** TASKS.md's patrol boat sprite and pod sprite lines, la-morena 2.1 and 2.2, la-pelea 4.1 and 4.2 point at what built them.

## Capabilities

### Modified Capabilities
- `art-pass`: ADDED "A swing shows what is swung".
- `audio`: ADDED "The moray's bite is heard".

## Impact

- Code: `CoopSession.attack_for` and `show_swing` (the weapon id); `SwingArc.weapon`, `weapon_point`.
- Data: `creatures/morena.tres` (SINK sound); `sound_bank.tres`, `assets/audio/sfx/moray_bite.wav`, `tools/audio/sounds.json`, `tools/audio/mix.json`, `License.txt`, `CREDITS.md`.
- Tests: `test_el_golpe.gd`, `test_el_golpe_solo.gd` (1 player, offline, through the shell); re-pinned `test_sound_bank.gd`, `tools/audio/test_sfx.py`, `tools/audio/test_recordings.py`.

## Out of scope

- New body frames for the swing (design.md D1).
