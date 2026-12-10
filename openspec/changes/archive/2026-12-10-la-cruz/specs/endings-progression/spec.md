# Spec Delta

## ADDED Requirements

### Requirement: The cross a run before left
When a run of exactly one player ends with that player's death, the profile (`user://perfil.cfg`) SHALL keep one cross: the id the island's layout was built from, the island's number in the run, the cell (none when they died at sea or in the water) and the id of the epitaph. It holds no name, no cause of death and no count, and it replaces any cross kept before. In a later run, when the host's party reaches the island with that layout id and number, the cross SHALL stand there on every peer: on its cell if that is walkable land on this island, else beside the shore's rite point, else on the first landing cell. Reading it and putting the note away writes one line from its own pool in the reader's libreta, and on the peer whose profile held it the profile lets it go, so it waits for one run only. A profile with no cross, a missing file or a broken one stands nothing. Tests never touch the real profile.

#### Scenario: A solo death is kept
- **GIVEN** one offline player on the coast cay, island 2, standing on a sand cell
- **WHEN** they die
- **THEN** the profile holds a cross for `coast_cay`, island 2, that cell and an epitaph id of the pool, and nothing in the file is a name, a cause or a count

#### Scenario: It waits on its island
- **GIVEN** that profile and a new solo run
- **WHEN** the player stands on the sandbar, then reaches the coast cay
- **THEN** the sandbar has no cross and the coast cay has one on that cell, with nothing sent

#### Scenario: Reading it lets it go
- **GIVEN** the player beside that cross
- **WHEN** they read it and put the note away
- **THEN** la libreta has one more line from the pool for a cross found, a second reading writes nothing, and the profile holds no cross

#### Scenario: A death in the water waits by the shore
- **GIVEN** one offline player who died in the water off island 2
- **WHEN** the next run reaches that island
- **THEN** a cross stands beside the shore's rite point
