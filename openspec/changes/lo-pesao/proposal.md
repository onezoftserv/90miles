# Proposal: lo-pesao

## Why

Everything a player finds goes in a pocket: twelve slots, thirty of weight, and no find ever asks for a second pair of hands or a plan to get it home. The study's "Lo pesao" row asks for finds that take both hands, where two players are simply better than one and a lone player still gets there, slowly. The reefs are where the wreckage is, and the raft and other changes' favours (the lanchero's motor) need something big to be brought to them.

## What Changes

- **Three heavy finds, as data:** the *Tanque de 55* (`wreck_drum`), the *Batería de camión* (`wreck_battery`) and the *Motor fuera de borda* (`wreck_motor`). They are items (name, icon, description) that are never picked up and never in an inventory.
- **Both hands.** A heavy find lies in the world with a handle: "[E] Cargar Tanque de 55". Pressing interact takes hold and holding it carries; letting go leaves it where it is. A lone player moves it at its slow share of their speed (the drum rolls at 0.45, the battery drags at 0.35, the motor at 0.3), it trails half a tile behind them, they cannot run and cannot use an item. A second player who takes hold makes it a carry: both walk at full walking speed with the find between them. Nobody runs with one.
- **It drops** when a carrier lets go, goes down, is captured, leaves the island, walks more than 2 tiles from it or steps into water; the find never goes onto water.
- **Worth it.** The drum is a new raft fitting, the *Tanque de flote* (1 drum, 1 rope, 15 s): +30 to the raft's maximum, riding with the raft like the clavazón. A heavy find carried within reach of a build site or raft job that still needs it goes in by itself; a job ended by a launch lays it back by the raft. The battery and the motor have no recipe of their own here: another change's favour takes them through `HeavyLoads.loads_near` and `consume`.
- **It can travel.** A find left within 2 tiles of the built raft when the party launches rides with it (one per crossing) and lies beside the raft site of the next island.
- **Where they lie.** On the reefs only: 70% of reefs have one, rolled after the island is built from the island's own seed, on a free beach, shingle or reef-flat cell at least 8 tiles of walking from the landing and clear of everything else, the buried cache included. The island generator is untouched and island hashes do not change.

## Solo

A lone player rolls every find alone: slower, never impossible, and the cost is that their hands are full on the way (no running from a crab, no drinking). `test_lo_pesao.gd` runs with exactly 1 player, offline, for the roll, the fitting, the returned deposit and the cargo; one test adds a second player for the shared carry, and `test_lo_pesao_net.gd` is a host and a client.

## Numbers (provisional, all data: `resources/heavy_loads.tres`)

| What | Value |
| --- | --- |
| Reefs with a find, most per reef | 0.7, 1 |
| Roll weights (drum, battery, motor) | 3, 2, 2 |
| Solo speed share (drum, battery, motor) | 0.45, 0.35, 0.3 |
| Two carriers | 1.0 of walking speed |
| Trail, drop reach | 0.5 tiles, 2 tiles |
| Raft cargo | 1 find within 2 tiles of the raft |
| Float drum | 1 drum, 1 rope, 15 s, +30 maximum (`recipes/raft_tanque.tres`) |

## Calls made without the owner (review after playing)

1. A heavy find is a world object with a keeper, not an inventory item with a flag: two players on one item has no meaning in an inventory.
2. Carrying is a held press, like dragging a downed teammate, so there is no new key and letting go is dropping.
3. Delivery is by reach, with no prompt: rolled to the job that needs it, it goes in.
4. Cargo rides even if the raft breaks at sea (the keeper does not hear how the crossing ended).
5. The battery and the motor only matter through another change's favour; alone they are cargo.
