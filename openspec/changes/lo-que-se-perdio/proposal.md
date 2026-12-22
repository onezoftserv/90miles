## Why

A review of main found four things a friend who joins, or drops and rejoins, does not get: the islands the party stood on (the needle is offered again, passed forks have no island in ink), Caridad's beam on the final crossing, the sunk almendrón's absence, and the secret cay's open chest. The specs already ask for all of them.

## What Changes

- The run flags go out **before** the world state, on a join and on a rejoin.
- The world state carries the **island history**, checked like its neighbours.
- The chest tells a joiner **once they have built the cay**.
- **Solo:** nothing changes for one player offline; nothing is sent.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `coop-networking`: "Run flags on every peer".
- `guardacostas-stealth`: "Island history".
- `secret-cay`: "Same chest for everyone".

## Impact

- `scenes/net/coop_session.gd`, `scripts/levels/island_travel.gd`, `scenes/structures/chest.gd`.
- Tests: `test_lo_que_se_perdio.gd` (1 player) and `test_lo_que_se_perdio_net.gd` (join and rejoin).
