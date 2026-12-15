## MODIFIED Requirements

### Requirement: The boa
The lighthouse cay SHALL hide one boa in the scrub by its old garden. It SHALL behave like the moray until it bites, then hold the bitten player in place for up to 5 s, squeezing 10 health each second. Each second, if the held player pressed interact since the last roll, a 50% escape SHALL be rolled before the squeeze; holding still SHALL never free them. Two blows on the boa from anyone else within 4 s SHALL free them. The boa SHALL let go in place of a squeeze that would leave the held player at 15 health or below, so it never kills on its own. After letting go it SHALL sink like the moray.

#### Scenario: A lone player mashes free
- **GIVEN** one offline player grabbed by the boa
- **WHEN** they mash interact and the second roll lands
- **THEN** they took one squeeze, are free and can move

#### Scenario: A partner knocks it off
- **GIVEN** a player held by the boa
- **WHEN** a teammate hits the boa twice
- **THEN** the held player is free

#### Scenario: A lone player held low is let go
- **GIVEN** one offline player at 42 health grabbed by the boa, not mashing
- **WHEN** the hold runs on
- **THEN** it squeezes twice to 22, lets go before a third squeeze and sinks
