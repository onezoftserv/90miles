# Design: lo-pesao

## Shape

- `HeavyRow` and `HeavyTable` (`game/scripts/interaction/`, `resources/heavy_loads.tres`): the finds, their roll weights and solo speed shares, the placement rules and every carrying number. Loaded lazily (`HeavyTable.standard()`).
- `HeavyLoads` (`heavy_loads.gd`) is the island's keeper, after the pattern of `BuriedCaches`: `SandbarIsland.furnish` adds it to the session on every peer, so it goes with the island's furniture. `pick` works out the finds from the built layout and a seed made of the layout's rows and the island's place in the journey, so every peer has the same finds with nothing sent and the generator untouched. It avoids everything that stands on the island and the buried cache's cell.
- `HeavyLoad` is one find (a Node2D with the item's icon and a `HeavyHandle`). `HeavyHandle` is an `Interactable` with no hold: `use` asks the keeper to `take`, `release` to `let_go`, as `DragHandle` does for a downed teammate, so the host's `InteractionHold` and the HUD's prompt needed no change.
- The host's keeper steps each carried find: carriers who can no longer carry let go; a lone carrier's find trails them by the gap, two carriers' find sits between them, and it never moves onto water; a find within reach of a build site or raft job that still needs its item goes in (`BuildSite.take_unit`, which `RaftJob` extends to remember whose it was).
- `PlayerBody` gains `heavy_hands` and `heavy_factor`, set by the keeper on every peer from who carries what. With heavy hands the step's intent never runs and the speed factor is multiplied, on the host and in the owning client's prediction alike; `UsePlan.actor_reason` refuses any item use.
- The wire: `receive_load` (reliable; a find's item, place, carriers and whether it is used up; the index right after the last adds a find the host laid), `receive_spots` (unreliable, ordered, at most every 0.1 s while any find is carried) and `request_state` (a client asks once its keeper exists; a joiner gets it with the session's join state). A client's copy applies only well-formed finds and eases to the host's positions.
- Cargo: when `IslandRoutes.route_started` fires, the host's keeper uses up the finds beside the raft (up to the table's count) and notes them in a session meta with the island's journey index; the next island's keeper lays them beside the raft site and clears the note. A note from the same or a later index (a new run) is dropped.
- `Raft.end_job` lays a returned heavy deposit back by the work point instead of putting it in an inventory.
- `raft_tanque.tres` is an ordinary fitting (`integrity_delta` 30).

## Decisions

1. **A keeper, not the session's spawner.** The spawner's payloads are checked in `CoopSession`, which this change does not own; a deterministic keeper needs no new payload kind and follows the caches' proven shape.
2. **Slow, not locked.** A lone carrier moves at a share of their own speed, so sunstroke and crouching still stack; the cost alone is time and empty hands.
3. **Two is full speed, never faster.** The pair walks; running is off for everyone with heavy hands, so a find is never a way to outrun anything.
4. **Hands follow the keeper on every peer.** The owning client predicts its own movement, so it must know its hands are full; it reads them from the keeper's synced carriers, and the host's state corrects the few frames before the message arrives.
5. **No pick-up.** The items set `can_pick_up = false` and a spawn weight of 0, so no chain, cache or trader can put one in a pocket.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from `docs/REFERENCE_DST.md` and the study's row. No code, data table, number or text is copied from any game.

- **Don't Starve Together** (wiki pages as the notes name them, in our own words):
  - *Suspicious Marble* and the other heavy sculptures: some finds are carried on the body instead of in the pack, slow the carrier and make the trip itself the cost. Borrowed: a find that takes the hands and slows. Rejected: the solo-only carry and a beast of burden; ours is built for a second pair of hands, and the lone player rolls it.
  - *Boat* (things set on the deck travel with it): borrowed for the cargo rule, reduced to one find beside the raft.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: their heavy things are inventory weight or strength checks, a number and not a second player; nothing borrowed. Brogue's allies that carry are companions, which is another change.

## Risks

- A find can be left where it blocks nothing (it has no collision), but it can be rolled far from anywhere useful; it never disappears, so it can always be fetched.
- The run bot ignores heavy finds; the float drum makes a reef's raft 30 sturdier for 1 rope and a slow walk, which the balance run does not measure.
- With five fittings a raft's fittings line overflows (see `vela-de-lona`).
- The carried find has no sound and no rolling animation; two carriers lift the icon 4 px.
