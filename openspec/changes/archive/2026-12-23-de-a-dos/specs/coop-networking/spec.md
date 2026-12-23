## MODIFIED Requirements

### Requirement: Staying is everyone's word
The host SHALL decide a stay. A player's hold on the chair gives their word, and the run ends only once every living player of the run has given it and still keeps it, so no player is ever kept there by the others. The host SHALL take a word back from a player who walks more than 5 tiles away, goes down, is caught, leaves, drops or dies. A downed or dropped living player holds the stay until they are up again or gone. Every peer SHALL hear each word given or taken back (who wants to stay, and how many have still to sit; the one player whose word is the last missing reads that it is theirs), and the end, from the host alone. A player who was away when the others stayed SHALL get the same ending when they come back. Solo: the one player's word is everyone's, and nothing is sent.

#### Scenario: One word of two
- **GIVEN** a host and a client on the storm key with the chair open
- **WHEN** the client's player sits
- **THEN** the run goes on, the client reads that one has still to sit, and the host reads who wants to stay and that only their own word is missing

#### Scenario: Walking away
- **GIVEN** the client's player has given their word
- **WHEN** they walk more than 5 tiles from the chair before the host's player sits
- **THEN** the word is taken back on both peers, and the host's player sitting ends nothing

#### Scenario: Both sit
- **GIVEN** both players by the chair
- **WHEN** both have held it to the end
- **THEN** the run ends on both peers with *Los que se quedan*

#### Scenario: Dead and away
- **GIVEN** the client's player is dead and their game has lost the connection
- **WHEN** the host's player sits, and the client connects again
- **THEN** the run ends on the client too, with *Los que se quedan*
