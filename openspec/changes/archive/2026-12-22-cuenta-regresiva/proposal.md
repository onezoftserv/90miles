# Proposal: cuenta-regresiva

## Why

The HUD leftovers from `hud-clarity` and `bleeding-and-sabila` asked for status rows with a time-left bar, which needs the host's time synced. "Sangrando" (hud-clarity) and "Quemao" (quemao) got one, but "Picao" (la-aguaviva) and "Envenenao" (cae-mal) still sit full while they last: their time is the host's alone. A player cannot tell a sting that ends in 2 s from one that just started, and a client never could.

## What Changes

- `SurvivalMeters` keeps three more synced times: `stung_left_s`, `poison_left_s`, and `poison_span_s` (the time a dose of poison left when it started, because poison has no tuned length).
- "Picao" empties over the tuned sting time; "Envenenao" over its dose's time, filling again when a new dose lands. Poison that lasts until cured keeps a full bar.
- The player's state synchronizer sends the three fields, so every peer's bars follow the host's.

## Solo

Works offline with exactly 1 player: the times are the host's own and nothing is sent. `test_cuenta_regresiva_solo.gd` covers it.

## Calls made without the owner

1. A new dose sets the bar's length to the time it leaves, so the bar reads "full again" on a second dose rather than a sliver of an older, longer one.
2. The other HUD leftovers are left as `TASKS.md` already marks them after #233: the island counter is superseded by the journey row, Energía and Ánimo are in play, and the cure pulse is `la-cura`.

## Impact

HUD drawing and three synced floats per player. Nothing in the simulation changes.
