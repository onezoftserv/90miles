# no-te-cabe: a full bag says so

## Why

The five later islands walked by one careful player (2026-12-22, ten faces, seeds 3 and 8): from island 3 on they land with 11 of 12 slots taken or close to the 30 of weight, and the island answers their press with nothing. Between 9 and 37 presses an island gave no item, no word and no sound: coconuts, rope, charts, the lighthouse well, the quarry's pit, the hotel's pool. A first-time player reads that as a broken key. It is worst at water: with no slot for the cup, a player dying of thirst stands at a full well and cannot drink from it, and one of the tours did die there.

## What Changes

- Over anything that would go in the bag and does not fit, the prompt adds why, before the press: "No te cabe: suelta algo." for the slots, "Pesa mucho: suelta algo." for the weight.
- Clean water drawn in cups (the lighthouse well, the quarry's pit, the rain catcher, the solar still) is drunk on the spot by a player with no room for the cup, and the prompt says so: "No te cabe: lo bebes aquí."
- The pool's water is not drunk that way: it has to be boiled.

## Capabilities

### New Requirements

- `crafting-inventory`: "A full bag says so".

## Impact

- New `game/scripts/interaction/bag_room.gd` (pure, static); `Interactable.bag_item` and `pours`, answered by the pick-ups, palms, wells, plates, the rain catcher, the still, the trap, the sticks and the drying line; `game/scenes/ui/interact_prompt.gd` (`bag_lines`); `game/resources/hud_text.tres`.
- What fits and what does not is unchanged. The host decides the drink; the prompt reads the inventory each peer already has. Nothing new is sent.
