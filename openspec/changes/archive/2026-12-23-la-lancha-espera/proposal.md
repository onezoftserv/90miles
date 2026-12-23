# Proposal: la-lancha-espera

## Why
A patrol boat waits, docked, while its squad searches the island, and tells it when to leave. But its watch on the water ran on, and a player seen swimming or wading raised a new alert that took the boat off that wait. Nobody then told the squad to go: the soldiers searched for good, or until the boat happened to dock again. Captives sat in the dinghy meanwhile, thirst running. In one four-player bot run two friends sat there for ten minutes and one died of thirst. Alone, the soldiers simply never left.

## What Changes
- With its squad out, the boat answers a player in the water as it already answers any other sighting while docked: its light and its loudhailer, and nothing else.

## Capabilities

### Modified Capabilities
- `guardacostas-stealth`: "The squad leaves".

## Impact
`PatrolRoute._watch_water`, a test. Solo and co-op alike. The guard is a little easier than it was, because its squads now leave when the design says.
