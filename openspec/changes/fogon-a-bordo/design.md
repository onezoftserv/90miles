# Design: fogon-a-bordo

## Shape

- **Launch.** In `IslandRoutes.request_start`, the host reads the departing structure's stove beside its fittings: `_structure_stove(route)` calls `stove_to_sea()` on the raft by method name, so the routes never name the raft. The result goes into `departure_stove[route_id]`. `RaftStove.to_sea()` returns `{lit, burn_left_s, mounted, ids, spoiled, fresh}`, where `fresh` comes from the new `Caldero.fresh_list()`. `Raft.unload_for_crossing()` no longer spills the pot, and `RaftStove.spill()` is gone. The raft and its stove are then freed as before.
- **Crossing.** `GameShell._on_route_started` passes `routes.departure_stove[route_id]` to `Crossing.launch(..., stove_state)`. The host calls `crossing.stove.seed()` after `setup`. `CrossingStove` (`scripts/crossing/crossing_stove.gd`, a `RefCounted` like `CrossingTroll`) exists on every peer. `setup` builds its `StovePoint` only on a raft whose fittings carry the `VESSEL_STOVE` flag. A client builds it again when `receive_plan` brings the fittings, and `setup` runs once only. Host state: `lit`, `burn_left_s`, `mounted`, `ids`, `spoiled`, `fresh`, `dish`, `portions`, plus line times. Hooks in `Crossing`:
  - `advance` calls `stove.step`: burn down, then out at 0. A broken deck empties it.
  - `_squall` calls `stove.douse`.
  - `play_state` and `apply_play` carry `"stove"`, a 9-value row read with type and size checks.
  - `_refresh_play_points`, `_on_player_rebound` and `_finish` call the stove too. `_finish` sets `result.stove = stove.to_land()`.
- **Eating.** `StovePoint.usable_by` asks `CrossingStove.can_eat` (aboard and untied, standing, deck intact, a portion there) and refuses while an open leak's spot is within the picker's reach. On the host, `eat`:
  - if no portions wait, cooks first: `dish_for`, `units_for`, and the raw stew cleared;
  - applies the dish's first use's effects to the eater (`EffectApplier.apply`), plus `sea_meal_morale` unless the dish is the table's bad dish;
  - takes one portion off.
- **Landing.** `IslandTravel._load` (host) calls `SandbarIsland.restove_raft(_beached_stove())` after `refit_raft` and `restock_raft`. `Raft.restove` runs `_fit_base` and then `RaftStove.from_sea`, which restores `lit` and `burn_left_s` (clamped), the pot through the new `Caldero.restore`, and lays any portions left as the dish by the stove (`Caldero.lay`). Then `push_now` sends it to the clients, whose raft holds a stove state that arrives before its fittings (`_pending_stove`).
- **Look.** `StovePoint` draws the fogón's own `StructureArtData.raft_stove` frames (lit or cold) at the deck's stern port side, with the pot drawn over it as `Caldero` draws itself. No art file changes.

## Decisions

1. **Decided: the whole stove crosses, lit or cold, with the pot on it, and the launch spills nothing,** because the spill only existed while nothing could carry the state. Carrying it is simpler than deciding when to spill, and a lost raft already loses everything on it (el-cajon decision 6).
2. **Decided: the state rides beside the departure fittings (`IslandRoutes.departure_stove`) and comes home in the host's `CrossingResult.stove`,** because those are the two places a raft's fittings already travel from the beach to the crossing and back. The cajón's cargo uses `IslandTravel` instead, because the crossing never shows it. The stove has to be on the deck, so it rides with the crossing. `CrossingResult.to_dict` leaves the stove out: clients never land a raft.
3. **Decided: a rider eats from the pot; nothing goes into an inventory,** because §8 says "Items still cannot be used at sea", and cooking into the inventory would mean either breaking that for the whole bag or carrying a dish you can't eat. This exception is narrow: only the pot that crossed on the stove.
4. **Decided: the first portion cooks the stew, as the same hold,** because the pot already cooks on a hold (no timer). Two prompts on a pitching deck ("cook", then "eat") would be noise. One verb, "Comer del caldero: Sancocho", names the dish before you commit. Cooking needs the stove lit. Portions already cooked can be eaten cold, as a cooked dish on the beach can.
5. **Decided: portions stay in the pot for anyone aboard,** because co-op riders can't hand things over at sea (coop-hands: "nothing changes hands at sea"). A pot shared at the stove is how a party shares one stew. Solo eats them one by one.
6. **Decided: a portion is the dish's own food plus 4 morale (none for the mazacote),** because hot food at sea should feel like more than numbers, and morale is the meter the crossing otherwise only takes from. The 4 sits in `raft_base_tuning.tres` for the tuning pass.
7. **Decided: the squall douses it and there is no relighting at sea,** because the brief wants a reason to light it before leaving. Relighting would need fuel and tinder from the inventory, which §8 forbids. The pot keeps its contents cold. They land in the pot, and a raw stew can still cook on the beach.
8. **Decided: the burn keeps counting on real seconds, not the sail's faster clock,** because the tin's fuel burns by time, not by miles. A 240 s burn easily covers a 60 to 120 s crossing. A stove lit early on the beach can burn out at sea, and that is the trade.
9. **Decided: stove priority 1 (level with a leak), and it yields to an open leak within reach,** because the integer ladder has no free step between a leak (1) and a paddle (0). Renumbering shoo, pull, grab and plug would also move the swell's brace, the overboard grab and the lone sail seat, which other specs and tests pin. The yield gives exactly fin, swimmer, flotsam, leak, stove, then paddle, lashing, stern line or mast.
10. **Decided: the point stands at the stern's port side (−1, 0.9 tiles),** because it mirrors the stern line at (1, 0.9). It sits out of reach of both paddles, the lashing and the bow. The mast's point (0, 0.75) is about 16.2 px away, just outside the 16 px reach.
11. **Decided: a broken raft empties it; a raft worn to 0 on arrival lands nothing,** because those are the cajón's rules (no beached raft, nothing comes ashore).
12. **Rejected for now: warming up at the stove after falling in,** because wetness and heat have their own rules (`survival-meters`) and tuning. It is a later change if playtests ask for it.

## Reference games

Read in `reference/` for ideas and structure only. DST is read through the community wiki.

- **Don't Starve Together.** Wiki pages *Crock Pot*, *Campfire*, *Boat* and *Rain*.
  - Borrowed: cooking stations can stand on a boat's deck and sail with it, so a meal at sea comes from a station you built, not from the bag.
  - Borrowed, made stronger: rain makes fires burn through their fuel faster. Our squall puts the stove out at once.
  - Rejected: the Crock Pot's cook timer. Our pot already cooks on a hold, and a timer on a 60 to 120 s crossing would need a progress UI for little play.
  - Rejected: taking the cooked dish into the inventory. §8 forbids using items at sea.
- **Shattered Pixel Dungeon.**
  - `actors/blobs/Fire.java` (`evolve`): fire is cleared where freezing is. Borrowed: an environmental beat that puts a fire out.
  - `items/food/ChargrilledMeat.java` (`cook`): meat changes into its cooked item in one step. Borrowed: our cook is one step too, the first portion.
  - Rejected: `actors/buffs/Hunger.java`'s strict starve clock. Our meters already have their own rates.
- **Brogue CE.** `src/brogue/Time.c` `extinguishFireOnCreature` and `exposeTileToFire`: deep water puts out fire. Borrowed as the squall's douse. `src/brogue/Items.c` `eat`: food is eaten from the pack at any time. Rejected at sea, where §8 keeps the bag shut.
- **DCSS.** Current `crawl-ref/source` has no food clock at all (no `eat_food`; food was removed). Rejected: dropping hunger. Our survival meters are the game.

## Risks

- Portions lie by the stove on landing even if nobody wants them. That is cheap, and it is visible.
- The yield checks leak spots within 16 px of the rider, so a leak just outside reach does not block eating. That matches what the press itself could reach.
- The stove state is host only between launch and landing. If the host leaves mid-crossing, the run ends anyway (host-lost screen).
