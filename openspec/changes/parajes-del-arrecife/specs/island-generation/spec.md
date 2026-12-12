# Spec Delta

## ADDED Requirements

### Requirement: Generated reefs dressed from the run seed
Each island a chain generates SHALL be dressed, once it is generated, from (run seed, island index, layout id) with the chain's `parajes` rules: parajes that name the chain (`chain_ids`) are laid on its emptiest ground as on a handmade island, so every peer dresses the same reef. Every cell the generator stood (landings, raft site, palms, pick-ups, shade), every POI anchor and centre, and the ground within `keep_tiles` (5) of each SHALL stay as generated; every piece laid and every kept cell reached on foot from the first landing cell SHALL stay reached. The reef's routes are unchanged. Seed 0 SHALL keep the reef as generated, and the generator's own island (`IslandGenerator.generate`) is never dressed. Every draw is an integer draw from SHA-256 seeded streams. With exactly 1 player, offline, the dressing needs no teammate and no network.

#### Scenario: A solo run lands on a dressed reef
- **GIVEN** a solo run, offline, with run seed 1
- **WHEN** the crossing from the coast cay lands on island 3
- **THEN** the island is the reef dressed for run seed 1: its hash is that dressed reef's, and the landmarks of the parajes laid stand on it

#### Scenario: The same seed dresses the same reef
- **GIVEN** run seed 5
- **WHEN** island 3 of the reef is generated and dressed twice, and once more on a worker thread
- **THEN** the three have the same rows and the same island hash

#### Scenario: Seed 0 keeps the reef as generated
- **GIVEN** run seed 0
- **WHEN** island 3 of the reef is resolved for a run
- **THEN** it is the generator's island, with its hash, and no paraje

#### Scenario: What the generator stood stays
- **GIVEN** islands 3 and 4 dressed for three run seeds
- **WHEN** each is compared with the reef as generated
- **THEN** the landings, the raft site, the palms, every pick-up the generator laid, the routes and the ground round every kept cell are the same

### Requirement: A bigger reef gets more parajes
When `land_per_zone` is above 0, the count of parajes an island gets SHALL be its land reached on foot over `land_per_zone`, or one more (drawn), kept within `zones`. The reef's rules lay 2 to 5 (900 cells a zone). With `land_per_zone` 0 the count is drawn within `zones` alone, as before.

#### Scenario: Island 6 gets more than island 3
- **GIVEN** islands 3 and 6 dressed for the same three run seeds
- **WHEN** the parajes laid are counted
- **THEN** each count is within 2 to 5 and island 6's mean is above island 3's

#### Scenario: The empty ground is filled
- **GIVEN** islands 3 and 6 dressed for three run seeds
- **WHEN** the share of land reached on foot farther than 10 steps from anything standing is measured
- **THEN** the mean is under 30%, and under 70% of the mean as generated

### Requirement: Reef parajes
Five parajes SHALL be able to stand on a reef: the camp of the ones who left, the dogtooth rock and the thicket (also on the handmade islands), and two reef-only ones: the dead light (`faro_muerto`: a light tower with its plate, gull eggs and a rope) and the pole of names (`palo_de_los_nombres`: names and rags, cloth and a rope). The raft for sale, the stranded boat and the rookery SHALL NOT stand on a reef. No paraje that names a reef SHALL lay driftwood or an inner tube, so a reef's raft and mend wood stays exact.

#### Scenario: Each reef paraje is laid with its landmark
- **GIVEN** islands 3, 4 and 6 dressed for three run seeds
- **WHEN** the parajes laid are read
- **THEN** each of the five is laid at least once, with its landmark look on its site, and none of the three kept off reefs is

#### Scenario: No raft wood is laid on a reef
- **GIVEN** a dressed reef
- **WHEN** its driftwood and inner tubes are counted
- **THEN** they are as many as on the reef as generated

### Requirement: A dressed reef's text
A dressed reef's canonical text SHALL be the generated island's (`IslandLayoutWriter`) with what the dressing stood written after it: its tide pool glyph, each decor, sign and creature glyph, and the shelter's shade. An island as generated SHALL write none of these lines, so its text and hash are unchanged. The text SHALL read back to the same island and hash; a dressing line with a malformed glyph, a glyph given twice, or an unknown creature SHALL be refused. A dressed reef's hash (the text's SHA-256) is its art key and the hash its peers compare; a client whose reef differs builds the host's from this text.

#### Scenario: The text carries the dressing
- **GIVEN** island 3 dressed for run seed 1
- **WHEN** its text is written and read back
- **THEN** the text names its decor and signs, the island read has the same rows, decor and hash, and the reef as generated writes no dressing line

#### Scenario: A host and a client on the same dressed reef
- **GIVEN** a host and a client, over ENet on localhost, with run seed 20
- **WHEN** the host takes the party to island 3
- **THEN** both build the reef dressed for run seed 20, with the same rows and hash
