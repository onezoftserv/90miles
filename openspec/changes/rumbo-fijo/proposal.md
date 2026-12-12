# Proposal: rumbo-fijo

## Why

Main's headless check has failed since 2026-12-12 17:25 UTC (`test_run_bot`: the careful bot on seed 20 drops to 0 health on island 6). The cause is not the change that turned it red: the same code played seed 20 two different ways depending on what else the process had created first (the test file, the trace, an earlier test). The man o' war's wander pace was read from its engine object id (`get_instance_id() % 97`), which shifts with every object made before it, so any unrelated change anywhere could replay a seed as a different run. A seed must play the same run every time, or the run bot's tables and the CI check measure noise.

## What Changes

- The man o' war's wander pace comes from its spawn name (the session's creature serial, the same every run of a seed), never from its object id.
- A creatures-ai rule: behaviour never reads an engine object id; ids stay identity keys only.

## Solo

Works with exactly 1 player, offline: the man o' war test plays two jellies with the same name and different object ids and gets one wander (`test_la_aguaviva.gd`); the run bot's solo seed 20 plays the same run in the test file and in a traced replay.

## Capabilities

- Added: `creatures-ai` ("Behaviour never reads an object id").

## Impact

- Code: `game/scripts/ai/drift_trap.gd`.
- Tests: `test_la_aguaviva.gd` (one new test); `test_run_bot.gd` passes again on seed 20 (6 of 6).
