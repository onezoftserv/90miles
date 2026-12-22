## Why

The whole-run review (`docs/reviews/2026-12-22-whole-run-review.md`, findings 2 to 5) played the American cutter's capture in the running game. The scene showed the island the raft had left, with the Cuban patrol boat sweeping it. The thirst bubble covered the one line that says how to escape, and a libreta page stayed over the sea through the chase. Separately, the patrol plane that calls that cutter came 60 to 120 s after landing, on islands a careful player leaves in about 80 s.

## What Changes

- A capture by a ram stands before the open sea, with the cutter that did it.
- While a cutter bears down, the libreta's page and the spoken needs wait.
- The patrol plane comes 20 to 45 s after landing.
- **Solo:** all of it is the same with 1 player, offline.

## Impact

`CaptureScene` (a backdrop in its begin call), `CaptureStage` and the new `CaptureSea`, `RunHud`, `LibretaCard`, `CrossingHud`, `avioneta_tuning.tres`. Drawing and one moment; no difficulty number.

## Capabilities

### New Capabilities

### Modified Capabilities
- `guardacostas-stealth`: the capture's staging at sea.
- `ui-shell`: what waits while a cutter bears down.
