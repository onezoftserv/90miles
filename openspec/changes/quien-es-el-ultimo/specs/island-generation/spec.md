## ADDED Requirements

### Requirement: What a run number brings
For any run number the game SHALL tell, without building an island, what the number decides on its own for each of the journey's six islands and each heading on offer there: the island's look (its variant, or its reef's drawing), the set pieces that will stand on it and the people who will be there, and whether the thing is certain (islands 1, 2 and 6, which every party meets) or on one of the two headings of a fork. It SHALL ask the same rules the game places each of them with. It SHALL leave out what only a built island or the run itself decides: `virgen_del_cayo`, `balsa_rota`, the three things left far inland (`la_que_no_salio`, `la_maleta`, `la_capsula`), `the_funeral`, `the_bale`, optional routes and whoever a rule stands beside one (Papo by the launch he mends, Ramón by his boat on the coast cay), Tomás aboard the freighter, Yunior where there is none of the ground he hides on, the parajes a reef lays, and the lancheros. Nobody SHALL be told on an island when the stops before it already hold them, on every heading, as often as a run may (`NpcData.max_per_run`: the two camps of balseros), nor where the island's variant leaves them out. A companion MAY still be missing from a late island where three stood before them (`CompanionLot.MAX_PER_RUN`), or where the party already met them on the heading it took before (Yusnavy on the rocky key and Alfredo at the lighthouse, whom the lot may also deal to a reef further on: `NpcData.max_per_run`), because both hang on the way the party took; the reading names them all the same. A scene that comes once a run (the night of dominoes) SHALL be told on every island whose dice would bring it, though only the first the party stands on has it. It SHALL never read, count or name the secret cay. Reading SHALL change nothing. With exactly 1 player the answer is the same, because party size is not part of it.

#### Scenario: Solo, the reading is what stands there
- **GIVEN** twelve run numbers and one offline player
- **WHEN** islands 1 and 2 of each, and all six of three of them, are walked and compared with the reading
- **THEN** each holds the look, the set pieces and the people the reading named, less a companion turned away because three stood before or because the walk had already met them, and no other set piece or person except those this requirement leaves out

#### Scenario: A fork is told as two headings
- **GIVEN** a run number whose third stop offers the mangrove and the rocky key
- **WHEN** the number is read
- **THEN** it tells what each of the two would hold, and marks none of it as certain

#### Scenario: The secret cay stays secret
- **GIVEN** a run number whose run hides the secret cay
- **WHEN** the number is read
- **THEN** nothing in the answer says so

#### Scenario: Run number 0
- **GIVEN** run number 0, the islands as drawn
- **WHEN** it is read
- **THEN** it brings the standard looks, for each reef the drawing it is dealt, and no set piece
