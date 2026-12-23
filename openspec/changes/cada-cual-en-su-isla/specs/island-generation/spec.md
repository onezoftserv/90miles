## ADDED Requirements

### Requirement: The cay has no box and no slogans

The secret cay SHALL have no domino box, no clue, no painted slogans and no found note, whatever number it carries. The island that had them SHALL keep them: the party that comes to it again finds them, an opened box still open. The same with one player offline.

#### Scenario: A lone player goes to the cay and comes back
- **GIVEN** one player offline who opened island 4's box and left for the secret cay
- **WHEN** they look about the cay, and later stand on island 4 again
- **THEN** the cay has no box and no clue, and island 4 has its box, open

#### Scenario: A client on the cay
- **GIVEN** a host and a client who leave island 5 for the secret cay
- **WHEN** the cay loads
- **THEN** neither sees a slogan or the note
