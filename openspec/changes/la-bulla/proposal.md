# la-bulla

## Why

Most of what was built on 2026-12-10 and 2026-12-11 is silent. A swing makes no sound, a struck crab or shark makes none, the moray rises out of its hole without a bubble, the tiger shark's boss bar appears with no sting, the jellyfish stings in silence, the dolphins and the fishing boat show up off the beach without a call, the turtle's net is cut and she eats without a sound, and the raft locker and stove, the Recuerdos page and the run summary make none either. Sound is the cheapest tell a real-time game has, and Don't Starve Together leans on it for every creature (see design.md).

## What changes

- **Creature voices are data.** `CreatureData` gains a "Sounds" group: `hurt_sound_id` (as its synced `hit_serial` grows), `windup_sound_id` (as its synced `windup` starts), `death_sound_id` (where it died) and `state_sound_ids` (its brain's state name -> a sound as it turns to that state). Adding a creature's voice never edits a script.
- **`CreatureSounds`**, one per peer under the HUD beside `RunSounds` and `PatrolCues`, reads state this peer already holds and plays each cue placed (`AudioManager.play_sfx_at`): louder near the local player, from their side, nothing beyond 22 tiles. It also plays a whoosh for every `SwingArc`, a poof for every `DeathPuff` (plus the dead creature's own death sound), a sting when a boss bar first shows and a roar when the boss turns enraged, a call when a sighting's carrier shows (dolphins, fishing boat), the turtle's net cut and each fish she eats, and a raft stove catching.
- **Menus and panels:** the raft locker creaks open; the Recuerdos page turns as it opens and chimes on a keepsake or boost chosen; the run summary's page turns as it opens.
- **23 generated one-shots** in `tools/audio/sounds.json`, rendered by `tools/audio/sfx.py` (own work, like the other generated sounds): `hit_flesh`, `hit_shell`, `hit_fish`, `creature_death`, `swing`, `crab_click`, `shark_lunge`, `moray_rise`, `jelly_sting`, `picua_dart`, `gull_squawk`, `hutia_squeak`, `boss_sting`, `boss_rage`, `big_splash`, `dolphin_chatter`, `boat_horn`, `net_cut`, `munch`, `fire_light`, `locker_open`, `page_turn`, `keepsake_pick`.
- Numbers and non-creature ids in `game/resources/creature_sounds.tres` (`CreatureSoundTuning`).

Client-side sound only: no synced property, RPC, autoload or simulation change. No route logic file is touched (the sightings are only read). No player-facing text.

## Solo

Every cue reads only what one peer already holds, so one offline player hears all of them; nothing needs a teammate. `test_creature_sounds_solo.gd` runs them from the shell with exactly 1 player, offline.

## Calls made

1. **Generated sounds, not recordings.** The cloud proxy blocks freesound.org and every CC0 recording so far needed an owner upload; the brief allows procedural sounds. These are sfxr-style and rough, like the rest of the generated set, and swap for recordings the same way (`sound-pass-recordings` steps).
2. **A killing blow plays the puff and the death sound, not a hit.** The creature is freed in the same frame its `hit_serial` grows, so no peer reads the last hit; the puff is the louder, clearer tell anyway.
3. **The death sound is matched by place and time.** `DeathPuff` carries no creature, and changing the RPC that draws it would touch `coop_session.gd`, which another thread is editing. A creature that vanished within 24 px and 1 s of a puff is the one that died there.
4. **The boss sting and roar are not placed.** They belong to the bar at the top of the screen, which only shows within 18 tiles anyway.
5. **No turtle sighting call.** Vieja is tangled in a net on the beach and shows from the start; her care (net cut, each fish) is what is heard.
6. **The guard and the squad get nothing new here.** They already have the motor, the loudhailer and the landing oars (patrol-sounds).
