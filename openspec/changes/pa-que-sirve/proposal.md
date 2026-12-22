## Why

The raft's work list shows what a mend or a fitting costs and never what it is for. "Defensas", "Relleno de goma" and three kinds of mend with three different results are names and prices, and the words that explain them in the data are shown nowhere. When the work is done, nothing says so. And a launch throws away half-done work without a warning.

## What Changes

- Every row of the raft's list says what it brings, before what it asks for, with its number. A mend says how much of it would be of use.
- Finished raft work is said on the notice row with what it added, on every peer, with the puff any finished build has.
- The launch prompt says when half-done work would be lost.

## Impact

- Specs: `inventory-hud`.
- Code: `raft_work.gd` (new), `craft_list.gd`, `interact_prompt.gd`, `run_hud.gd`, `raft.gd`, `raft_job.gd`. No cost, time or effect changes.
