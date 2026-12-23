## Decisions

- **D1. The landing says what it laid.** `IslandTravel.brought_pickups` holds what a landing laid of the party's own (a raft that came apart, a stew cooked at sea), so the keeper does not take it for the island's.
- **D2. One count for what is about.** Racks, sticks and pots are counted with the bags. The stove that crossed is then cut down to what is still about, as the cajón is, so nothing comes back twice. A swig in a pot counts as one use of its bottle.
- **D3. No room, at the feet.** Stacks with no slot stay in the arrival's bag and lie by the player, so the next going on has them too.
- **D7. A raft lost since the landing.** The landing brought a whole raft and none is left: its heavy finds ride in again and its cajón's load is laid round the site, with no salvage of the raft itself.
- **D4. Going on is not a restart of the island.** The hurricane keeps the time left of its warning, and one that has passed does not come again. A restart of the island still brings its own.
- **D6. The storm's care is kept.** Whether the beached raft is tied (`raft_tied`) goes with the stay and is put back on the raft once it has landed again. So is each boat the hurricane decides (`storm_carriers`, read from its tied and lost flags): a boat that only left with riders who never arrived is not kept as gone, or going on would strand them.
- **D5. New keys only.** `squall`, `storm_passed`, `carriers_gone`, `raft_tied`, `storm_carriers` and `pots_counted` are added to the stay's cost. A run kept before has none and goes on as it did.

## References

This only restores rules already decided, so nothing new is borrowed from the reference games.
