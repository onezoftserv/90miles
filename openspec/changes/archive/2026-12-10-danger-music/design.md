# Design: danger-music

## Context

`sound-pass` gave the game `AudioManager` (one-shots, loops that fade to a level, the Efectos and Ambiente buses), a sound bank and `RunSounds`, a per-peer node that turns synced state into cues. `patrol-sounds` added `PatrolCues` beside it. Music is planned under Milestone G ("Músico songs, ending themes"); nothing musical existed: no stem in the bank, no music call on `AudioManager`.

What a client holds about threats: every creature's `state_id`, position and brain (so `brain.names()[state_id]` is the state's name on every peer), a patrol boat's `route_t`, `squad_state` and data, and a crossing's `fins`, `shooed`, `plan` and `elapsed_s`.

## Decisions

1. **Host-derived, client-computed.** The danger flag is not a synced property. Each peer computes it from state the host already sends, as `RaidWarning` and `RunSounds` do. No RPC, no new synced field, no random number: the music cannot change the simulation, and a joiner needs nothing sent to them.
2. **Three small pieces.** `DangerState` (`game/scripts/audio/danger_state.gd`) is the pure two-state machine, clocked only by the seconds it is handed. `DangerMusic` (`game/scripts/audio/danger_music.gd`) reads the session and asks for levels. `DangerMusicTuning` (`game/scripts/audio/danger_music_tuning.gd`) is the data.
3. **Threats are named by behaviour and state.** `"NIGHT_RAID.MARCH"`, `"SEARCH_CAPTURE.CHASE"`. Two lists: `near_states` (within reach of the viewer) and `island_states` (anywhere, and not read at sea). A test checks every listed key against `CreatureBrain.for_behavior(...).names()`, so a renamed state fails loudly.
4. **Two kinds of hysteresis.** In time: `enter_after_s`, `min_danger_s`, `calm_after_s`, `min_calm_s`; the quiet wait restarts whenever the threat returns. In distance: `engage_tiles` to start, `disengage_tiles` to keep.
5. **The patrol layer is its own thing.** It is not the danger: a boat on its lap is pressure, not a fight. Its level is quantized (`patrol_steps`) with a slack band, so `AudioManager` is asked for a new level a handful of times per pass instead of every frame, and a boat idling at an edge does not flutter. The loop's own fade (2 s) smooths each step.
6. **Stems are loops of the bank.** `AudioManager` already fades loops and stops them with the run; a stem is a loop entry on the Ambiente bus. `set_music_level` adds only the silent fallback: `set_loop_level` warns once for an id the bank lacks, which is right for a mistyped cue and wrong for music that is not made yet.
7. **Generated placeholders.** `tools/audio/sfx.py` renders parts at a start time with an envelope and a `repeat`, which is enough for two bars of notes. Both stems are 4.000 s with a 4 ms fold, pass the generator's seam check, and are credited in `assets/audio/loops/License.txt` and `CREDITS.md` like the other generated loops. Their `.import` files set the loop mode.
8. **Who is the viewer.** This peer's own body while it is alive. A dead player hears no danger; following the spectated teammate's danger is left open (tasks 4.2).
9. **A creature with no brain** (a drawn-only creature) has the state "NONE" and is never a threat.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources for this change. No code, data table, number or text is copied from any game.

- **Don't Starve Together**: the project's DST study has the row "Danger music and stepped warnings" (music that starts when a real threat hits or is hit and fades some seconds after). `docs/REFERENCE_DST.md` has no entry on music and no wiki page was read for it; its *Hound/DST* entry (warnings that grow before an attack) is what `patrol-sounds` already borrowed. Borrowed here: the idea that the music has a danger state with a tail, so a fight has a sound and its end has a breath. Our twist: a second, quieter layer for the patrol's distance, since our main threat is one you avoid, not one you fight. Rejected: starting on the player's own hit (no synced state for it; see proposal call 3), and separate tracks per season or boss (Milestone G).
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: sources not read here. The project's documents record nothing from them about music states. Open reading task: tasks.md 4.3.

## Risks

- A long island-wide threat (soldiers searching for two minutes) keeps the stem up the whole time; a 4 s loop will tire. The stems are placeholders; the state machine is what stays.
- Two loops of 4 s started at different moments are not bar-aligned. The patrol layer was written with no pulse that needs to line up (a drone and a slow beat) for that reason.
- `key_of` builds a StringName per creature per frame. With tens of creatures this is small; if it shows in a profile, cache the key per (behaviour, state).
