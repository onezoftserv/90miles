## ADDED Requirements

### Requirement: Gulls in the lighthouse garden
Every lighthouse key, standard or dark, SHALL stand two seagulls by its old garden. They are a creature posts rule appended after every other: on chain `lighthouse_caridad` only, each within 3 tiles (Chebyshev) of the garden's cell, on scrub, beach, dune or rock, at least 4 tiles walked from the landing, and more than 1 tile from anything else that stands on the island and from each other. Each nests where it stands. They keep the seagull's own ways ("Seagull swoop and steal"), so the garden's fallen fruit is theirs unless the party gets to it first, shoos them or keeps watch at first light:
- By day each swoops on the nearest food lying within 8 tiles of its nest, or held in hand by a player on land, takes one item and eats it, and comes home 30 s later.
- They never take packed food, nor anything that is not food, such as the garden's aloe.
- They only perch at night, and they never hurt anyone.
- A player within 2 tiles who interacts shoos one for 30 s.

No other island stands them, and every other rule's posts are where they were before this rule was added. With exactly 1 player nothing differs.

#### Scenario: The pair by the garden
- **GIVEN** island 4 of `lighthouse_caridad` built for a 1-player run, offline, for each of run seeds 1 to 40, standard and dark
- **WHEN** its creature posts are placed
- **THEN** two seagulls stand within 3 tiles of the old garden, on scrub, beach, dune or rock, more than a tile from each other and from the garden's fruit, and every other rule's posts are the ones the island stands without this rule

#### Scenario: Only on the lighthouse
- **GIVEN** the shipped posts table
- **WHEN** posts are rolled for a reef, a rocky key, a mangrove or a storm key
- **THEN** no seagull stands on them from this rule, and their posts are where they were before it

#### Scenario: Solo, the morning's mango
- **GIVEN** exactly one offline player on a lighthouse key by day, 10 tiles from the garden, and a mango lying in the garden
- **WHEN** 10 s pass
- **THEN** the mango is gone and a gull flies off with it, and 30 s after the theft it is perched at its nest again

#### Scenario: Solo, nothing at night
- **GIVEN** exactly one offline player on a lighthouse key at night, and a mango lying in the garden
- **WHEN** 30 s pass
- **THEN** the mango still lies there and both gulls are perched

#### Scenario: Solo, a shoo keeps the fruit
- **GIVEN** exactly one offline player by day standing a tile from a perched garden gull, and a mango lying in the garden
- **WHEN** they shoo it
- **THEN** it flees for 30 s, and that gull takes nothing in that time

#### Scenario: Every peer sees the theft
- **GIVEN** a host and a client on a lighthouse key by day, and a mango lying in the garden
- **WHEN** a garden gull takes it
- **THEN** the mango is gone on the client's screen too, and the client sees both gulls where the host's are
