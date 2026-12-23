## Why

A review of creatures and combat found nine places where the game does not keep a rule it already has: a captive left behind, a swarm that sets itself off again, a patrol called out of port, and six smaller ones.

## What Changes

- **A captive being led** when the squad leaves rows out with it.
- **Noise during a swarm** is not saved up for after it.
- **A patrol in port** is not called by an informer or a set piece.
- **No sneak blow** on a creature that darts at, holds or stalks somebody.
- **A struck shark** turns on the swimmer it had let be.
- **A gull colony** keeps to two gulls, however often it screams.
- **A kicked nest** stays kicked when its raid goes home.
- **Stolen food** comes back with the freshness and uses it was taken with.
- **Feeding** uses up the unit in hand, not the first stack of it.
- **Solo:** every rule is the same for one player offline. The captive one only arises in co-op, where the first capture is not the whole party.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `guardacostas-stealth`: "The squad leaves", "The patrol stands off after a capture".
- `player-movement`: "The attack button".
- `creatures-ai`: "Crab nest", "Stirred in steps", "Fed from the hand", "Struck".

## Impact

- `scripts/ai/{search_capture,stir,creature_spawner,creature_brain,pack_swarm,hidden_ambush,nest_guard,escort_strike,patrol_circle_strike,nest,night_thief,night_raid,cling_thief,pack_hunt,feeding}.gd`, `scripts/combat/pelea.gd`, `scenes/creatures/creature.gd`.
- Nothing new is sent between peers.
