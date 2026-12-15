## MODIFIED Requirements

### Requirement: Spot meter
The host SHALL keep a spot meter in seconds for each living player in the run. It fills 1 s per second while the player is inside any lit cone and not hidden, and drains 0.5 s per second otherwise, never below 0. When it reaches the player's spot time (2 s plus their Stealth bonus), the player is spotted by the boat whose cone lit them and the meter goes back to 0. A player whose background has the Stealth skill (the Ex-militar) stands at the practice tuning's start level for an own skill, 1 level, so their Stealth bonus is 1 s and their spot time 3 s; Stealth does not grow with use. Dead and dropped players have no meter.

#### Scenario: Out of the light in time
- **GIVEN** a solo player lit and not hidden at night
- **WHEN** they leave the cone after 1.5 s
- **THEN** they are not spotted, their meter reads 1.5 s and drains to 0 over the next 3 s

#### Scenario: Two sweeps catch a still player
- **GIVEN** a solo player standing still on open sand at night, lit for 1.5 s and then out of the cone for 1 s
- **WHEN** the cone comes back over them
- **THEN** they are spotted 1 s later, their meter having held 1 s when the cone returned

#### Scenario: The meter follows its player
- **GIVEN** a host and a client, each with a player standing on open sand at night
- **WHEN** only the client's player is lit for 1 s
- **THEN** the client's player's meter reads 1 s and the host's player's meter reads 0

#### Scenario: A solo Ex-militar takes longer to spot
- **GIVEN** one offline Ex-militar lit and not hidden at night
- **WHEN** 2.5 s pass in the light
- **THEN** he is not spotted and his meter stands at five sixths of his 3 s
