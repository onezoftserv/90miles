# Proposal: sin-llamada

## Why
Many friends will play with no voice call, some of them on a gamepad with no keyboard. A pair that may only use what the game gives them has the quick-chat wheel and pointing. Six things were tried on land, at sea and with one of them down: "come here", "I need water", "danger", "wait", "let's leave" and "thanks". Three could not be said at all, while four of the wheel's eight places went to dangers and finds that pointing already names. At sea the wheel also offered to point, which does nothing there. And with everybody on the ground on a crossing, the coconut in the bag was lit as if it could be drunk.

## What Changes
- The eight phrases are now: yes, give me water, watch out, come here, wait, help, thanks, let's go. "Shark", "Patrol", "Not that way" and "Food here" go: "watch out" and a point say them.
- El Recomendado's eight slogans say the same eight things, in his way.
- The wheel's hint about pointing shows only where a quick press points.
- On the ground at sea, nothing in the bag is lit as ready to drink.
- Corrections to `la-cama-de-verdad`, in its own files: a cup is drunk from the hand only by somebody thirsty enough for all of it, a homemade serum counts, a cup is not thrown at the feet of a sleeper with a full bag, and in the hurricane a friend out in the wind takes nobody's cup from the one under the roof.

## Capabilities

### Modified Capabilities
- `coop-networking`: the wheel's phrases.
- `ui-shell`: the hint under the wheel, and El Recomendado's phrases.

What is dimmed on the ground at sea is a fix towards `inventory-hud`'s rule as it stands.

## Impact
`quick_chat.tres`, `recomendado_lemas.tres`, `quick_chat_wheel.gd`, `run_hud.gd`, `inventory_strip.gd`; for the corrections `hand_over.gd`, `bag_room.gd`, `toss.gd`, `objective.gd`. No number changes. Two copies of the game of different age show different words for the same place of the wheel; nothing else depends on them.
