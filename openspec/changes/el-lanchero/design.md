# Design: el-lanchero

## Shape

- `BoatmanData` (`scripts/npc/boatman_data.gd`), `BoatmanData.of(id)` from `res://resources/npc_boatman_<id>.tres`: `accepted_parts`, `parts_needed`, `heavy_reach_tiles`, `heavy_part_worth`, `scatter_parts`, `scatter_min_tiles`, `min_stay_s`, `hurry_s`, `tow_flag`, `tow_cut`, `tow_min_left_s`, `consolation_item`, `consolation_count`.
- `BoatmanJob` (`scripts/npc/boatman_job.gd`), pure: parts given, fixed, time stayed, hurried, gone; `left_s` = the later of "his minimum stay is up" and "dusk starts" (`DayClock`); `step` returns the hurry and leaving events; `take(count)` never takes more than is needed.
- `BoatmanKeeper` (`scripts/npc/boatman_keeper.gd`), the NPC keeper's role "Lanchero" (roles: see trade's design):
  - `npc_placed`: the host scatters `scatter_parts` as ordinary pick-ups on free dry walkable cells (`NpcPlacement.free_cells`), shuffled by the run seed;
  - `talk` (host only, as every interaction): first talk is the ask; later, heavy finds beside him are consumed, then carried parts are removed from the host's copy of the inventory; `set_job(given, fixed)` to every peer and each joiner words the prompt;
  - `step`: his clock; `leave(npc_id, fixed)` to every peer removes the body (`NpcKeeper.withdraw`) and shows a `HudNotice` line. `is_gone` keeps a joiner or a reload from standing him again.
- **Heavy finds without a dependency.** `heavy_near(id)` looks for a node named "HeavyLoads" in the session and calls `loads_near` / `consume` by name. No class of lo-pesao is named here, so either change can ship first.
- **The tow** is `LancheroTow` (`scripts/npc/lanchero_tow.gd`), pure but for `applied(plan, session, tuning)`, called on one added line in `scenes/crossing/crossing.gd` right after the host rolls the `CrossingPlan`. Clients already receive the plan and never roll it, so nothing new is synced. `towed` builds a new plan: length minus the cut, squall beats untouched, other beats moved earlier by the cut, dropped if they fall before 0 or inside the squall's blow. `without_worst` is the fallback for a short crossing.

## Reference games

`reference/` is not cloned in this checkout, so no roguelike source could be read or cited (task 4.1). Nothing is copied from any game.

- **Shattered Pixel Dungeon / Brogue CE / DCSS.** From memory only, unverified: quest givers who want things found on the same level, with the reward lost when you leave it. Borrowed: the favour belongs to one island and ends when the party sails. Rejected: none of them puts a clock on the giver himself; ours does, because dusk is when the patrol's light makes a boat with a running motor a bad idea.
- **Don't Starve Together** (wiki, own words; `docs/REFERENCE_DST.md` and our study's row for this change):
  - *Wagstaff* during the *Moonstorm*: a figure who asks for particular tools one at a time and gives up if they do not come quickly. Borrowed: a named list of accepted things, a short patience, and that he leaves rather than punishes. Rejected: the per-tool timer and the chase after him; ours is one clock for the whole job.
  - *Boat* travel in general: nothing tows a boat there. The tow is our own.

## Decisions (made without the owner, for review)

1. 3 parts of 4 scattered: one spare, so one bad spot never fails the job.
2. Minimum stay 150 s, so a party that lands at dusk still has a chance.
3. Cut 35 %: on the shipped crossing lengths that is roughly one beat and its approach.
4. The tow is spent by the next crossing even if that crossing fails.
5. He leaves at dusk even with a fixed motor; the tow is already owed.
6. No sound for his motor or his leaving.

## Risks

- lo-pesao renaming its keeper node or its two methods silently turns the heavy route off; `test_el_lanchero.gd`'s heavy test then reports pending rather than passing. On 2026-12-10 it ran and passed.
- A crossing change that rolls the plan elsewhere must keep the `LancheroTow.applied` call.
