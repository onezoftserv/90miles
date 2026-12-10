# Spec Delta

## ADDED Requirements

### Requirement: Tracks in the sand
An island on the journey's graph SHALL have, with the chance in `trail_tuning.tres`, one trail: 3 to 5 track marks along a walked way on dry ground from a start at least `min_walk_tiles` from the landing to an end, and one of three ends (a catch, an ambush, the island's buried cache where it has one). The trail SHALL be worked out after the island is built, from the layout's rows and the island's place in the journey alone, so every peer has the same trail with nothing sent; the layout and its hash are unchanged. By day (`phases`) the first mark shows, and a living player within `reveal_tiles` of the newest mark finds the next; with every mark found, a living player within `reveal_tiles` of the end ends the trail. At night no mark shows and nothing is found. The weather `washed_weather_id` removes the trail for good. The host alone decides what is found and tells each client; a joiner gets the state after its island has loaded. Solo: one offline player follows it alone, and nothing is sent.

#### Scenario: The same trail on every peer
- **GIVEN** any island of the game at journey places 1 to 8
- **WHEN** its trail is planned twice
- **THEN** both plans agree on whether there is one, on every mark and on the end; every mark and the end are on dry ground; a cache trail ends on the island's buried cache; over all of them trails are common, not universal, and both catches and ambushes occur

#### Scenario: Solo follows the marks
- **GIVEN** one offline player on an island with a 3-mark catch trail, by day
- **WHEN** they stand where the third mark will be, then walk to the first mark, the second, and to within 2 tiles of the end
- **THEN** nothing is found out of order; the second and third marks are found in turn; a hutía stands at the end from the moment the third is found; the trail is finished and no message was sent

#### Scenario: Night and squall
- **GIVEN** the same trail with one mark found
- **WHEN** the player stands on it at night, then by day, then a squall comes
- **THEN** nothing is found and nothing shows at night; the next mark is found by day; after the squall no mark shows and nothing more is ever found

#### Scenario: An ambush
- **GIVEN** one offline player at the end of an ambush trail
- **WHEN** the trail ends
- **THEN** two raid crabs are out beside the end, released and going for that player; once their time is up they go home and are removed

#### Scenario: A client
- **GIVEN** a client's copy of a 3-mark trail
- **WHEN** the host's state (3 found, not ended) arrives, then (ended, washed)
- **THEN** it shows 3 marks by day, then none, and it never brings a creature out itself
