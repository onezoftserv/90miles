# Spec Delta

## MODIFIED Requirements

### Requirement: The crossing to the cay
Once the party carries both pieces between them, the crossing out of any journey island but the last SHALL land on the secret cay, once a run, unless the party turned that island's departure away from the needle at the arrow post ("Seguir la aguja"). The cay SHALL keep the index of the island it was reached from and lead back to the journey's next island.

#### Scenario: A lone player carries both pieces
- **GIVEN** one offline player on island 3 holding the map and the compass
- **WHEN** they cross
- **THEN** they land on the secret cay, and the crossing from there lands on island 4

## ADDED Requirements

### Requirement: Seguir la aguja
While the party carries both pieces between them on a journey island that is not the last and has not been to the cay this run, the arrow post SHALL stand on that island, fork or not, and its first choice SHALL be *Seguir la aguja*, followed by the islands the stop ahead offers (or the next island alone). Unchosen, the needle is followed. A hold at the post turns the departure to the next choice, wrapping; the host turns it and every peer hears it, and once a crossing has left the island the choice holds for every crossing after it. The post's prompt, the fork's line and the turn and held lines SHALL call the cay "seguir la aguja" ("follow the needle") and never by its name. A departure turned away from the needle lands on the journey, and the needle is offered again on the next island. A joiner hears the turned-away departures in the world state (`needle_declined`: island indexes from 1 to the highest island index). With exactly 1 player the lone player turns the post and every rule is the same.

#### Scenario: A lone player turns away from the needle
- **GIVEN** one offline player on island 3 holding the map and the compass
- **WHEN** they look at the arrow post, then hold interact at it and cross
- **THEN** the post read "Cambiar rumbo (ahora: seguir la aguja)", the turn names the journey's island, and they land on island 4, where the needle is offered again

#### Scenario: A joiner hears the choice
- **GIVEN** a host whose party turned island 3's departure away from the needle
- **WHEN** a client joins
- **THEN** its world state carries `needle_declined` [3] and its crossing out of island 3 leads to the journey's island

### Requirement: The needle at sea
While the carrier of the broken compass rides a crossing under way whose departure follows the needle, their needle SHALL show and hold still dead ahead, up the screen (the way every vessel heads), with no wobble. On any other crossing, and once a crossing has ended, it SHALL not show at sea. Back ashore it points as on any island. With exactly 1 player it is the same.

#### Scenario: A lone player sails after the needle
- **GIVEN** one offline player holding both pieces, riding the crossing out of island 3 that follows the needle
- **WHEN** their HUD is drawn
- **THEN** the needle shows, still, pointing straight up
