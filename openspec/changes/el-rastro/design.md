# Design: el-rastro

## The rule

`SearchCapture` (the shore soldier's brain) gains one step at the end of a point search:

1. When a chase by sight breaks (`_lose`), the soldier remembers the player it lost, the place it lost them (`lost_at`, already searched by it) and `track_reads` reads.
2. When its point search of that place ends with nobody found, it reads the tracks: if the lost player is still a target (not captive, downed, dropped or gone), stands on a land cell (`CreatureNav.is_open(world.nav.land, cell)`), and is within `track_tiles` of the searched place, that cell becomes its new lost position (`lost_at`, and for a squad `PatrolRoute.soldier_lost`, which hands the LAST_KNOWN point to this soldier). One read is spent. It walks there and searches it the usual way, and a player found by that search is exposed as before.
3. Otherwise, or when a search of a tracked place also finds nobody and no reads are left, the tracks are given up. A new chase forgets them.

The read is deterministic, not a roll: everything in the stealth layer so far is deterministic, and the tests and the run bot depend on it.

## Numbers

| `patrol_boat.tres` | value | why |
| --- | --- | --- |
| `track_tiles` | 10 | A soldier loses you within its 8-tile sight, walks there at 3 tiles/s and stands 3 s: about 4 to 6 s. Crouch-walking that long covers a few tiles, so a player who hides near is found; a player who gets up and runs on (6 tiles/s) clears 10 tiles easily. 10 is also the boat's `chase_break_tiles`, the distance the game already uses for "far enough". |
| `track_reads` | 1 | One follow-up keeps the squad's 180 s search from turning into a hunt that never ends: a player who moves again before the second search is free. |

## Decisions

- **D1. Hidden or not.** The read finds a crouched player too: that is the point. A player standing in the open would be seen by the cone anyway when the soldier arrives.
- **D2. Water keeps no tracks**, so the sea stays the reliable way out, as in guardacostas-capture (a soldier never enters deep water) and its "the shallows break the chase".
- **D3. Not a scent map.** Brogue's monsters follow a scent trail step by step; here the soldier jumps once to where the player is, which is cheaper and easier to read on screen (it walks straight to your bush).
- **D4. Kept from guardacostas-capture §5:** hiding still breaks a chase by sight at once. Only what happens after the search changes.

## Reference games

- **DCSS** `crawl-ref/source/mon-behv.cc`, `handle_behaviour` and the monster's `foe_memory`: a monster that loses sight of you keeps a memory; when it reaches your last known position it makes a stealth check, and if you fail it learns your *current* position and follows "for a few moves (smell and intuition only go so far)". Borrowed: exactly that shape, arriving at the last known place and then learning where you are now, made deterministic with a distance limit instead of a stealth roll, and a fixed number of reads instead of a decaying memory.
- **Brogue CE** `src/brogue/Monsters.c`, `scentDirection`: a hunting monster that lost sight follows the player's scent map downhill. Rejected as a mechanism (D3), kept as the idea that a pursuer does not simply stop where it last saw you.
- **Shattered Pixel Dungeon** `actors/mobs/Mob.java`, `Hunting.act`: with the enemy out of view a mob keeps walking to the last target cell and turns to wandering when it gets there. That was our soldier before this change; it is the "too easy" the owner felt once the soldier outran a player.
- **Don't Starve Together** (wiki pages "Bush Hat", "Hound"): the Bush Hat hides you only while nobody is already chasing you closely; hounds are escaped by terrain and preparation. Borrowed as an idea: cover must be used before or well away from a pursuer, not two steps in front of it. Rejected again (guardacostas-capture §5): hiding never working once seen.

## Measured

- The run bot does not hide by sight-breaking and slipping on (it hides by rule from boats and squads), so tracking does not move its table; the rebalance thread measured it in the same tree (see la-medida's design).
- `test_search_capture.gd` and `test_capture_solo.gd` pin the four outcomes.

## Fairness

- On the sandbar and coast cay the scrub patches are small (guardacostas-aprieta "Fairness"). The way out is now: break sight, then cross open ground to cover more than 10 tiles off, or reach the water. Most land cells are within a few tiles of the sea, so the water is usually the answer. If it plays too hard, the levers are data: `track_tiles` 10 to 7, or `track_reads` 0.
