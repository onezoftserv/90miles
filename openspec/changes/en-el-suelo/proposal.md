## Why

A player at 0 health lies on the ground. Alone they have 12 seconds, and any water or opened coconut in the bag stands them up; with friends they have 90, and a friend's water does it. The game never said any of it. The goal went on reading "Arma la balsa: 0/2 cámaras", so a new player with a coconut in the bag watched the screen until they died.

And with every player of a party on the ground, none could drink their own water, though one player alone can: they lay there for a minute and a half waiting for nobody.

## What Changes

- While the player is on the ground the goal says so, what gets them up and how many seconds are left, in yellow.
- When nobody can come, the hand goes to the first thing in the bag that would stand them up, so one key does it.
- With every player on the ground, each may drink their own, as one player alone may.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `ui-shell`: new requirement "A player on the ground is told what gets them up".
- `inventory-hud`: "Which use the button picks", "Refused uses".
- `survival-meters`: new requirement "Nobody left standing".

## Impact

`objective.gd`, `objective_row.gd`, `run_hud.gd`, `inventory_strip.gd`, `use_plan.gd`, `coop_session.gd`, `hud_text.tres`; the run bot plays by the same rule. A run of one player is no easier than it was for whoever knew; a party that falls together has the chance a lone player has.
