> v2. One of the changes for playing through Steam (`docs/v2/README.md`, "Through Steam"). Needs nothing and can go in at any moment before `por-steam`. Written on 2026-12-23 against main; check the file names again before starting.

## Why

Four of the game's messages travel "loose, but in order": where the raft is across the current, where a heavy find being carried is, where a dead player's crab is, and which way that crab walks. By address that costs nothing. Steam has no such way of sending and its add-on turns them into messages that must arrive, so one lost packet would hold up the ones behind it, ten times a second, on the bad lines where it hurts most.

The order also promises less than it seems. It only holds among loose messages: one of them can still arrive after a reliable message that was sent later. A find put down on the sand can then move back a few pixels on that screen and stay there, because nothing says its place again.

## What Changes

- The four go loose (`"unreliable"`), each with something that tells its age, and whoever receives one older than what it already knows drops it.
- What a reliable message says counts too: after "it was put down here", an older "it is there" moves nothing.
- `lo-dicho-tarde` adds no message. It changes how four are sent, and four carry one number more (`receive_load` is one of them, and `receive_steer` is not: it already says the host's time), so the stamp of the copies changes once.
- **Solo:** nothing. A lone player sends none of these.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `coop-networking`: ADDED "What arrives late moves nothing back".

## Impact

- Changed: `game/scenes/crossing/crossing.gd` (`receive_steer`, `receive_state`, `apply_play`), `game/scripts/interaction/heavy_loads.gd` (`receive_spots`, `receive_load`, `apply_load`) and `heavy_load.gd` beside it (the last step heard), `game/scripts/animo/cangrejos.gd` (`show_crabs`, `request_walk`, `walk`).
- No text, no art, nothing on screen.
- About 170 lines: 40 of code, 110 of tests, 20 of documents. One pull request.
