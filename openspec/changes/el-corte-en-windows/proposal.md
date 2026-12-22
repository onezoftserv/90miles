# Proposal

## Why

A solo run is kept while it is played and goes on after a crash (la-pausa-larga). That was tried by killing the game on Linux only, and players are on Windows, where renaming over a file and leaving a lock behind follow other rules. The build is played on Windows, but nothing there stops a run halfway.

## What Changes

- `tools/build/check.py` kills the exported program five times in the middle of a run it saves every frame. Each launch must go on with the same run and no more health than the file had.
- It then leaves the run for later from the menu, goes on with it, and gives it up; the title must stop offering it.

## Capabilities

### Modified Capabilities

- `build-verification`: a build is also stopped halfway.

## Impact

`tools/build/check.py`, `player.gd`, `test_build.py`. Nothing in `game/`. The check takes about a minute longer.
