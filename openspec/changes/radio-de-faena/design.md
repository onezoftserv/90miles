# Design: radio-de-faena

## Context

`RunSounds` sets the sea, wind and night loops; `DangerMusic` keeps a `DangerState` per peer and a stepped patrol layer; `work-wobble`'s `WorkFx` emits `ticked(at, material)` for every beat of work this peer knows of. `AudioManager.set_loop_level` fades a bank loop to a level.

## Decisions

- **D1. Driven by the work tells.** `GameShell` connects `WorkFx.ticked` to `WorkRadio.note_work`. The radio keeps the time of the last tick that fell within `camp_tiles` of a camp thing, and that thing's place. Nothing else tells it that somebody works, so it shares the work tells' limit: a client hears the radio for its own holds and for every build, not for a teammate's harvest.
- **D2. Camp things are found, not registered.** Every 0.5 s at most, the parents of this peer's interactables that are a `Fire`, a `Workbench`, a `BuildSite` (a raft job is one) or a `Raft`. No group is added to any structure.
- **D3. Reads the `DangerState` object.** `radio.danger_state = danger_music.state` (a `RefCounted`, safe after the node is freed) and `radio.patrol_source = danger_music.patrol_level` (guarded with `is_valid()`).
- **D4. Level by the listener's distance** from the camp thing the work was at: `level_at(tiles)`, full inside `near_tiles`, 0 at `far_tiles`. No pan: the bed is small and near.
- **D5. A plain bank loop** on the Ambiente bus, 2.5 s fade. It is asked for only when the bank has it (`has_loop`), so a bank without it is silent and warns nobody.
- **D6. Not the calm bed.** `DangerMusicTuning.calm_id` stays empty: the radio is diegetic and tied to work, the calm bed (Milestone G) is score.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources for this change. No code, data table, number or text is copied from any game.

- **Don't Starve Together**: the project's DST study has the row "Radio de faena" (a busy-work music bed that starts while the player works and stops after a while, absent at night). `docs/REFERENCE_DST.md` has no entry on music and no wiki page was read for it. Borrowed: a bed that work starts and idleness ends. Our twist: it comes from a place (the camp) and fades with distance, it is a tinny radio and not score, and its absence at night is the message. Rejected: separate beds per season, and the bed playing anywhere the player works (ours needs a camp thing near, so wandering work is quiet).
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: sources not read here. The project's documents record nothing from them about work music. Open reading task: tasks.md 4.2.

## Risks

- A 4.8 s loop heard for a whole morning of building will tire. The 20 s linger and the distance fade give it gaps; a longer loop or two alternating ones is content work.
- The radio, the danger stem and the patrol layer are three loops started at different moments; the radio is never heard with the other two (they silence it), so they never clash in key or pulse.
- The loop was written by number and checked by the tool's level and seam tests, not by ear.
