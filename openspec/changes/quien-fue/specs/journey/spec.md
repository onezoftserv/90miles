## MODIFIED Requirements

### Requirement: Who is told that the heading is set
When the first of a party leaves an island with a fork ahead, or with the needle's two pieces, whoever is still ashore (or watches from there) SHALL read where they went and that the heading does not change any more, in words that speak of somebody else: by name when exactly one has left ("Yuni ya salió pa'l cayo de la costa. El rumbo no se cambia.", or "Yuni ya salió siguiendo la aguja. El rumbo no se cambia."), and "Ya hay quien salió pa'l cayo de la costa. El rumbo no se cambia." when more have. Who left SHALL read nothing of it. A lone player never does.

#### Scenario: One leaves, one stays
- **GIVEN** a host and a guest on an island with a fork ahead, its heading on the coast cay
- **WHEN** the host sets off without the guest
- **THEN** the guest reads the host's name and "ya salió pa'l cayo de la costa. El rumbo no se cambia." and the host does not

#### Scenario: Two leave, one stays
- **GIVEN** three friends on an island with a fork ahead, its heading on the coast cay
- **WHEN** two of them set off together
- **THEN** the third reads "Ya hay quien salió pa'l cayo de la costa. El rumbo no se cambia."

#### Scenario: Solo
- **GIVEN** exactly one offline player on an island with a fork ahead
- **WHEN** they set off
- **THEN** nothing is said of a heading that cannot change

## ADDED Requirements

### Requirement: The fork is told to whoever joins
A player who joins or comes back on an island with a fork ahead SHALL read the line that names the islands it offers, as whoever lands there does ("The arrow post"), a few seconds after their HUD comes up, while the heading can still be turned. Once a crossing has left the island, and the heading holds, a newcomer reads nothing of it: there is no arrow to turn. Each peer reads it off its own island and nothing is sent. Solo: nobody joins, and whoever plays alone reads the line on landing and only then.

#### Scenario: Joining with the fork ahead
- **GIVEN** a host on an island with a fork ahead that nobody has left
- **WHEN** a friend joins
- **THEN** the friend reads that the way splits and which islands it offers

#### Scenario: Joining when the heading holds
- **GIVEN** the same island after a crossing has left it
- **WHEN** a friend joins
- **THEN** the friend's row says nothing of the fork

#### Scenario: Solo
- **GIVEN** exactly one offline player on the first island, which has no fork ahead
- **WHEN** their run begins
- **THEN** nothing is said of a fork
