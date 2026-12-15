# Design: los-prismaticos

## Context

`RouteFinds.furnish` already lays an offered route's `island_finds` (the wreck's nails, the Gulf Stream's compass and charts) at least 10 steps' walk from the landing, with dice of its own, after everything else, so nothing else on the island moves. The binoculars swim had no finds, so the item it needs was nowhere. `IslandRoutes.setup` offers whatever the layout names; the generator's route roll is untouched here, so no island's layout or hash changes.

## Decisions

- **A route find, not a new source.** One pair of binoculars on every island that offers the swim: the sandbar (always) and the reef islands that roll it. Caches, caves and traders were the review's other options; a route find ties the item to the route's island and needs no new table. One pair, never scaled by party size, like the other finds: in a party, the swim's rider rules are per swimmer, but only the starter needs the binoculars.
- **Found with the binoculars in hand.** Discovery was "the day is clear", so the swim was found at landing on every clear island, before anyone could use it. Now a player holding binoculars on a clear day finds it, which is when its hint helps (rutas-claras shows it).
- **The last island does not offer it.** The final crossing runs at least 122 s; a swimmer at 100 energy drains 1.2 a second. Rather than offer a route that drowns its rider, `RouteData.offered_on_last_island = false` leaves it out of `IslandRoutes.offered` on the journey's last island, which also keeps its finds off that island. The layout still names it, so the generator and every island hash stay as they are. Binoculars carried there say "Aquí eso no sirve de na'" (rutas-claras).
- **"Otear", a use action of its own.** ACTIVATE ("Prender", switch on) was used by the binoculars alone; it stays for things that switch on, and the binoculars get LOOK_OUT.

## Reference games

- Shattered Pixel Dungeon, `levels/RegularLevel.java` `createItems` (a level guarantees the items its own feature needs, as the key a locked room asks for): borrowed: the item a route needs is laid where the route is.
- Brogue CE, `Architect.c` `addMachines` and the key machines (`MF_GENERATE_ITEM`, `MF_OUTSOURCE_ITEM_TO_MACHINE`): a vault's key is generated with the vault; borrowed: generate the means with the lock.
- DCSS, `dgn-overview.cc` and the Shoals' depth rules (`branch.cc` `branches[]` depth limits): a branch feature is not placed where it cannot work; borrowed: do not offer the swim where it cannot reach.
- Don't Starve Together, wiki pages "Spyglass" and "Boat": the spyglass is a held tool you look through, crafted from what the world gives; borrowed: the binoculars are found, held and looked through, with their own verb.

## Risks

- The sandbar always lays a pair now, so a first run can swim to the coast cay on a clear day without building a raft. The coast cay offers only the raft, so the raft is still learned on island 2.
