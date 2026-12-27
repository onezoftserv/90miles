## MODIFIED Requirements

### Requirement: Thirst
Thirst SHALL drain 0.1/s (6/min) at rest, ×2 in direct sun (day phase, on land, not in shade), ×3 while swimming instead of the sun factor, ×0.9 at night (a-solas; it was ×0.5). A player with nobody else in the run, alive or dead, and who has had nobody in it, SHALL drain ×1.2 (`thirst_lone_factor`) at every hour, and the night SHALL take nothing off it (×1, `thirst_lone_night_factor`, in place of ×0.9); the last one left of a party drains as the party did, also once the others have left the game, and in a run kept for another day while the others are not back in it. Work on a build that names a thirst cost adds that cost on top (a raft stage: +0.25/s, crafting-inventory "Work costs"). At 0, health drains 2/s. Coconut +15, rain cup +25, still cup +40, well cup +30. Seawater +10 then −30 over 120 s. (Base rate changed from 1/min in `docs/GAME_DESIGN.md` §4; the work cost adds to §4.)

#### Scenario: Seawater
- GIVEN a player of a party of two resting in shade at night with thirst 50
- WHEN the player drinks seawater
- THEN thirst reads 60 immediately and 19.2 after 120 s with no other input

#### Scenario: Working in the sun
- **GIVEN** a player of a party of two on land in direct sun with thirst 80
- **WHEN** 60 s pass
- **THEN** thirst is 68

#### Scenario: Swimming does not add the sun
- **GIVEN** a player of a party of two swimming in the midday sun with thirst 80
- **WHEN** 60 s pass
- **THEN** thirst is 62

#### Scenario: A day in the shade
- **GIVEN** a player of a party of two with full thirst resting in shade at dawn
- **WHEN** one full day passes (12 real minutes)
- **THEN** thirst is 31

#### Scenario: Dry
- **GIVEN** a player with thirst 0 and health 100
- **WHEN** 10 s pass
- **THEN** health is 80

#### Scenario: Building the raft in the sun
- **GIVEN** a solo player in direct sun with thirst 80 holding interact on a raft site whose stage inputs are in
- **WHEN** 20 s pass
- **THEN** thirst is 70.2

#### Scenario: Solo, the only one in the run
- **GIVEN** exactly one player, offline, with thirst 80
- **WHEN** 60 s pass in direct sun, or 60 s of night on land
- **THEN** thirst is 65.6 after the sun and 72.8 after the night

#### Scenario: The last one left of a party
- **GIVEN** two players, one of them dead, and a night on land
- **WHEN** 60 s pass for the living one with thirst 80
- **THEN** thirst is 74.6

#### Scenario: Two friends, and one dies and leaves the game
- **GIVEN** a host whose only friend died, closed the game and was taken out of the run
- **WHEN** 60 s of night on land pass with thirst 80
- **THEN** thirst is 74.6, as with the friend there

#### Scenario: A kept run, and nobody else is back yet
- **GIVEN** a run of two kept for another day, and the host who goes on with it alone
- **WHEN** they land
- **THEN** they drain as a party does, and the host of a kept run that never had anybody else drains as whoever plays alone
