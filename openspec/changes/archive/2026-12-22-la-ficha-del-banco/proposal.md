## Why

Every recipe has a few written lines saying what it is and what it is for, in both languages, and the game shows them nowhere. At the bench "Chismosa", "Mechón", "Lazo" or "Empatar cámaras de bici" are a name and a price, so a player spends scarce rope and rags to find out, or never does.

## What Changes

- The crafting list, at a bench or at the raft, shows the highlighted recipe's own words in a window at its right.
- The fire's words say what it is good for: company, sleep and roasting, not only company.

## Impact

- Specs: `inventory-hud`.
- Code: `recipe_note.gd` (new), `craft_list.gd`, `recipe_data.gd`, `fire.tres`. No recipe's cost, time or result changes.
