# Proposal: fogon-a-bordo

## Why

`el-cajon` gave the raft a tin stove (`raft_fogon`), but it is only useful on the beach. At sea nothing cooks: the stove's state is dropped at the launch and a launch spills the pot by the raft. A stove you carry should earn its place on the crossing too, without building a whole cooking-at-sea system. This change closes el-cajon's task 2.2.

## What Changes

- **The stove goes to sea.** A launch no longer spills the pot. The host reads the beached stove as the route starts (`Raft.stove_to_sea`, kept in `IslandRoutes.departure_stove` beside the departure fittings) and seeds the crossing's new `CrossingStove`. A stove lit on the beach keeps burning, and its burn time keeps counting. The pot keeps its raw stew.
- **Eating from the pot at sea.** A fitted raft's deck has a stove point (`StovePoint`, prompt `fogon_eat` "Comer del caldero: Sancocho"). A rider aboard and untied holds interact for 1 s to eat one portion straight from the pot. The first portion cooks the stew with the pot's own table (`CalderoTable.dish_for` and `units_for`), so the dish is the one the beach would give, and it needs the stove lit. The other portions wait in the pot for anyone aboard. A portion gives the dish's own food plus 4 morale (none for the mazacote). Nothing goes into an inventory.
- **The squall douses it.** The squall's hit puts the stove out, and there is no relighting at sea. Light it before you leave, not during. A broken raft takes the stove and the pot down.
- **It lands with the raft.** What is left goes into the host's `CrossingResult.stove`, which is never sent. The beached raft's stove takes it back (`RaftStove.from_sea`): burning or cold, the pot with its raw stew, and the portions of a stew cooked at sea laid by the stove. No beached raft means it is lost, as with the cajón.
- **Press order.** Stove point priority 1, and it yields to an open leak within reach. The order becomes: fin, swimmer, flotsam, leak, stove, then a paddle, the lashing, the stern line or the mast.
- **A narrow exception to "Items still cannot be used at sea"** (`docs/GAME_DESIGN.md` §8). Riders still use nothing from their inventories at sea. Only the pot that crossed on the stove can be eaten from.
- Co-op: the stove travels in the crossing's play state (`"stove"`) on the `Crossing` node every peer has. A client's stove is built when the plan brings the fittings, and a client's hold is a normal interact the host resolves.
- Data: new "At sea" group in `raft_base_tuning.tres` (point offset, priority, hold, morale, line time, the two lines). Two prompt entries in `hud_text.tres`.

## Solo

Everything works with one player, offline. `test_fogon_a_bordo.gd` lights the stove on the sandbar, sets a stew, launches, eats at sea, crosses and lands at the coast cay with the stove burning and the portion left lying by it, all through the real shell. It also lands a stew nobody ate and cooks it on the beach. It covers burn-out, the squall, press order, a tied rider, a broken raft and the play state. `test_fogon_a_bordo_net.gd` covers a host and a client.

## Calls made without the owner

1. Eating straight from the pot, not cooking into the inventory, keeps "items cannot be used at sea" true for everything a rider carries.
2. No warming up after falling in. Wetness and heat are their own systems. Left out to keep this small.
3. The pot no longer spills at launch, lit or cold, because the state now has somewhere to go. This replaces el-cajon's "A launch leaves the pot on the beach". El-cajon is not archived yet, so its delta sentence is updated to match.
