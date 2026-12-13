# Spec Delta

## ADDED Requirements

### Requirement: Identified plants are kept
When a run ends, however it ends, every peer SHALL add every plant its party identified to its own profile, and keep it for good. When a player's body appears in the next run, the profile's plants go to the host with the rest of what the profile carries; the host identifies every one that names an unknown plant, for the whole party, without saying it. The same with exactly 1 player, offline.

#### Scenario: Solo, what was learned stays learned
- **GIVEN** one offline player who identified the manchineel and died on island 2
- **WHEN** their next run starts
- **THEN** the manchineel shows as "Manzanillo" from the first moment

#### Scenario: A client's plants reach the party
- **GIVEN** a client whose profile knows noni, and a host whose profile knows nothing
- **WHEN** the client's player appears
- **THEN** noni is identified for both
