## Why

The 2026-12-21 review (`docs/reviews/2026-12-21-harsh-review.md`, findings 3, 4, 8 to 11) found co-op faults where the newer night and companion systems meet a dropped connection or a split party:

- A sleeper who drops stays asleep, so the host's night runs at 6x and the 90 s to come back pass in about 15.
- A companion at sea remembers its rider by peer id; a rider who rejoins has a new one, so the companion is counted lost at sea.
- The dominoes seat a dropped teammate.
- A client never sees that the next talk with the smugglers hands over everything.
- Yunior stands still while the player who fed him is at sea.
- El Chino, dead or left behind, still guarantees the smugglers' deal.

## What Changes

- A dropped player neither rests nor sits (`RestKeeper`, `DominoNight`).
- `CompanionKeeper` follows `player_rebound` on every peer.
- The host tells the one client who heard the offer; its prompt then reads the pay words.
- Yunior's feeder counts as gone from the launch.
- `CompanionKeeper.is_with_party` replaces `has_joined` for the deal.
- **Solo:** unchanged, except that a lost El Chino no longer brings the deal.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `coop-networking`: ADDED two requirements.
- `npcs-dialogue`: the first feeder MODIFIED, the smugglers' prompt and deal ADDED.

## Impact

`scripts/world/{rest_keeper,domino_night}.gd`, `scripts/npc/{companion_keeper,smugglers_keeper}.gd`; tests `test_la_vuelta.gd` (1 player, offline) and `test_la_vuelta_net.gd` (host and client).
