## Why

Between December 23 and 27 the game came to draw 12 to 23% fewer pictures a second on a slow computer. No single change did it: many small looks at the world were added, each asked in every frame. Timed function by function on the last reef at night with four players, some of them do the same work over and over for the same answer:

- Which list a creature's state is on, for the music and for whoever is about to speak, writes the state's name out anew for every creature, up to three times a frame.
- Whether a fade is over the screen looks at every node beside whoever asks and beside all that holds them, several times a frame.
- Whether a body is at sea goes through every child of the session, 13 times a frame.
- The cave's line first asks whether anything hunts the player, which looks at every creature, and only then whether the cave is anywhere near.
- The pencil's sound works out how long each of 44 animals takes to study, also those nobody has watched.

## What Changes

- Each is found with less looking, or asked in a cheaper order: about 0.5 of 11.4 ms of scripts a frame there (measured under the profiler, on one laptop). No rule, message, sound or picture changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crossing`: added "Whether a body is at sea is asked of the crossings".
- `ui-shell`: added "The fade over a screen is found among the fades".

## Impact

- `scenes/crossing/crossing.gd`, `scenes/player/player.gd`, `scenes/shell/screen_fade.gd`, `scenes/ui/marea_watch.gd`, `scripts/audio/alarm_sounds.gd`, `scripts/audio/danger_music_tuning.gd`.
- Tests: `tests/unit/test_lo_mismo_con_menos.gd`.
