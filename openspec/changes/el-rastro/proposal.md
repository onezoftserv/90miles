# Proposal: el-rastro

## Why

The owner's first played run (2026-12-11) said the coast guard was too easy to escape. guardacostas-aprieta made the shore soldier faster than a run and grabbing sooner, so running in the open no longer works. One easy way out was left: duck into scrub to break its sight, then slip three or four tiles on to the next bush before it searches where it lost you. The point search reaches 3 tiles, so 4 tiles was safe, and on the islands' small scrub patches that is one short hop. Hiding a few steps from where a soldier lost you should not be enough.

## What Changes

- **The soldier reads your tracks.** A soldier that searched the place it lost a player and found nobody looks at the ground: if that player now stands on land within `track_tiles` (10) of the place, hidden or not, where they stand becomes its next place to search, at once, as a newly lost position. It reads one lost player's tracks `track_reads` (1) times in a row, then gives them up and goes back to its squad's plan.
- **Water keeps no tracks.** A player in the water (wading, swimming, diving) is never tracked.
- **How you get away now:** break its sight, then keep going: be more than 10 tiles from where it lost you when its 3 s search there ends, or take to the water, or move again before its second search. Hiding a few tiles on is found.
- Both numbers are data in `patrol_boat.tres` (`PatrolData.track_tiles`, `track_reads`; 0 turns tracking off). No new state, signal, node or autoload; the soldier's states are unchanged.

## Solo

Everything works with exactly 1 player, offline: a soldier tracks whichever player it lost, and nothing reads the party size. 1-player tests: `test_capture_solo.gd` "breaking sight in scrub and moving on a few tiles is tracked and caught" (the real sandbar, driven by input actions), and four lone-player cases in `test_search_capture.gd` (tracked and found; moved on past 10 tiles and left alone; water keeps no tracks; one read, then given up).

## Capabilities

- Modified: `creatures-ai` (ADDED "A shore soldier reads a lost player's tracks").

## Impact

- `scripts/data/patrol_data.gd` (two fields), `scripts/ai/search_capture.gd` (the read after a point search), `resources/creatures/patrol_boat.tres`.
- Tests: `test_search_capture.gd` (the old "breaks sight and moves on is not found" now moves past `track_tiles`; three new cases), `test_capture_solo.gd` (the moving-on case is now tracked and caught).
- guardacostas-aprieta's "Breaking a shore soldier's sight" scenario "Solo, hides and moves on" (moved on past 3 tiles, not found) is superseded: moving on now has to clear 10 tiles of land.
