# Proposal: de-uno-en-uno

## Why
Four friends stand under the same sun, so their meters cross the same lines in the same second. Seen on 2026-12-23 in four real windows on the late islands: up to four bubbles at once, stacked up to the goal row, over the thing everybody needed to read. Each friend also has to pick their own line out of the pile.

## What Changes
- While somebody beside them is speaking, a friend keeps their spoken meter line and says it once there is quiet, if it still holds.
- The player of each screen never waits: what your own body says shows at once.
- How near is "beside" is data: 7 tiles.
- Alone nothing changes.

## Impact
- Code: `scenes/ui/meter_voices.gd`, `scripts/ui/meter_voice_tuning.gd` and its `.tres`, one line in `run_hud.gd`.
- Drawing only. No meter, message or save changes.
