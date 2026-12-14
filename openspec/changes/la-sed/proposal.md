# Proposal: la-sed

> Held (2026-12-14): measured on main ca888c6, the step leaves careful solo at 15/40 and puts the player without the still and four players under the band. See design.md "Decision".

## Why

The owner asked for 90 Millas to be harder for a careful player. la-medida's target for a careful solo player who explores (`--policies=attentive --party=1 --sight=11`) is 35–55% of runs won: "a real challenge without being hopeless". On main 2c8a937 the careful row sat at the top of that band (20/40 with the still, 17/40 without), and it climbed to 21–25/40 under several of the island designs measured this week. A careful player's runs are decided by thirst on the late reefs (most losses), so thirst is where a careful player feels the pressure; the norte's timing and the reefs' thinning moved the careful row by noise only (design.md "Levers tried").

## What Changes

- **Thirst drains 0.115/s at rest instead of 0.1/s** (6.9/min, it was 6). The sun (×2), swimming (×3), night (×0.5), the raft stage's work cost (+0.25/s) and every drink stay as they are, so a day of work in the sun now takes a full meter in about 12 minutes instead of 14, and a day resting in the shade costs 34.5 instead of 43.
- **Nothing else changes.** The norte's clock, the reefs' thinning, the per-head shares, the still, islands 1 and 2, companions and the between-runs layer are untouched. No Gulf Stream number (`la-corriente`'s) and no island content or level file is touched.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `survival-meters`: MODIFIED "Thirst" (0.115/s at rest, the scenarios' numbers).

## Impact

- Data: `survival_tuning.tres` (`thirst_per_s` 0.115).
- Code: none.
- Tests: tests that pinned the 0.1/s rate (`test_survival_tuning.gd` and the meters' scenario tests) read the new rate; `test_run_bot.gd`'s pinned seed is played again on the new rate.
- Docs: `GAME_DESIGN.md` §4 (the meters table and the day budgets), `TASKS.md`.
- Solo: the same rule for one player, offline; the measure is solo first.
