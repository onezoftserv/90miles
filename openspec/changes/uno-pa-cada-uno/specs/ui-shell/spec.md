## ADDED Requirements

### Requirement: Each fallen friend gets a friend of their own
With more than one player on the ground, the goal row SHALL send a different standing player for each while there are enough, the one with the least time left first: somebody with a drink that stands them up before somebody without; of those with one the nearest, of those without by their place at the raft, so nobody's row changes as they walk off to look for water; whoever is left over reads the usual goal. With exactly 1 player nobody is sent.

#### Scenario: Two down, two standing
- **GIVEN** four players, one down with 30 s and one with 80 s, and one of the others with a cup of water
- **THEN** the one with the cup reads the name of the friend with 30 s and the other reads the other name

#### Scenario: Solo
- **GIVEN** exactly one player, offline
- **THEN** the row is the raft's

### Requirement: Who has the rest is counted without the viewer
When the missing materials are in others' bags, the row SHALL name the friend if exactly one other player can bring them, and say "Otros" ("Others") otherwise, for a viewer who is dead or caught too. Solo this row never shows.

#### Scenario: Watching two friends
- **GIVEN** three players, one of them dead, and everything in one friend's bag
- **THEN** the dead player reads "Otros traen lo que falta"

### Requirement: A friend who comes back keeps their place
A player who drops and comes back SHALL take their own place in the raft's errands again on every screen, so nobody's errand changes, on a raft site laid after the landing too, where the places go by peer id. Solo there are no places.

#### Scenario: A guest's line drops
- **GIVEN** two players, the guest sent for the tubes
- **WHEN** the guest drops and comes back
- **THEN** the guest is still sent for the tubes

### Requirement: The hurricane's toll waits until it breaks things
What the hurricane took SHALL be counted from when it breaks things on that peer, so a guest whose sky runs ahead reads it too. Solo it is the moment the storm comes in.

#### Scenario: A guest a moment ahead
- **GIVEN** a guest whose sky blows before the host's, and an untied raft
- **WHEN** the host's storm comes in
- **THEN** the guest reads that the hurricane took the raft
