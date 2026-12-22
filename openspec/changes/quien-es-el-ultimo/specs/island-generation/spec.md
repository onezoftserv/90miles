## ADDED Requirements

### Requirement: What a run number brings
For any run number the game SHALL tell, without building an island, what the number decides on its own for each of the journey's six islands and each heading on offer there: the island's look (its variant, or its reef's drawing), the set pieces that will stand on it and the people who will be there, and whether the thing is certain (islands 1, 2 and 6, which every party meets) or on one of the two headings of a fork. It SHALL ask the same rules the game places each of them with. It SHALL leave out what only a built island or the run itself decides: `virgen_del_cayo`, `balsa_rota`, `the_funeral`, `the_bale`, optional routes and whoever a rule stands beside one (Papo at the wreck, Ramón by his boat on the coast cay), the parajes a reef lays, and the lancheros. It SHALL never read, count or name the secret cay. Reading SHALL change nothing. With exactly 1 player the answer is the same, because party size is not part of it.

#### Scenario: Solo, the reading is what stands there
- **GIVEN** twelve run numbers and one offline player
- **WHEN** islands 1 and 2, and a storm key and a wreck where the number deals one, are built and compared with the reading
- **THEN** each holds the look, the set pieces and the people the reading named, and no other set piece or person except those this requirement leaves out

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
- **THEN** it brings the standard looks and no set piece
