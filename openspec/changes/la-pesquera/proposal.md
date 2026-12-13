# Proposal: la-pesquera

## Why

The spear and the fishing line were drawn in content-batch-4 with their capabilities (`SPEAR_FISH`, `LINE_FISH`) and the docs give them their one job: "Fish | Shallows (spear), deep (line)" (GAME_DESIGN), "Spear: fish in shallows", "Fishing line + hook: fish from shore or raft" (ITEMS). Only the raft half was ever built (`pesca-de-arrastre`, the stern line). On an island nothing reads either capability: a spear is a weapon and a line in hand does nothing, so a player who carries the Pescador's line or crafts a spear at the bench cannot fish with it, and the lure's "fish bite twice as often" never helps on land. TASKS.md's `fishing-traps` (from content-batch-4) still waits on this, and the owner listed fishing among the big v1 pieces still missing (2026-12-13). The traps left overnight, the other half of that task, are their own change (`el-lazo`).

## What Changes

- **The spear in the shallows.** With an item that spear-fishes in hand, standing in shallows, brackish water or on a reef flat, interact is a 3 s hold ("Pescar con la lanza"). The host takes 2 energy and one use of the spear and, on 35% of strikes, adds a raw fish; a fish that does not fit is lost.
- **The line from the shore.** With an item that line-fishes in hand, standing on any cell with deep water within 2 tiles (a beach, a rock, the edge of the shallows), interact is an 8 s hold ("Echar el cordel al agua"). On half the holds a fish bites: one raw fish, and one use of the line. A hold with no bite costs nothing but the time.
- **The lure and the oficio.** The line's hold is divided by the carried lure's line-fishing rate (×2: 4 s) and, like the net's cast, both holds by the player's Pesca level. A catch is Pesca practice (the spear's like a cast, the line's like the stern line's).
- **Where it fits.** The spear and the line wait behind everything else in reach (the net's cast rule); the attack button still swings the spear. Letting go early does nothing.

## Capabilities

### Modified Capabilities
- `crafting-inventory`: ADDED "The spear in hand", "The line in hand", "The lure and Pesca shorten the wait".

## Impact

- Data: `food_tuning.tres` (group "Spear and line": terrains, holds, energy, chances, the line's reach); `hud_text.tres` prompts `spear_fish`, `line_fish`.
- Code: `HandWork` gains the verbs SPEAR and LINE (what the hand does, the hold, the host's work); `FoodTuning` fields.
- Tests: `test_la_pesquera.gd` (exactly 1 player, offline, on a real reef), `test_la_pesquera_net.gd` (host and client).
- Docs: ITEMS.md (spear, line, lure), TASKS.md (`fishing-traps`: the fishing half).

## Solo

Every verb is one player's: stand in the water or at its edge with the tool in hand and hold. No bench, no teammate, no second peer. Tests run with exactly 1 player, offline (`test_la_pesquera.gd`).
