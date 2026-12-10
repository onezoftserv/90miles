# Design: enredado

## Shape

- `HandWork` (`scripts/crafting/hand_work.gd`): an `Interactable` the player's `Crafter` makes as its child, like `GroundCraft`. It follows the body, is offered only to its own player, and answers `verb_for(by)` from the item in hand, the terrain underfoot and the thieves in range; `hold_time_for` and `prompt_id_for` follow the verb, so the host's hold, the HUD's ring and the prompt agree. The host's `work` does the cast, the throw or the untangling when the hold completes.
- `GroundCraft.usable_by` yields while `HandWork` offers something, so the two never tie.
- `Creature.tangled_s` (host) and `tangled` (synced): `Creature.advance` returns before anything else of the creature runs. `NetOver` draws the net on every peer.
- `items/net_tangled.tres` (the same durability as the net, no capabilities), `FoodTuning`'s net numbers, `FoodSpots` lays the washed-up net.

## Decisions

1. **One point, three verbs, by priority.** A throw is urgent (priority 2: it beats a pick-up underfoot); a cast and untangling wait behind everything in reach (priority -1, the ground craft's), so a lobster in its trap in the shallows is still taken first.
2. **Thieves are told apart by their brain** (`NightRaid`, `NightThief`), not by creature id: a new thieving creature is netted with no change here.
3. **The tangle is on the creature, not in its brain.** One early return in `Creature.advance`; no brain file changes, and the raid's own clock keeps running, so a raid can end while its crabs are tied up.
4. **The tangled net is another item id in the same slot.** The slot's uses carry over, the HUD shows a different icon and name, and the tangled item simply lacks the capability that casts and throws.
5. **Numbers in one tuning file**, with the dice replaceable (`HandWork.roll`).

## Reference games

`reference/` is not cloned in this checkout; nothing was read from the three roguelikes' sources. No code, data table, number, name or text is copied.

- **Don't Starve Together** (wiki pages, in our own words):
  - *Freezing* (the state a creature is put in by cold attacks): a creature held still for a few seconds, which then carries on. Borrowed: a short hold on a group that buys time and does no harm. Changed: ours is a net, lasts a fixed time and costs the tool. The study names `components/freezable.lua`; it was not opened.
  - *Ocean Fishing* was looked at for the cast and rejected: a rod, a float and a fight per fish is a mini-game; ours is one hold.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: all three have a thrown net or web that holds a creature for some turns (recorded in the project's study, not read from source here). Borrowed: "held, not hurt, and it ends by itself". Checking is open (tasks 4.2).

## Risks

- 8 s solo is short if the water is far: the fogatica stays the real answer; the net is the emergency one.
- A net and a rack make fish plentiful on an island with shallows; `salpreso`'s clock and the 15 uses are the limits.
