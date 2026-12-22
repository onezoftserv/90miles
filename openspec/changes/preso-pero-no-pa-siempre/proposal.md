## Why

A review of captures and crossings found five faults:

- A rider the cutter rams while a teammate is ashore stays a captive for good: no scene plays, nothing takes them, and no landing clears it.
- A captive near the raft is carried off by a teammate's launch, still a captive, and can then vanish from the deck.
- A rider on a broken raft's tube loses it after a rejoin.
- The bottle's wreck is laid again on the secret cay, at the other island's cell.
- After such a ram, the next capture on the island is staged at sea before the cutter.

## What Changes

- **A ram with a free player left takes the riders**, as a squad does its captives; their secrets stay on the beach behind them.
- **No landing leaves a captive.**
- **A captive or taken player boards nothing** but the stolen dinghy.
- **The tube follows a rejoined rider.**
- **The wreck is known by its island's layout** as well as its index, saved and sent with it.
- **The sea's backdrop is asked for only when the ram leaves nobody free.**
- **Solo:** a lone rider rammed is a whole-party capture, as before; the wreck rule is the same offline.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `guardacostas-stealth`: "Captives", "Taken captives".
- `crossing`: "The cutter's chase and ram", "A broken raft's tubes".
- `island-generation`: "The bottle's wreck".

## Impact

- `scenes/crossing/crossing.gd`, `scripts/stealth/capture_rules.gd`, `scripts/secret/secret_rules.gd`, `scripts/levels/island_arrival.gd`, `scripts/routes/{route_launcher,island_routes}.gd`, `scripts/crossing/botella_keeper.gd`, `scripts/run/run_snapshot.gd`.
- Tests: `test_preso_pero_no_pa_siempre.gd` and `_net.gd`.
