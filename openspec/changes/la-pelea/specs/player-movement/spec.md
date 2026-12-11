# Spec Delta

## ADDED Requirements

### Requirement: The attack button
A press of `attack` (Space, the right trigger) SHALL ask the host to swing what the player holds. The host picks the nearest creature that can be struck within the weapon's reach, from where the player stands. The hit SHALL do the weapon's damage (a bare hand's without a weapon) times the background's melee factor, times the sneak multiplier when the creature is asleep, tangled or after nobody. A swing SHALL cost energy and make noise, a landed hit SHALL spend a use of the weapon, and no swing SHALL be possible again until the weapon's period has passed. A downed, captive, held or diving player SHALL not swing. Solo: works with exactly one offline player.

#### Scenario: Too soon
- **GIVEN** a player who just swung a spear
- **WHEN** they press attack 0.3 s later
- **THEN** nothing happens

#### Scenario: A sneak hit
- **GIVEN** a crab that is after nobody
- **WHEN** a player hits it with a machete
- **THEN** it takes three times the machete's damage
