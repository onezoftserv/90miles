## Why

The review of main on 2026-12-21 (`docs/reviews/2026-12-21-harsh-review.md`) found four ways the game takes something from the player without telling them, and one that gives something it should not:

- A rider who falls in loses the gear they are **wearing** when its slot is still the selected one, which it is right after putting it on. The life vest goes just when it is needed, and cannot be put back on at sea.
- A heavy find left by the raft never sails with it. The island takes the launched raft away before the finds' keeper looks for it, so the haul is lost. The old test called the keeper by hand and missed it.
- What an item's use gives is destroyed when the bag is full: a packed rain catcher taken apart can lose its tarp and both sticks.
- Salt turns podrido fish into food that never spoils and does no harm.
- The Pescador's *Salar la pesca* takes the first meat in the bag, a finished sancocho included.

## What Changes

- **Worn gear stays on** in a fall. In the hand and not worn, it drops as before.
- **The island loads the raft's cargo** (`HeavyLoads.load_cargo`) before it takes the raft away, and only when that raft is what left.
- **An item's gift with no room is laid at the player's feet**, as an item's remainder already is.
- **Salt and *Salar la pesca* take only a sound raw catch** (fish, lobster, crab), with a refusal line for a rotten one.
- **Solo:** every rule is the same for one player offline. Co-op: the host decides each, as before.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crossing`: "What the sea takes".
- `player-movement`: "Delivering a heavy find".
- `crafting-inventory`: "A remainder with no room", "Salting".
- `content-data`: ADDED "Sound food only".

## Impact

- `scripts/crossing/crossing_overboard.gd`, `scripts/interaction/heavy_loads.gd`, `scenes/levels/sandbar_island.gd`, `scripts/crafting/{effect_applier,condition_check,crafter}.gd`, `scripts/components/inventory.gd`, `scripts/data/{data_enums,condition_data,effect_data}.gd`, `scenes/ui/{craft_list,inventory_strip}.gd`, the salt, its recipe, three catches and `hud_text.tres`.
- Tests: the worn vest, the island's own launch with a battery, the kit with a full bag, rotten and sound catch, the craft's input.
