## MODIFIED Requirements

### Requirement: Seguir la aguja
While the party carries both pieces between them on a journey island that is not the last and has not been to the cay this run, the arrow post SHALL stand on that island, fork or not, and its first choice SHALL be *Seguir la aguja*, followed by the islands the stop ahead offers (or the next island alone). Unchosen, the needle is followed. A hold at the post turns the departure to the next choice, wrapping; the host turns it and every peer hears it, and once a crossing has left the island the choice holds for every crossing after it, whether a piece is then lost or found. The post's prompt, the fork's line and the turn and held lines SHALL call the cay "seguir la aguja" ("follow the needle") and never by its name. A departure turned away from the needle lands on the journey, and the needle is offered again on the next island. A joiner hears the turned-away departures in the world state (`needle_declined`: island indexes from 1 to the highest island index), and whether a choice that holds is the needle (`heading_needle`). With exactly 1 player the lone player turns the post and every rule is the same.

#### Scenario: A lone player turns away from the needle
- **GIVEN** one offline player on island 3 holding the map and the compass
- **WHEN** they look at the arrow post, then hold interact at it and cross
- **THEN** the post read "Cambiar el rumbo (ahora: seguir la aguja)", the turn names the journey's island, and they land on island 4, where the needle is offered again

#### Scenario: A joiner hears the choice
- **GIVEN** a host whose party turned island 3's departure away from the needle
- **WHEN** a client joins
- **THEN** its world state carries `needle_declined` [3] and its crossing out of island 3 leads to the journey's island

#### Scenario: The compass is lost after leaving
- **GIVEN** one offline player who left island 3 by raft bound for the cay
- **WHEN** they fall in and the compass floats away
- **THEN** the crossing still lands on the secret cay

#### Scenario: A piece is found after leaving
- **GIVEN** a party whose crossing left island 3 carrying only the map
- **WHEN** a player still ashore finds the compass
- **THEN** every crossing from island 3 still leads where the first one did

#### Scenario: A joiner hears a held needle
- **GIVEN** a host whose crossing left for the cay and whose party no longer carries the compass
- **WHEN** a client joins
- **THEN** its crossing out of this island leads to the secret cay
