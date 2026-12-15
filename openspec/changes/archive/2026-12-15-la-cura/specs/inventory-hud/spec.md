## ADDED Requirements

### Requirement: A cure shows while it is needed
A strip slot SHALL wear a green frame that breathes once a second while its item has a use that cures a status the player has now (an effect that cures that status), and SHALL drop it the moment the status ends. With "Reducir destellos" on, the frame SHALL hold steady instead. It is drawing only: it reads the statuses every peer already has, so a solo player, the host and every client see it alike.

#### Scenario: A lone player bleeding with a sábila
- **GIVEN** one offline player carrying a sábila and a coconut, not bleeding
- **WHEN** they start to bleed
- **THEN** the sábila's slot wears the breathing frame and the coconut's does not
- **AND** when the bleeding ends the frame is gone

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" is on
- **WHEN** a slot shows a cure
- **THEN** its frame holds one alpha instead of breathing
