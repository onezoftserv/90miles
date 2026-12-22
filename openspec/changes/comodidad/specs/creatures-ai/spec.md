## ADDED Requirements

### Requirement: Breaking free by holding
With "Zafarse manteniendo la tecla" on, holding interact while a creature grips the player SHALL count as tapping it: the escape rolls once a second with the same odds and cost, alone or in a party, for the host and for a client. The prompt then says to hold. Off, or with nothing gripping the player, a held key is a held key.

#### Scenario: Alone in the boa's coils
- **GIVEN** exactly 1 player with the option on, gripped by a boa
- **WHEN** they hold interact
- **THEN** each second rolls the 50% escape, as for a player who taps

#### Scenario: A timed hold
- **GIVEN** the option on and nothing gripping the player
- **WHEN** they hold interact on a palm
- **THEN** the hold fills without a break
