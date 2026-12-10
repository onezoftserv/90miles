# patrol-sounds

## Why

Two stealth rules are invisible today (DST study, "Engagement review: what to build, in order", rows "Stepped directional warnings" and "Pisadas"):

- When an alert on land docks the patrol boat, its squad rows in and steps ashore with no warning of its own. The player learns where it landed when the soldiers are already walking.
- The boat spots a swimmer or a floater inside a radius, with no beam and no meter, and a diver never. Nothing tells the player how far their own movement carries, so the water rule reads as an unfair instant catch.

## What changes

- **Stepped landing warning.** While a squad rows in, each player hears it close in 4 steps (oars, each louder and a little higher), panned to the side the landing is on, and sees the same thing on the horizon band: the boat chip at the landing's bearing with one more lit pip per step. The steps are fractions of the dinghy's synced row (`Creature.dinghy_t`), the host's existing landing timer, so it is a countdown and a direction and adds no clock.
- **Pisadas.** The local player hears their own steps and strokes at the level the patrol's rule gives their movement, and a thin ripple at their feet grows to the distance that movement carries to the boat. Both come from one function the boat's water rule now judges by (`PatrolTriggers.movement_reach_tiles`) and the boat's own data, not a second table.
- `AudioManager.play_sfx_at(id, db_offset, pan, pitch)`: a one-shot heard from one side and at a pitch, through a side bus under Efectos.
- Three generated sounds in the bank: `footstep`, `swim_stroke`, `oar_stroke` (`tools/audio/sounds.json`).
- Numbers in `game/resources/patrol_cue_tuning.tres` (`PatrolCueTuning`).

Client-side drawing and sound only: no synced property, RPC, autoload or simulation change. No player-facing text.

## Solo

Both cues read only what one peer already holds, so one offline player gets them unchanged; nothing here needs a teammate. `test_patrol_sounds_solo.gd` runs them from the shell with exactly 1 player, offline.

## Calls made without the owner

1. **On land a step is quiet and draws no ring.** The patrol's model has no footstep noise: on land it sees (beam, sight cones, the hidden rule) and it hears only bus noises of 8 tiles or more (items). So walking, running and crouching all sound at the quiet level. Giving running a louder step would be a parallel table that the boat does not use, which the brief forbids. If a later change makes steps raise noise on the bus, it should extend `movement_reach_tiles` and the cue follows with no edit.
2. **The ring is drawn at true scale** (6 tiles for the patrol boat), not as a small token: a boat inside the ring is a boat that spots you. It is one thin line that fades as it grows.
3. **The side is the landing's side of the viewer**, as the horizon chip already bears on the viewer, not its side of the island's middle: two players on opposite beaches each hear where it is from them.
4. **All four steps use one cue** (`oar_stroke`) with rising level and pitch. The study's richer set (outboard, radio, dogs, a shout) is a list of ids in the tuning file, so new recordings slot in as data.
5. **The landing warning does not shrink with the journey stage** because the landing timer does not: it is the row's length (distance over `landing_speed_tiles_s`). Whatever later shortens the row shortens the steps with it.
