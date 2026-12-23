## Why

A review of travel between islands found two places where a rule already written does not hold:

- A heavy find that sailed with the raft is gone for good after closing the game and going on with the run.
- The needle's choice changes after a crossing has left, when a secret piece is then lost or found.

## What Changes

- **A kept landing carries the heavy finds** that came beside the raft, and going on lays them there again, less those used up since.
- **The crossing that leaves fixes the needle** on every peer; a joiner is told (`heading_needle`).
- **Solo:** both rules hold for one player offline.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `core-services`: "Going on undoes nothing".
- `secret-cay`: "Seguir la aguja".

## Impact

- `scripts/levels/island_travel.gd`, `scripts/interaction/{heavy_load,heavy_loads}.gd`, `scripts/run/{run_save,run_save_keeper,run_snapshot}.gd`, `scenes/net/coop_session.gd`.
- Tests: `test_el_rumbo_puesto.gd`, `test_el_rumbo_puesto_net.gd`.
