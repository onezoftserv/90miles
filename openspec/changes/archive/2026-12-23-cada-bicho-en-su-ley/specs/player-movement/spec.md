## MODIFIED Requirements

### Requirement: The attack button
A press of `attack` (Space, the right trigger) SHALL ask the host to swing what the player holds. The host picks the nearest creature that can be struck within the weapon's reach, from where the player stands. The hit SHALL do the weapon's damage (a bare hand's without a weapon) times the background's melee factor, times the sneak multiplier when the creature is asleep, tangled or after nobody. A swing SHALL cost energy and make noise, and the noise of a swing and of a landed hit SHALL carry its tuning radius times the background's noise factor (the Ex-militar's 0.5; 1 for anyone else). A landed hit SHALL spend a use of the weapon, and no swing SHALL be possible again until the weapon's period has passed. A downed, captive, held or diving player SHALL not swing. Solo: works with exactly one offline player.

#### Scenario: Too soon
- **GIVEN** a player who just swung a spear
- **WHEN** they press attack 0.3 s later
- **THEN** nothing happens

#### Scenario: A sneak hit
- **GIVEN** a crab that is after nobody
- **WHEN** a player hits it with a machete
- **THEN** it takes three times the machete's damage

#### Scenario: The Ex-militar fights quietly
- **GIVEN** one offline Ex-militar who swings at nothing
- **WHEN** the swing's noise is made
- **THEN** it carries half the tuning's swing radius

#### Scenario: A creature in mid-attack
- **GIVEN** one offline player with a knife beside a barracuda darting at them
- **WHEN** they hit it
- **THEN** the blow does the knife's damage with no sneak multiplier
