## ADDED Requirements

### Requirement: Hosting is played on the emulated phone
The check that plays the Android program SHALL also host a game there. A lobby that does not open, a phone that does not say its networks, an invitation that opens no menu for sending, and a lobby that is not there after it SHALL fail it.

#### Scenario: The menu for sending does not open
- **WHEN** the check presses "Mandar invitación" and the window on top is still the game
- **THEN** the check fails and says so
