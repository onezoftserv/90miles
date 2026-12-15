# Proposal: la-cura

## Why

`hud-clarity` left one box open in `TASKS.md`: "Pulse the sábila's slot while the player bleeds and carries one". A bleeding player sees the "Sangrando" row and its bar, but nothing points at the cure in their own bag; a new player does not know the sábila heals a wound until they read its card.

## What changes

- A strip slot whose item has a use that cures a status the player has now (`EffectData.Kind.CURE_STATUS` on a status in `SurvivalMeters.status_flags`) wears a green frame that breathes once a second. It stops the frame the status ends. Today that is the sábila for Sangrando and Quemao; any later cure (an antidote) gets the same mark from its data, with no code.
- "Reducir destellos" holds the frame steady instead of pulsing it.
- Drawing only: it reads the statuses every peer already syncs, so host, clients and late joiners show it alike, and nothing is sent.

## Capabilities

### Modified
- `inventory-hud`: new requirement "A cure shows while it is needed".

## Impact

`game/scripts/ui/strip_slot.gd`, `game/scenes/ui/inventory_strip.gd`, new `game/tests/unit/test_la_cura.gd` (two 1-player cases through the real HUD, one pure).
