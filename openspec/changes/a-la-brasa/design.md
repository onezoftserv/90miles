# Design: a-la-brasa

## Shape

- `Asador` (`game/scenes/structures/asador.gd`) is a `Node2D` child every `Fire` has, made by `Asador.attach_to` in the fire's `_ready` and, for a spawned fire, in `attach_sync` before the spawn's first state lands (the pot's pattern). It owns a `FoodPoint` at the pot's priority (2), so its owner answers for what a press does: `point_prompt` gives `roast_put`, `roast_take` or nothing, `prompt_target` names what is in hand or what taking gives.
- State: `item_id`, `count` and `cooked`, synced from the host by a second `MultiplayerSynchronizer` rooted at the fire (`Asador.sync_for`, made with `SitePlacer.state_sync`), so it travels with the fire's spawn and a late joiner gets it. The host alone holds `cook_left_s` and the raw pieces' freshness (`spoil_left_s`), which only the host's take reads.
- The host steps the sticks in their `_physics_process` (`advance`): raw pieces spoil, and while the fire's `lit` is true the roast counts down. A press reaches `_on_interacted` on the host, which runs `put_from` or `take` by the same `point_prompt` every peer's HUD reads.
- `put_from` takes what fits from the held slot (`Inventory.take_from_slot`), keeps the lower freshness of the two batches, and sets the roast to the item's `cook_time_s`. `take` adds `yield_id()` with `yield_fresh()` (`Inventory.add` with a freshness), leaving on the sticks what does not fit.
- `Fire` gains three lines: it makes the sticks, adds their synchronizer, and on a fogatica's end calls `roast.spill()` (the pieces become pick-ups where it stood through the session's `spawn_pickup`, found by walking up the tree).
- `Caldero.sticks_busy()` reads its sibling sticks' `count` by node name (no typed reference, because the sticks read the pot back the same way) and `PROMPT_SET` requires it to be false.
- `CraftingTuning.roast_slots` (3) is the one number; each item's time is its own `cook_time_s`.
- Drawing: the pieces' own item icons at 10 px, 5 px apart, over a one-pixel stick in the dark wood outline tone, centred 9 px above the fire's foot. The roasted icon replaces the raw one when done. No new art file.

## Decisions

1. **Roasting is a structure on the fire, not an item use.** "Items cannot be used at sea", item uses are the hand's, and a use that needs a nearby fire would need a new kind of condition. The sticks reuse the pattern that the rack, the trap and the pot already teach: the item in hand decides, one press, and the prompt says what the press will do.
2. **A stack at a time, three at most, one kind.** One press per piece would be a chore for a stack of two fish; a stack goes on with one press. Three is the pot's most, so the fire does not become a better pot. One kind keeps the state three synced values and the take one stack.
3. **More starts the roast over.** The rack's rule (adding more restarts the drying time): simple to explain, and it keeps one timer.
4. **The item's own time, at the fire.** `cook_time_s` is data already (15 to 25 s), long enough that roasting is a short stay by the fire at night, short enough to be worth doing for one fish.
5. **Half the spoilage undone.** A roasted piece's freshness is the cooked item's keeping time times (1 + the raw piece's share left) / 2. A fresh fish comes off fully fresh (1800 s), a half-gone fish three quarters fresh, and a rotten fish rotten: the fire does not launder podrido food, like the pot.
6. **Give way to the fire's own prompts.** With wood or a tool in hand the sticks offer nothing, so a fire burning low still takes wood and a patrol on the horizon still gets "Apagar" with the knife in hand while fish roast (the pot's decision 2). An empty hand or other food that roasts takes the pieces off.
7. **The pot and the sticks never share a fire.** Both would answer the same press with food in hand; one fire, one way of cooking at a time keeps every prompt unambiguous.
8. **A dead fire keeps its pieces.** A put-out fire (embers) still holds them; they spoil raw until it is relit and goes on roasting. Only a fogatica, which leaves nothing, drops them.
9. **The island only.** The raft's fogón keeps its pot and portions; roasting at sea would need "items at sea" rules. Recorded as a follow-up.

## Reference games

Read in `reference/` (cloned for this thread) and in `docs/REFERENCE_DST.md`; ideas only, no code, data, names or text of any game.

- **Don't Starve Together**
  - *Cooking* (wiki page "Cooking"): any lit fire cooks raw food, which makes it safer and lets it keep, and cooking halves the spoilage built up. Borrowed: any lit fire, a ground fire included; the raw poison roll gone; half the spoilage built up undone. Rejected: one item at a time in about a second, because our items carry their own `cook_time_s` and a short stay by the fire at night is the point; and cooking anything (only items that name a cooked form roast here).
  - *Spoilage* (wiki page "Spoilage"): cooked meat keeps longer than raw. Borrowed through the data: every roasted form keeps 1800 s against the raw 900 or 1200 s.
  - *Drying Rack* (wiki page "Drying Rack"): the rack's restart rule was already ours (`salpreso`); the sticks use it again.
- **Shattered Pixel Dungeon** (`items/Heap.java` `Heap.burn`, `items/food/MysteryMeat.java` `MysteryMeat.effect`, `items/food/ChargrilledMeat.java` `ChargrilledMeat.cook`): mystery meat eaten raw rolls a bad effect (burning, roots, poison, slow), and meat lying in fire becomes chargrilled meat, which is safe. Borrowed: the risk lives on the raw item and fire removes it; a whole pile turns at once. Rejected: cooking by setting the floor on fire, which in our game would be the island burning.
- **Brogue CE**: no cooking; its food never spoils or turns. Nothing borrowed.
- **DCSS**: chunks, rot and eating were removed from the game's food system; nothing in the current source to borrow.

## Risks

- A player can still eat raw food and roll the poison; nothing forces roasting. The prompt by any lit fire with raw food in hand is the lesson.
- Roasted food makes the run easier for players who light fires; the run bot neither lights fires nor cooks (`test_run_bot.gd` unchanged).
- A fogatica's spilled pieces lie as pick-ups, and pick-ups carry no freshness (the pot's known risk).
