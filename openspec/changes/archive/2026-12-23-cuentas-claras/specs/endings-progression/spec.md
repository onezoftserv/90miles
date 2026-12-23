## ADDED Requirements

### Requirement: The summary claims only what the run knows
A one-liner, a nickname's reason or a tip on the run summary SHALL claim nothing about the run that the game did not record: not who else worked, not what the player ate, not whether they were alone. It SHALL not decide the player's gender, in either language. A tip that names a thing SHALL call it what the game's own screens call it, and what it advises SHALL work as said.

#### Scenario: The driftwood tip
- **GIVEN** a 1-player offline run whose player drowned
- **WHEN** the tip about the wreck shows
- **THEN** it says to carry two loose pieces of driftwood, because wood tied up in a bundle does not count for mending the raft

#### Scenario: The one who pointed
- **GIVEN** a run in which a player pointed sixteen times and also carried the barrels
- **WHEN** their nickname shows
- **THEN** its reason gives the sixteen times and says nothing of who carried
