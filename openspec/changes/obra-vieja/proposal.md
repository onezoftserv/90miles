# Proposal: obra-vieja

## Why

The host-and-client test of work-wobble (`test_work_wobble_net.gd`, PR 251) found that a late joiner sees and hears one work tick for building done before they came. work-wobble's design says "a site's first sight only seeds", but over ENet a synced build site spawns on the joiner at progress 0 and its real progress arrives a round trip later, in the host's reply to the site's state ask (`BuildSite.receive_state`). A `WorkFx` already running on the joiner (the shell builds it when the lobby message lands) seeds that 0, then reads the host's reply as a rise and lands a tick: chips, the material's sound and the worker's beat, with nobody working. The test reproduces it every time.

## What Changes

- A build site says whether its progress is the host's (`BuildSite.holds_state()`): always on the host, in solo and for a site that is not synced; on a synced client, once the host's first state has come.
- `WorkFx` does not look at a site that does not hold the host's state yet, so the first progress it seeds is the host's, and only work after that lands.

## Solo

Solo is unchanged: the solo peer is the host, so every site holds its state and `WorkFx` reads it as before. The solo work-wobble, work-sound and sim-invariance suites pass unchanged.

## Capabilities

- Modified: `art-pass` (new requirement "A joiner sees no old work land": one scenario).

## Impact

- `game/scenes/structures/build_site.gd` (`holds_state`, set in `receive_state`), `game/scenes/art/work_fx.gd` (`_read_sites`).
- Tests: `test_work_wobble_net.gd::test_a_late_joiners_view_lands_no_old_work` (host and a late joiner over ENet), turned on from pending.
