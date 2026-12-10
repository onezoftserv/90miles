# Proposal: jaba-amarra

## Why

Twelve slots fill fast, the gull takes the first food it sees in a hand, the night crabs and thieves carry food off, and a fall overboard takes what the rider held. The DST study (`docs/REFERENCE_DST.md`; engagement review row "Jaba amarrá") asks for a sealed bundle: several stacks in one slot that thieves cannot rob and that floats. It costs a rope every time, which is the raft's material, so it is a decision.

## What Changes

- **An open bundle on the ground.** With a *trapo* (cloth) in hand and a rope carried, holding interact 3 s spreads a **jaba abierta** where the player stands: no bench, so it works on a reef. A press with any stack in hand puts the whole stack on it ("Echar en la jaba: …"), up to 4 stacks. With nothing in hand to put, a 2 s hold ties it ("Amarrar la jaba") and the **jaba amarrá** goes to the player's inventory as one slot. An empty one is picked up again for its cloth and rope.
- **Sealed.** Nothing reaches what is inside: the bundle is not food, so the gull, the raid crabs and the night thief pass it by; recipes, the fire and uses do not count it; it is handed to a teammate whole. It weighs what it holds plus the cloth. Keepsakes, secret items and another bundle never go in. Whoever searches a captured player opens it: a capture takes the fire sources out of a bundle too.
- **It floats.** A rider who falls in with the bundle in hand keeps it (`kept_overboard`): the sea takes loose things, never a tied bundle.
- **Opening is a short hold.** The use button on the bundle ("Abrir", 1.5 s) brings out every stack that fits, as it went in (count, uses left, freshness). What does not fit stays tied. When the last stack is out the cloth is left in its place; the rope stays in the knots.
- **Decision: freshness keeps running inside, at the same pace.** A rag keeps the gulls out, not the heat (`jaba_tuning.tres` `spoil_factor = 1`, so the owner can slow it with one number). The bundle protects against theft and loss; `salpreso`'s salt and rack remain the only way to stop the clock.
- **The card lists what is inside** ("2 Pescado crudo, 1 Coco").

## Solo

One offline player makes, fills, ties and opens a bundle alone; nothing needs a teammate (handing a bundle over is optional). Tests run with exactly 1 player, offline (`test_jaba_amarra.gd`), plus one host-and-client test (`test_caldero_jaba_net.gd`).

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Open bundle | 1 cloth + 1 rope, 3 s, cloth in hand | `recipes/jaba_abierta.tres` |
| Stacks | 4 | `jaba_tuning.tres` `max_stacks` |
| Tie hold | 2 s | `tie_hold_s` |
| Open hold | 1.5 s | `items/jaba_amarrada.tres` use `time_s` |
| Left when emptied | 1 cloth | `leaves_item_id` |
| Never inside | keepsakes, secret items | `refused_tags` |
| Freshness inside | ×1 (the same) | `spoil_factor` |

## Calls made without the owner

- The bundle is filled on the ground from the hand, not from a panel: the game's idiom is "the item in hand decides", and it needed no new screen. The cost is that a bundle cannot be made at sea.
- A rope per bundle, lost on opening. A free bundle would simply be 9 extra slots.
- A trader gives nothing for a bundle, and an inspector's search does not look inside it yet (see Risks in design.md).
