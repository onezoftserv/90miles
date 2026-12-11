# Spec Delta

## ADDED Requirements

### Requirement: Hidden ambush
A creature with the hidden ambush behavior SHALL wait hidden in its hole and never leave it. A player who comes within its attack range and is not creeping SHALL make it rise over its windup, drawn on every peer. If that player is still in reach when the windup ends, it SHALL bite once for its damage and make them bleed. Then it SHALL go back into its hole and not rise again for its retreat time. Struck while hidden, it SHALL rise at once at whoever struck it. Solo: a lone player who creeps past, steps back during the tell, or kills it first is never bitten.

#### Scenario: Step back during the tell
- **GIVEN** a moray in its hole and a player who walks next to it
- **WHEN** the player steps two tiles away before its windup ends
- **THEN** it bites the air, takes nothing from the player, and goes back in

#### Scenario: Creep past
- **GIVEN** a moray in its hole
- **WHEN** a crouched player stands next to it
- **THEN** it stays hidden

#### Scenario: Jab it first
- **GIVEN** a hidden moray and a lone player with a spear two tiles off
- **WHEN** the player strikes
- **THEN** the sneak hit kills it and its raw fish lies in its hole
