# Design: lo-que-se-lleva-el-mar

## Shape

- `ItemData.kept_overboard` (bool, default false): the data flag. `knife.tres` sets it. `CrossingOverboard.drops(item)` is the one rule: false for null, a `KeepsakeData`, category or tag KEEPSAKE, or a flagged item.
- `OverboardTuning` (`scripts/crossing/overboard_tuning.gd`, `resources/overboard_tuning.tres`): every number and both lines.
- `CrossingOverboard` (`scripts/crossing/crossing_overboard.gd`, a `RefCounted` the `Crossing` holds as `overboard`, like `CrossingSail`):
  - `fell_in(crossing, peer)`, called from `Crossing.throw_in` on the host: reads `ToolVerbs.held_slot`, takes the stack out of the inventory and appends a floating thing (item, count, uses, freshness, lane, astern offset, times, owner).
  - `step` (host, each crossing step): sinks things past their time; gives one to the first swimmer who touches it (`take`, which keeps uses and freshness and leaves afloat what does not fit).
  - `to_array` / `read`: the play state's `"adrift"` (things without uses and freshness, plus when each rider last dropped and last lost something, for the HUD line). A client validates every row and item id.
  - `refresh` (every peer): one `AdriftPoint` per floating thing.
- `AdriftPoint` (`scripts/crossing/adrift_point.gd`, an `Interactable`): the mate's fish-out hold; it draws the item's own icon bobbing and blinking (drawing only).
- `Crossing` changes are additive: the `overboard` member, one call in `throw_in`, one in `advance`, one in `_refresh_play_points`, the play state key and the rebind for a rejoined rider. `CrossingHud.current_line` asks `overboard.line_for`.

## Decisions

1. **Astern, not where the rider stands.** The sea runs north to south past a fixed deck, so a thing let go falls behind. Landing it 1.25 tiles astern keeps it out of the touch radius of a swimmer the deck pushes to its stern edge, so it is never taken back by accident.
2. **Lane coordinates.** The thing keeps its lane while the raft is paddled sideways, exactly as flotsam does (`lane − steer.position`), so "in your lane" stays true on every peer with no extra sync.
3. **Host-owned inventories.** Uses and freshness stay on the host; clients only draw.
4. **Priority 4 for the fish-out.** The swimmer's pull handle (3) sits right beside it; the item is the one that runs out.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources. No code, data table, number or text is copied from any game.

- **Don't Starve Together** (wiki pages, in our own words; the study's row names the drowning component): *Drowning* and *Boat*: a character who ends up in the sea is put back and loses part of what they carry, some of it the thing in hand. Borrowed: falling in costs the item in hand. Rejected: the health and maximum-health penalty and the loss of several inventory items (ours is one stack, and only the hand); the item reappearing ashore (ours floats for seconds where it can be chased, which is the choice the study asks for); wet items.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: from memory only, unverified: items that fall into deep water or chasms drift or drop a level. Borrowed in spirit: what you drop is recoverable with effort. Nothing else.

## Risks

- A rider who never holds anything (an empty `held_slot`) never feels this. The item card and tool verbs already push players to hold tools.
- The swell (golpe-de-mar) and the squall now both take the hand's item; a careless rider can lose a machete. That is the intent; the knife is exempt so the run cannot be soft-locked on blade recipes.
