# Proposal: el-gallo

## Why

The owner asked for Don't Starve Together's HUD patterns. The day count is the run's pulse ("you survived another night"), but "Día 2" just replaces "Día 1" in the clock row with nothing to mark it. DST makes the turn of a day an event on its clock.

## What Changes

- When the day count goes up, "Día N" in the clock row shows in the sun yellow for 3 s, then goes back to the row's colour.
- The first day shown (a run's start, a rebind, a joiner) is not marked, and neither is a count that goes down (a new run).

## Solo

HUD only, from the climate every peer already follows. A solo test is added to `test_hud_clarity_clock.gd`.

## Calls made without the owner

1. A colour, not a blink or a hop: the clock row is a HBox that lays the label out, and the meters' rule is that labels never pulse.
2. 3 s: long enough to catch on a glance at dawn, short enough that "Día N" is plain again by full morning.

## Impact

Drawing only on the local HUD; nothing in the simulation changes.
