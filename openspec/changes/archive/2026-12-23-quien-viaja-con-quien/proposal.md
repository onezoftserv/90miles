## Why

A review found four faults in how companions and rejoining players are remembered: going on with a party's run drowned a companion who had crossed without the host; a companion left on an earlier island still took an inner tube; a friend removed and joining again was renamed "Papo 2"; and after going on, Yunior followed the host whoever had fed him first.

## What Changes

- Going on lands the companions who were aboard beside the host.
- A crossing's riders and route are forgotten once its companions have landed.
- A removed player's name leaves the roster on every peer.
- The run kept holds who fed Yunior, and gives him back to them when they return.
- Solo: the tube rule holds for one player offline; one player hosting keeps their own feeding. The others need a second player.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: "Yunior follows his first feeder", "A broken vessel and a companion who cannot swim".
- `coop-networking`: "Names aboard are told apart", "Coming back to the party's run".

## Impact

- `scripts/npc/companion_keeper.gd`, `scripts/run/{party_save_keeper,run_snapshot}.gd`, `scenes/net/coop_session.gd`.
- Tests: `test_quien_viaja_con_quien.gd` and `test_quien_viaja_con_quien_net.gd`.
