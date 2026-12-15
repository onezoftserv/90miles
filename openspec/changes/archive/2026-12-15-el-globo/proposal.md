# Proposal: el-globo

## Why

PR #152 gave spoken lines a dark plate so they can be read. Two things still make a line hard to follow when players stand close or a prompt sits between: nothing says whose line it is, and a bubble appears and vanishes in one frame, which the eye catches as a flicker instead of as speech.

## What Changes

- The plate has a 3-row tail under its middle, pointing down at the speaker; the bubble sits 3 px higher to make room.
- A bubble pops in: it starts 3 px below its place and rises into it over 0.1 s, in whole pixels.
- A bubble fades out over its last 0.25 s.
- letra-clara follow-up: a prompt moved off a body whose name tag is hidden (the local player's own) sits 3 px over the drawn head, not a whole tag's height over it; the target chevron sits 10 px over the target, above a 16 px item's top.
- `tests/manual/capture_game_feel.tscn` captures the pass: the prompt with its chevron, a line with its tail, the squash after a hit and a build's puff.

## Solo

Every bubble, the solo player's own included. `test_head_anchor.gd` and `test_prompt_placement.gd` run with exactly one player offline.

## Calls made without the owner

1. A tail, not a speaker's name on the plate: the name tag already names teammates, and a tail costs no width.
2. 0.25 s fade: long enough to read as leaving, short enough that two lines in a row do not overlap.

## Impact

Drawing only.
