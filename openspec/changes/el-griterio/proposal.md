# el-griterio

## Why

Several things built in waves 2 and 3 still make no sound, and their own changes left the sound open: the swell (golpe-de-mar 5.2), people calling out (comite-del-cayo 4.2, el-inspector 4.2, el-chivato 4.2), the boatman's motor (el-lanchero 4.3), the stray's bark (perro-flaco 4.2), the gull colony's screaming (noisy-nests 4.1), the rite at a memorial (luto 4.1), the smouldering scrub (smouldering-scrub 4.2) and a trade (trade 4.1). TASKS.md lists them as "sounds for swell, tides and people" and "bark, scream, rite, smoke and trade sounds". The tides are left to their own work (PR 247).

## What changes

- **9 generated one-shots** in `tools/audio/sounds.json`, rendered by `tools/audio/sfx.py` (own work, like the other generated sounds): `swell_call`, `swell_crash`, `voice_call`, `motor_catch`, `dog_bark`, `gull_scream`, `rite_bell`, `smoke_crackle`, `trade_done`. Listed in `sound_bank.tres`, `mix.json` (swell in the alarm tier, trade in feedback, the rest as cues), `assets/audio/sfx/License.txt` and `assets/CREDITS.md`.
- **People's voices are data.** `NpcData` gains a "Sounds" group: `call_sound_id` and `call_pitch`. Fefa, Garrido, Eusebio and Yoyo call with `voice_call`, each at their own pitch. An NPC with no call sound stays silent.
- **A creature's voice is data.** `CreatureData` gains `voice_sound_id`, played as its synced `voice_serial` grows; the stray dog barks with it. The gull colony and the fisherman's dog name `gull_scream` and `dog_bark` as their stirred swarm sound, which `CreatureMood` already plays.
- **`WorldSounds`**, one per peer under the HUD beside `CreatureSounds`, reads what this peer already holds and plays: the swell's call as it is called (from its side) and its crash as it lands (plus `big_splash` if this peer was swept); a person's voice as their call is shown; a boatman's motor as it catches; the bell as a flower or the cross is laid at a rite point; the crackle as the scrub starts to smoulder and louder as it flares; and, on this peer's own trade panel, a coin clink for a trade taken or a gift and the existing refuse buzz for any no. Ids and numbers are in `CreatureSoundTuning` ("Crossing" and "People" groups).

Client-side sound only: no synced property, RPC, autoload or simulation change. No player-facing text.

## Solo

Every cue reads only what one peer already holds, so one offline player hears all of them. `test_el_griterio_solo.gd` runs them from the shell with exactly 1 player, offline, and `test_el_griterio_swell_solo.gd` runs a one-rider crossing with a swell.

## Calls made

1. **Generated sounds, not recordings**, for the same reason as la-bulla: they are own work, reproducible, and swap for recordings later.
2. **One voice for everyone, told apart by pitch.** A mumbled call, not words, so it needs no translation; Fefa is highest, Garrido lowest.
3. **Voices are opt-in per person.** Only the four who call out at the player get one now; the others are a data line each.
4. **No sound for the scrub being stamped out, the boatman leaving, or the informer's host-only noise.** A client cannot tell a stamped patch from a burnt-out one, and the other two are not shown to every peer.
5. **A player who joins mid-run may hear one motor or crackle as they arrive**, when the state they are sent lands after the reader's first look. It is one sound, so it is left.
