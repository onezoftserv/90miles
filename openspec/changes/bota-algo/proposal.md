## Why

A bag full on the island stayed full for the whole crossing. A coconut drifted by, the prompt offered it, the rider held the key and nothing happened, with no word why. On land the prompt says "No te cabe: suelta algo con [G]." and that key makes room; at sea it answered "En plena travesía no se puede." So a careful player who packed well got nothing from the sea, and a gift that floated beside the deck for want of room could only be watched as it sank.

## What Changes

- **The give button throws the stack over the side at sea.** The whole stack in hand leaves the bag, floats beside the deck and sinks after 6 s, by the rules of what falls in: the rider or a mate can still fish it out.
- **It works beside a teammate too.** Nothing is given at sea, so the button has only one meaning there. The item's line says "[G] Al agua".
- **The prompt says there is no room.** "Coco: no te cabe. Suelta algo con [G]." shows under the paddle's or the lashing's own prompt, and the press goes to that job instead of to a thing it could not take.
- **What was thrown over does not get in the way**: fishing it out gives way to the piece the room was made for, to a leak and to a swimmer, and comes before the lashing and the paddles.
- The knife, a sealed bundle, keepsakes and worn gear stay in the bag. A rider tied down or in the water throws nothing.
- Solo: the same with one player, who chooses what the sea keeps.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crafting-inventory`: setting a stack down, and what a full bag says, on a crossing.
- `crossing`: what a rider throws over floats like what falls in.
- `inventory-hud`: the give button and its words on a crossing.

## Impact

- Code: `set_down.gd`, `coop_session.gd`, `player.gd`, `crossing.gd`, `crossing_overboard.gd`, `overboard_tuning.gd` and its `.tres`, `rescue_point.gd`, `adrift_point.gd`, `inventory_strip.gd`, `interaction_picker.gd`, `interact_prompt.gd`, `hand_sounds.gd`, `sea_signs.gd`, three lines in `hud_text.tres`.
- The play state sent to clients gains one value for each floating thing, so both players need the same version of the game, as always. Nothing saved changes.
