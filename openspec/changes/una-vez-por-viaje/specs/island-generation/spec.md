# island-generation delta: una-vez-por-viaje

## ADDED Requirements

### Requirement: A scene once a run
A paraje MAY be marked as met once a run. The parajes of a chain so marked SHALL be shuffled once with the run seed and dealt round the stops of the journey that may hold the chain, the last stop first; an island of the chain SHALL lay only those dealt to its stop, by the rules every paraje follows. An island at no such stop may lay them all. Every peer reads the same deal from the run seed, and nothing is sent. The same with exactly 1 player, offline.

#### Scenario: Two reefs, no scene twice
- **GIVEN** one offline player and run seeds whose reefs are islands 3, 4 and 5
- **WHEN** the three reefs are generated
- **THEN** no scene marked once a run stands on two of them, and each reef lays at least one

#### Scenario: Every scene has its turn
- **GIVEN** the reef's nine scenes and 40 run seeds
- **WHEN** the deal is read for islands 3, 4 and 5
- **THEN** each island is dealt three, all nine are dealt in every run, and each scene comes to each island on some run

### Requirement: A roof is no cave
The low-tide chamber SHALL open only beside a cave the island was generated or drawn with. The shade of a route's starter (the car run aground) and of a paraje SHALL open none, on whatever ground it falls. The same with exactly 1 player, offline.

#### Scenario: Solo by the stranded car
- **GIVEN** one offline player on a blue-hole reef, which has no cave, with a stranded car whose shade falls on rock
- **WHEN** the tide comes in
- **THEN** no cell of rock near the car floods

## MODIFIED Requirements

### Requirement: Reef parajes
Eleven parajes SHALL be able to stand on a reef. Two are ground and may stand on any: the dogtooth rock and the thicket (also on the handmade islands). Nine are scenes, reef-only and once a run: the dead light, the pole of names, the bus stop, the billboard, the tray antenna, the straw militiaman, the sea bicycle, the refrigerator and the hut of the bad weather. The raft for sale, the stranded boat, the rookery and the camp of the ones who left SHALL NOT stand on a reef. No reef paraje SHALL lay driftwood or an inner tube.

#### Scenario: Each reef paraje is laid with its landmark
- **GIVEN** islands 3, 4 and 5 dressed for a set of run seeds
- **WHEN** the parajes laid are read
- **THEN** each of the eleven is laid at least once, with its landmark look on its site, and none of the four kept off reefs is

#### Scenario: No raft wood is laid on a reef
- **GIVEN** a dressed reef
- **WHEN** its driftwood and inner tubes are counted
- **THEN** they are as many as on the reef as generated

### Requirement: Chain variants
A chain MAY list variants. When a run generates a chain's island, its variant SHALL be drawn from the run seed, the island's index and the chain id, weighing the chain's own weight (the standard) against each variant's weight; a weight of 0 is never drawn. Run seed 0 always gives the standard. The draw has its own dice: the island's ground, places, pick-ups and landings are the same whichever variant comes. A variant marked once a run stands as the standard on an island whose earlier stop offered the chain and drew it. With exactly 1 player, offline, the same draw holds.

#### Scenario: The same variant every time
- **GIVEN** the shipped `lighthouse_caridad` chain, island index 4 and a run seed
- **WHEN** its island is generated twice, and once more after the island cache is cleared
- **THEN** all three islands have the same variant

#### Scenario: Seed 0 is the standard
- **GIVEN** the shipped `lighthouse_caridad` chain
- **WHEN** its island is generated for run seed 0 at island index 4
- **THEN** the island has no variant: it is the standard lighthouse key

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `lighthouse_caridad` chain (standard 1.0, the dark lighthouse 0.35)
- **WHEN** the variant is drawn at island index 4 for run seeds 1 to 400
- **THEN** the dark lighthouse comes on 20% to 32% of them and the standard on the rest

#### Scenario: The ground does not change with the variant
- **GIVEN** a run seed whose lighthouse key draws the dark lighthouse
- **WHEN** that island is compared with the same seed's island generated with the variant left out
- **THEN** every row, pick-up, landing, standing POI and route is the same

#### Scenario: Once a run
- **GIVEN** a run whose draws give the blue hole at islands 3 and 5, with the reef offered at both
- **WHEN** the variant of island 5 is asked
- **THEN** it is the standard, and island 3 keeps the hole

### Requirement: The blue hole
The reef chain (`reef_traps`) SHALL list the variant `hoyo` with the standard's weight and once a run, so a run meets it on one reef at most (`docs/ISLANDS.md` "Chain variants", reef Variant B). The island is named "El hoyo azul" ("The blue hole") with its own description, and each player says one line on landing. Its signature POI is the hole (`hoyo_azul`), placed first, and its overrides set the layout rule to `BLUE_HOLE`, the guaranteed POIs to the lobster traps (with the NPCs who stand there), the flotsam line, the palm grove and the empty raft, the rolled zones to the sea grape alone and the POI count to 5–6: on no stage of the reef's growth is the limestone cave built, so the island has no cave shade, no seep and no low-tide chamber. Its size and growth, routes, pick-ups and creature rules are the chain's. The hole's POI anchors on its rim (`LAGOON_EDGE`, within 60 s of the landing) and stands a sign there: «CUIDAO: HOYO AZUL. EL FONDO NO SE VE.», and under it «Ahí abajo 'tá el motor de Chicho. El que lo saque, que lo use... si los peces león lo dejan». Five to seven lionfish hang on the hole's brackish ring, at least 2 cells apart; their posts roll after every other post rule, so no other island's creatures move, and the standard reef (which has no brackish water) has none. A standard reef's text and hash are unchanged. Exactly 1 player can build a raft from what the island holds and reach every POI without swimming.

#### Scenario: Solo, landing at the blue hole
- **GIVEN** exactly one offline player whose next island is a reef cay that draws the blue hole
- **WHEN** they land on it
- **THEN** the map page names it "El hoyo azul", their player says the hole's line once, the hole's sign stands on its rim, the lobster traps are placed and no cave is, and five to seven lionfish hang on the brackish ring

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `reef_traps` chain (standard 1.0, the blue hole 1.0)
- **WHEN** the variant is drawn at island 3's index for run seeds 1 to 400
- **THEN** the blue hole comes on 40% to 60% of them, and no run has it on two of its reefs

#### Scenario: A standard reef keeps its hash
- **GIVEN** run seeds 1 to 40 whose reef cays draw the standard
- **WHEN** their islands are generated
- **THEN** each has the same text and island hash as before the blue hole existed
