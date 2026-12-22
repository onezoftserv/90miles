# la-cangrejera-no-tapa: the crab nest hides nothing

## Why

Played whole, four of the five later islands had something nobody could pick up (2026-12-22): driftwood on the mangrove, a rope and a jug on the rocky cay, hardwood and dry grass at the half-built hotel, a chart and a buried cache on the final bar. Each lay within a tile and a half of the crab nest, and the nest ranks as an animal to shoo, above every thing. Standing on the rope, a player is offered three seconds of "Desbaratar Cangrejera" for 15 energy, and nothing says that the rope is there.

## What Changes

- The nest counts as the thing it is: the nearest wins between it and what lies beside it. At the nest it is kicked in as before.
- Animals keep coming first: a gull is still shooed before its palm is climbed.

## Capabilities

### New Requirements

- `player-movement`: "A nest is a thing".

## Impact

- `game/scripts/ai/nest.gd`. Nothing generated moves and nothing is sent.
