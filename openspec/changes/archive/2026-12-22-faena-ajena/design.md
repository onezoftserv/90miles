# Design: faena-ajena

## Context

A timed interaction is an `InteractionHold` on the player's body, run only where the world is authoritative (solo, the host). A client predicts its own movement with no interactions, so its copy of any body has an empty hold. The player's `StateSync` (`MultiplayerSynchronizer`, 20 Hz, always, sent at spawn) already carries the shadow fields `PlayerNet._write_shadow` writes on the host and `apply_host_state` reads on a client. `WorkFx` (work-wobble) reads every body's hold, the local prompt's held target and rising build progress. `BodyMarks` draws per-player marks (closed eye, open eye with its bar, rope) over heads in the HUD layer, one at a time.

## Decisions

- **D1. One row on the player's existing sync, not an RPC or a world key.** The hold changes every frame while it runs and belongs to one player, so it rides that player's `StateSync` like `net_spot`: `net_work: Array` = `[prompt_id, target position, progress_s, duration_s]`, or `[]`. Written in `_write_shadow` from `WorkShown.to_net(interaction_hold, body)`, so it is exactly what the host runs. A late joiner gets it with the spawn state. `WORLD_STATE_TYPES` stays as it is.
- **D2. The thing is named by its place, not its path.** Interactables are spawned per peer (pick-ups, structures, the level's own nodes), and a client's node path for the same thing is not promised to match the host's. A pick-up or a structure stands on the same pixel on every peer, so the row carries the target's position and the client looks for its own interactable within 4 px (`WorkFx.SHOWN_MATCH_PX`). The prompt id travels too, so the material does not depend on the client recomputing `prompt_id_for` for a body it does not run.
- **D3. The client runs the clock on.** Between 20 Hz states a 1 s hold would step in twentieths. `WorkShown.fraction()` adds the seconds since the row was taken (by `PlayerNet`'s clock, which tests replace) and clamps to 1; the next row, or `[]` when the hold ends, replaces it.
- **D4. Validation on the client.** `WorkShown.valid` takes `[]` or four values: a non-empty id of at most 32 characters, a finite position within ±65536 px, finite seconds with 0 < duration ≤ 120 and 0 ≤ held ≤ duration. Anything else shows nothing. The row never acts, so a bad row can at worst draw a ring.
- **D5. One read for every peer.** `PlayerBody.work_fraction()`: the hold's own fraction when one is under way (`WorkShown.hold_fraction`), else the shown row's, else -1. The ring and the work tells call it and never ask which peer they are on.
- **D6. The ring is a mark.** It is drawn by `BodyMarks` with `HudRing.draw_on` (the prompt's own drawing, factored out), placed like the other marks (centred, 3 px above the head or the shown name tag), lowest in priority, never over the local peer's player, and never for a downed body or one off the island. `has_marker`/`marker_rect` include it, so the interact prompt and speech bubbles keep stacking above whatever mark shows.
- **D7. The work tells still never change the simulation.** `WorkFx` reads `work_shown` and writes nothing; the new synced property is the network layer's, written from the hold the host already runs, and is equal in runs with and without the tells.

## Reference games

`reference/` was cloned for this change (`tools/clone_references.sh`). Ideas only; nothing copied.

- **Shattered Pixel Dungeon**, `ui/BusyIndicator.java` (`BusyIndicator.update`), placed by `ui/StatusPane.java`: a small spinning icon beside the hero's portrait while the hero is busy (not `ready`). **Borrowed:** a small, wordless "busy" mark tied to the player, not to the thing worked. **Changed:** ours is the ring that fills, so it also says how long is left, and it sits over each teammate's head, since SPD has one hero.
- **DCSS**, `delay.h` (`class Delay`, its `duration` and `try_interrupt`): a multi-turn action is an object with a duration that can be interrupted. **Borrowed:** the work is described by what it is and how long it takes, so a viewer can draw progress without running it (our row is the same idea, sent over the wire). **Rejected:** interruption messages; a hold here just stops when the button is let go.
- **Brogue CE**, `Time.c` (`manualSearch`): the five-turn search is kept as the status `STATUS_SEARCHING` with a maximum of 5, so the sidebar can draw its progress like any status. **Borrowed:** progress shown from a value and its maximum (our seconds held and seconds it takes).
- **Don't Starve Together**: other players see a teammate work through that character's own work animation; there is no shared progress bar. No wiki page was read for this change, so that is from the project's general knowledge of the game, not verified. **Borrowed:** every peer should see a teammate working. **Rejected for now:** a new work animation (art pipeline; work-wobble tasks.md 3.1); the ring stands in until there is one.

## Risks

- Two interactables within 4 px of each other (a pick-up dropped on a structure's point) could make a client wobble the wrong one of the two. It is drawing only and lasts one hold.
- A client's own predicted position does not matter here: the row names the thing, and the ring sits over the teammate's drawn body, 100 ms behind the host like the rest of that body.
- 20 Hz of four values per holding player, and an empty array otherwise, on a sync that already sends 29 fields.
