# Proposal: el-cajon

## Why

The adversarial review (2026-12-10) found the biggest gap against Don't Starve Together: every island is left behind, and only the bag and the raft travel. Its step 1 is to make the raft the base you upgrade from island to island. The raft already takes seven fittings, a sail among them. Two pieces are missing: **storage that travels** and **a stove**.

## What Changes

- **El cajón** (`raft_cajon`, a VESSEL_UPGRADE fitting: 3 driftwood and 1 rope, 15 s). It gives the beached raft a shared locker of 6 stacks (data: a `VESSEL_LOCKER_SLOTS` SET 6 modifier). It stands on the land beside the raft's work point. A tap opens the cajón panel: stow the stack in hand, or take a slot's stack out. The host holds the stacks. Clients send intents through `CoopSession.request_cajon_put` and `request_cajon_take`, and see the contents through the locker's own RPC. The stacks cross with the raft (the island keeper holds them at sea) and are in the beached raft's locker on landing. If the raft is lost or wrecked, they are lost. The description and the panel both say so. Food inside turns at its carried pace. A sealed bundle goes in whole and keeps its bundle pace.
- **El fogón de lata** (`raft_fogon`, a fitting: 1 caldero and 1 rope, 10 s). It gives the beached raft a tin stove on the other side of the work point. A 1 s hold with 1 driftwood and 1 tinder lights it for 240 s. The pot (`Caldero`) sets on it and cooks exactly as on a fire. Lighting it raises smoke, as a fire does, but it is not one of the lit fires. A launch leaves the pot on the beach.
- The fitting cap goes from 8 to 10, so all nine fittings fit on one raft.
- New `RaftBaseTuning` (`raft_base_tuning.tres`): refused tags, stove fuel, tinder, hold and burn time.

## Solo

Everything works with one player, offline. `test_el_cajon.gd` covers building, stowing, taking, the panel, food turning, the crossing to the coast cay, loss with a broken raft, and cooking, with exactly one player through the real raft node. `test_el_cajon_net.gd` covers a host and a client.

## Calls made without the owner

1. The locker's interact point stands on the land beside the work point, not on the deck. Players reach it from the beach, and it does not fight the launch hold for the picker.
2. No cooking at sea. The crossing has no free spot for a stove point next to its lashing, plug and sail points, and lighting a fire on a pitching deck goes against the crossing's design. Left for later.
3. Keepsakes and the secret's hat never go in, as with the jaba. They stay on their owner.
4. One cajón per raft. A second raft that leaves by the same route before the landing adds its stacks to the same hold.
