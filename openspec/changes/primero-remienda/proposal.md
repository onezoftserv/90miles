# primero-remienda: a broken raft is mended before it sets off

## Why
Played as a newcomer, I landed on island two with the raft at 10 of 100, then at 30, and on island three at 18. Each time the goal at the top said "Wait for dark to set off" or "Set off north". Under 30 the raft refuses to launch at all. The prompt said "The raft won't take another trip." and not that it can be mended. The list that mends it opened on the locker, with "Mend" in the eighth row.

## What Changes
- The goal row says "Mend the raft: 18/100" while the raft is under the line its launch is warned at.
- The raft's list puts the mend first, and opens on it, while there is anything to mend.
- The refusal says to mend it, and from which side.

## Impact
- `objective.gd`, `craft_list.gd`, `hud_text.tres`, `crossing_text.tres`.
- Specs: ui-shell, inventory-hud.
- The raft's wear, its limits and what a mend costs do not change.
