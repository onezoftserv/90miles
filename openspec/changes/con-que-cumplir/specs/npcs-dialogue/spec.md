## MODIFIED Requirements

### Requirement: What a favour lays
A spawn rule MAY name one favour of its NPC (`lays_for`) and the things laid for it (`lays`: spawn entries). It MAY name `join` in place of a favour: the things are then laid as the NPC says the lines it joins the party with. The host SHALL lay them the first time that favour is asked on an island where that rule stands the NPC, and again each time that island loads anew while the favour is open and was asked, never twice on one load. ITEM rows SHALL be laid as pick-ups that every peer and every player who joins later see, with the harvest hold of their set; their cells are cells of their terrain within their reach of the NPC's cell that a player walks to from it, beside one of their listed terrains when they list any, apart from each other, never on another NPC's cell or under an interactable; when fewer cells fit than a row needs, the cells are drawn again without the listed side terrain, then without the spacing. CREATURE rows SHALL be laid as the island's creatures, one beside each item laid before them in laying order, on a cell of their terrain at exactly their reach from that item, else nearer, never on the item. A row whose chance is under 1 is laid only when its draw comes up. The draw is seeded by the run seed, the island number, the NPC and the favour, so the same run lays the same cells. An ITEM row MAY be laid `only_short`: its count is then what the favour takes, and the host SHALL lay only what is missing after what every living player on the island carries and what lies on its ground, and nothing when a player there can already pay the favour; those cells also keep off the raft's ground and the other places kept clear for the interact button. A favour that nobody has been asked lays nothing, and an island where nobody talks to the NPC keeps its loot and creatures. Solo: one player's ask lays everything.

#### Scenario: Nothing before the ask
- **GIVEN** one offline player on the first reef who has not paid *La nasa*
- **WHEN** they meet Ramón
- **THEN** no `nasa_de_ramon` lies on the island and the island has only its own morays

#### Scenario: Solo, the ask lays the traps and the morays
- **GIVEN** one offline player on the first reef
- **WHEN** Ramón asks them for his traps
- **THEN** four `nasa_de_ramon` pick-ups lie on shallows within 14 tiles of him, each at least 4 tiles from the others when the island allows it, each taking a 4 s hold, and two more morays lie each 2 tiles from one of the first two traps

#### Scenario: The same run lays the same cells
- **GIVEN** the same run seed, island and NPC
- **WHEN** the lay cells are drawn twice
- **THEN** both draws give the same cells

#### Scenario: A restart lays them again
- **GIVEN** a party that was asked for the traps on the first reef and has not paid them
- **WHEN** the first reef loads anew
- **THEN** the traps and the two morays are laid again

#### Scenario: A client sees the traps
- **GIVEN** a host and a client on the first reef (with 1 player the host's own pick-ups are the whole case)
- **WHEN** the client's player is asked for the traps
- **THEN** the client sees the four traps and can pull one, which goes to the client's player

#### Scenario: Solo, only what is short
- **GIVEN** one offline player with one nail in the bag, on an island with two nails on the ground, and a favour that takes four laid `only_short`
- **WHEN** the favour is asked
- **THEN** one more nail is laid

#### Scenario: The whole party's bags count
- **GIVEN** a host and a client with one nail each on an island with none (with 1 player the host's own bag is the whole case)
- **WHEN** the client's player is asked for four nails
- **THEN** two nails are laid, at the same spots on both peers, and none when the host's player is asked after

### Requirement: Starting their motor
Their favour SHALL be paid by a player talking to them again with a Mecánico or Papo in the party, or with four nails, which are taken only when there is neither. As they ask for it, the nails the island and the party are short of four SHALL be laid on dry ground within 12 tiles of them (`only_short`, "What a favour lays"), and their ask SHALL say that nails turn up about there. It SHALL give that player the two tubes and 10 Ánimo, mend their raft, end the argument and put them in the credits of every ending with an arrival.

#### Scenario: A lone player with four nails
- **GIVEN** one offline player who is no Mecánico and carries four nails
- **WHEN** they talk to them again
- **THEN** the nails go, they have two tubes and 10 more Ánimo, and the raft is whole

#### Scenario: A lone Mecánico
- **GIVEN** one offline Mecánico
- **WHEN** they talk to them again
- **THEN** the motor starts and no nail is taken

#### Scenario: A lone player on an island with no nails
- **GIVEN** one offline player who is no Mecánico, with empty hands, on an island with no nails where the crew stand
- **WHEN** the crew ask for a mechanic or four nails
- **THEN** four nails lie within a walk of the crew, and handing them over starts the motor

#### Scenario: A lone Mecánico finds no gift
- **GIVEN** one offline Mecánico on an island with no nails
- **WHEN** the crew ask
- **THEN** no nail is laid

### Requirement: Dayana on a reef cay
Dayana SHALL stand on the reef cay of islands 3 to 5 that the lot picks for her (chance 0.6), a few tiles from the landing, at most once a run. The first talk SHALL play her greeting and joining lines which end with the question of taking her along ("Taking a companion along"), and on a yes she SHALL join the party with her broken ankle. As she says her deal, one aloe SHALL be laid on dry ground within 10 tiles of her, since a reef has none of its own, and one rag within the same reach when neither the reef nor the party has one. Her lines, spawn rule, status, skill and ending roles SHALL be data (`resources/npcs/dayana.tres`, `dialogue/dayana_*.tres`).

#### Scenario: A lone balsero meets her
- **GIVEN** one offline player on the reef cay the lot picked for her
- **WHEN** they talk to Dayana
- **THEN** they hear her greeting and her deal, and on "Vente conmigo" she limps after them

#### Scenario: The aloe she asks for
- **GIVEN** one offline player on the reef cay the lot picked for her
- **WHEN** she asks for an aloe and a rag
- **THEN** one aloe lies a short walk from where she stood

#### Scenario: The rag she asks for
- **GIVEN** one offline player with no rag on a reef cay with none, where the lot picked her
- **WHEN** she asks for an aloe and a rag
- **THEN** one rag lies a short walk from her, and on a reef that has one already none is added
