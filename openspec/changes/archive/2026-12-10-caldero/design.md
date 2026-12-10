# Design: caldero

## Shape

- `CalderoTable` (`game/scripts/crafting/caldero_table.gd`, data in `game/resources/caldero.tres`) holds every id and number: the pot's item, 2 to 3 ingredients, the cook hold, the ingredient rows (`CalderoIngredient`: item id, cook tags), the tags that are food of substance, the dish rows (`CalderoDish`: `all_of`, `any_of`, `none_of`, tried in order), the bad dish, and the midday heat of a fire. `dish_for` and `units_for` are pure, so the host's cook and every peer's prompt read the same answer. A new ingredient or dish is a row; no script names a dish.
- `Caldero` (`game/scenes/structures/caldero.gd`) is a child every `Fire` has. It owns a `FoodPoint` (the interact idiom of the rack and the trap: what it offers follows its state and the item in the player's hand). State: `mounted`, `stew` (the ids, comma-joined) and `spoiled`, which a spawned fire syncs to every client through a second synchronizer rooted at the fire (`Caldero.sync_for`), so it travels with the fire's spawn and a late joiner gets it. The host alone holds each unit's freshness, to give raw food back as it was.
- `Fire` gains four lines: it makes its pot (`Caldero.attach_to`, before the spawn in `attach_sync`, else in `_ready`), spills it when a fogatica dies (`pot.spill()`: the pot and the raw food become pick-ups where it stood), and calls `FireHeat.warm` while lit.
- `FireHeat` (`game/scripts/crafting/fire_heat.gd`): host only, adds the table's Calor per second to each living player within its tiles of a lit fire while the fire's `ClimateState.midday` is true. A fire with no sky (a bare test fire) warms nobody.
- Items: `caldero`, `sancocho`, `sancocho_salao`, `sancocho_sazonao`, `compota`, `mazacote` (7 icons with the bundle's, hand-drawn to the master palette). `canned_food` gets `durability = 1` and `remainder_item_id = caldero`.

## Decisions

1. **State on the fire, choice from the hand.** A list of ingredients would need a new panel. The game already has "the item in hand decides" (tool verbs, the rack, the trap), so each ingredient is one press with it in hand, and the prompt says what the press does and, for the cook, the dish it will give.
2. **The pot's point outranks feed and put-out only when it has something to say.** It answers for the pot in hand, an ingredient in hand, or an empty hand. With anything else in hand it offers nothing, so a patrol on the horizon still gets "Apagar" at once: select the knife.
3. **Tags in the table, not on `ItemData`.** `DataEnums.ItemTag` is append-only and saved as integers in every item; cook tags as names in one table are additive and keep "adding a crab never edits a script".
4. **First matching row wins; the rest is mazacote.** Simple to read and to tune. Priorities by weight are a later step if rows multiply.
5. **A serving per piece of substance.** Salt and seasonings upgrade the pot without adding servings, so a third slot is a real choice: one more fish (a serving) or the salt (they all keep).
6. **A rotten piece spoils the pot.** The pot does not launder *podrío* food; it gives one mazacote, fresh.
7. **One swig, not the bottle.** An ingredient with uses (rum) gives one use; taken back raw, it returns as one use.
8. **Midday heat ignores shade.** It is the fire, not the sun. 1 Calor/s within 2 tiles is a third more than the sun's own 0.75/s; in shade the net is a slow rise.

## Reference games

`reference/` is not cloned in this checkout; nothing was read from the three roguelikes' sources, and no code, data table, name or text of any game is used. The ideas below are from the project's own notes (`docs/REFERENCE_DST.md`) and the wiki pages they name, in our own words.

- **Don't Starve Together**
  - *Crock Pot*: a pot that takes several foods, reads them as categories, picks a dish by priority and always gives something. Borrowed: categories on ingredients, ordered rows, a guaranteed fallback with a Cuban name. Rejected: four mandatory slots (ours is 2 or 3, so a lone player on a poor reef can cook), a built station (ours is a carried can on any fire), weighted category totals, and dishes worse than their parts (ours beat the raw piece; the cost is the fire, the time and the midday heat).
  - *Cooking*: a lit fire makes raw food safe. Borrowed through the pot: nothing cooked carries the raw poison roll.
  - *Spoilage*: cooked and preserved food keeps longer. Borrowed as the salt row; `salpreso` already owns the clock.
  - *Overheating*: fires are a heat source that hurts in the hot season. Borrowed as the midday rule, with our own number and no hot season.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: the project's notes record nothing on cooking from these three; nothing is borrowed or rejected here.

## Risks

- Every can now leaves a pot (stack 2, 0.4 each); a hoarder's inventory fills with tin. A pot is cheap to drop by not picking it up, but there is no drop action; a later change may let two pots be traded.
- A fogatica that dies drops raw food as fresh pick-ups (pick-ups carry no freshness).
- The midday heat applies to every lit fire, the bench's too; the run bot (seed 1, attentive solo) still wins.
