# Design: salpreso

## Shape

- `ItemData.spoil_s`, `dries_into`, `dry_time_s` (additive). `InventorySlot.spoil_left_s`. `Inventory.add(..., spoil_left_s)`, `spoil(delta)`, `spoils(id)`, `take_from_slot`, and the fourth number of `to_net` / `from_net`.
- `Spoilage` (`scripts/crafting/spoilage.gd`, static, pure): the state of a slot, the use as it goes for that state, the item line's label.
- `FoodTuning` (`scripts/components/food_tuning.gd`, `resources/food_tuning.tres`): every number of the three food changes.
- `ItemUser.use` applies `Spoilage.action_for`; `InventoryStrip` shows the label and that use's effect line; `StripSlot` tints the icon.
- `Tendedero` (`scenes/structures/tendedero.gd/.tscn`): the rack. `FoodPoint` (`scripts/crafting/food_point.gd`): an interact point whose prompt, hold and offer its structure answers per player.
- `FoodSpots` (`scripts/crafting/food_spots.gd`): the host lays salt (and `enredado`'s net) as ordinary pick-ups after the island is furnished, from dice of its own.
- `RecipeData.ground_in_hand_ids`, read by `Crafter.ground_recipe`.

## Decisions

1. **Per stack, as seconds left.** The host keeps seconds; the wire carries whole percent rounded up, so a stack's entry changes at most 100 times in its life and reads 100 until a full percent is gone (existing "nothing changed" comparisons of `to_net` hold).
2. **A unit joining a stack averages in** (count-weighted). Taking units out leaves the rest as it was.
3. **Entries of items that never spoil are unchanged**, and `from_net` still takes three numbers, so nothing else that reads the form changes.
4. **The use is scaled, not the item.** A copy of the use with weaker gains; effects with a duration, a delay or a limit are left alone. `UseOutcome`'s "would change nothing" still runs on the item's own use.
5. **`changed` is emitted only when a state turns**, not every tick, so the HUD does not redraw each frame.
6. **The rack costs wood, not rope**, and is gated on the catch in hand so it never competes with the fogatica for the ground prompt.
7. **Food on the line keeps its own clock.** Otherwise a rack would be a free larder at night.
8. **Salt is a pick-up laid by the host**, not a new kind of terrain or point: nothing to sync, and the generator's own rolls are untouched (the island hashes stay).

## Reference games

`reference/` is not cloned in this checkout; nothing was read from the three roguelikes' sources. From the project's study and `docs/REFERENCE_DST.md`; no code, data table, number, name or text is copied.

- **Don't Starve Together** (wiki pages, in our own words):
  - *Spoilage*: food has a freshness that runs down through stages, each worth less. Borrowed: a perish time on the item and three stages. Changed: one value per stack, our own thresholds and factors, harm only at the last stage. Rejected for now: places that slow or speed it (cold box, heat, wetness).
  - *Drying Rack*: a structure that turns raw meat into a form that keeps, stopped by rain. Borrowed: the rack and the rain rule; ours also stops at night and lets the food rot on the line.
  - *Salt Crystals*, *Salt Box*: salt as the keeper of food. Borrowed as an idea only: our salt is scraped from the island's rock and makes one piece keep for good.
  - The study names `components/perishable.lua`, `dryer.lua`, `preserver.lua`; they were not opened.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: the project notes record none of them with food that spoils in the pack over time in a way we use (DCSS dropped its rotting chunks, which is the caution: rot must be readable and never a chore). Borrowed: nothing. Checking their sources is open (tasks 5.2).

## Risks

- A long stay could leave a careless player with only rotten food; the harm is 12 health per piece and the item line says "(podrío)" before the bite.
- Other changes that add food must give it a `spoil_s` or it keeps for ever (`test_salpreso.gd` lists which do).
