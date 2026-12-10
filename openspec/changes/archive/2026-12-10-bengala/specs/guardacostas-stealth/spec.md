# Spec Delta

## ADDED Requirements

### Requirement: Flare decoy
A patrol boat in sight, with sight working, SHALL go to look at a burning flare within its patrol's `decoy_sight_tiles`, once per flare, the nearest first. On its lap or searching it raises an alert at the flare with cause `flare`, landing its squad there by the land-alert rule when it can. Locked on a player, it drops the lock and alerts at the flare. With its squad ashore, the squad's last known position becomes the flare's cell and the light turns to it. A boat chasing a swimmer ignores flares. While a flare the boat went for still burns, every spot of a player by that boat (the meter, the light term, a seen launch) is dropped; when it stops burning the boat spots again. A patrol whose `decoy_sight_tiles` is 0, a boat not in sight, and any boat in fog ignore flares. Soldiers ashore are not blinded. A lone player's flare draws the boat by the same rule.

#### Scenario: Solo points the patrol elsewhere
- **GIVEN** one offline player and a patrol boat on its lap, and a flare burning within 18 tiles of the boat
- **WHEN** the boat's next tick comes
- **THEN** it alerts once with cause `flare` at the flare's place, and a spot of the player by that boat changes nothing while the flare burns

#### Scenario: The flare dies
- **GIVEN** that boat, and the flare burnt out
- **WHEN** the player is spotted
- **THEN** the boat locks on them

#### Scenario: A lock breaks for a flare
- **GIVEN** a boat locked on a player
- **WHEN** a flare starts to burn within its sight
- **THEN** the boat has no locked player and searches at the flare

#### Scenario: Fog and the horizon
- **GIVEN** a burning flare
- **WHEN** the weather disables sight, or the boat is still on the horizon
- **THEN** the boat does not alert
