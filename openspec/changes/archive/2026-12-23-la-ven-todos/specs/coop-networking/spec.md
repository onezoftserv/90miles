## ADDED Requirements

### Requirement: Everybody from the lobby hears what already stands
When a run begins, the host SHALL tell every player who was in the lobby whatever it tells a player who joins a run that is going: who stands on the island and the state of everything on it. A thing told twice SHALL stand once. With exactly 1 player, offline, there is nobody to tell and nothing is sent.

#### Scenario: Two friends on the first island
- **GIVEN** a host and a friend in the lobby, and a first island with the lady of the cayo and Marisol on it
- **WHEN** the host starts the run
- **THEN** the friend sees both, on the same spots as the host, and may talk to them

#### Scenario: One more joins later
- **GIVEN** that run, going
- **WHEN** a third player joins
- **THEN** they see both too, and each stands once on every screen

#### Scenario: A lone player
- **GIVEN** exactly 1 player, offline
- **WHEN** they start a run whose first island has both
- **THEN** both stand there, once each, and no join state is sent
