## MODIFIED Requirements

### Requirement: Favours asked in turn
A favour after an NPC's first that has `<quest>_active` lines SHALL be asked in turn: the favour asked in turn is the first open favour after the first, in the NPC's list order, that has `<quest>_active` lines, and only once the first favour is done. A favour that one of the NPC's spawn rules lays for SHALL be asked in turn only on an island where the rule standing the NPC lays for it; elsewhere it is neither offered nor reminded of, and a player who carries what it asks still pays it. The talk that pays a favour SHALL play its `<quest>_done` lines and then, when a favour is now asked in turn that this player has not heard, that favour's `<quest>_offer`. A later talk of a player who has not heard the offer of the favour asked in turn SHALL play that offer in place of a chat line and closing line. Once a player has heard it, their talks SHALL play a chat line and then one line of its `<quest>_active` while it is open. Once no favour is asked in turn and the first favour is done, the closing line SHALL come from the `<quest>_after` of the last done favour in list order that has `_after` lines, else from the first favour's. A favour with no `_active` lines SHALL never be asked in turn and keeps the rules of "Later favours". Each player hears an offer once; whether anyone in the party heard it is kept for the run on the host. Solo: one player hears every offer and pays every favour alone. Co-op: any player may pay it, once, for the party, and each player hears the offer themselves.

#### Scenario: Solo, the traps are asked after the wood
- **GIVEN** one offline player who has met Ramón and holds 2 driftwood
- **WHEN** they hand him the wood
- **THEN** the talk plays `ramon_la_nasa_done` and then `ramon_las_nasas_offer`

#### Scenario: Solo, then the traps are open
- **GIVEN** that player after that talk, holding no traps
- **WHEN** they talk to him again
- **THEN** the talk is one `chat` line and one `ramon_las_nasas_active` line

#### Scenario: A teammate who was not there
- **GIVEN** a party in which one player paid *La nasa* and another player has met Ramón but not heard the traps
- **WHEN** the other player talks to him
- **THEN** their talk is `ramon_las_nasas_offer`, and their next talk ends with a `ramon_las_nasas_active` line

#### Scenario: Before the wood, nothing is asked
- **GIVEN** a player who has met Ramón with *La nasa* open
- **WHEN** they talk to him again
- **THEN** the talk is one `chat` line and one `ramon_la_nasa_active` line, as before

#### Scenario: A favour taken by hand is never asked
- **GIVEN** a player after *La nasa* and *Las nasas* are done, with *La foto* open
- **WHEN** they talk to Ramón on the first reef
- **THEN** no line of `ramon_la_foto_offer` plays and the closing line comes from `ramon_las_nasas_after`

#### Scenario: Solo, no traps on the last cay
- **GIVEN** one offline player who meets Ramón on the last cay
- **WHEN** they mend his trap and talk to him again
- **THEN** he thanks them, asks for no traps, and the later talk closes with a `ramon_la_nasa_after` line

#### Scenario: Asked on the reef, met again on the last cay
- **GIVEN** a player who heard *Las nasas* on the first reef and did not pull them
- **WHEN** they talk to Ramón on the last cay
- **THEN** he does not remind them, and four traps they carry would still pay the favour

### Requirement: What a favour lays
A spawn rule MAY name one favour of its NPC (`lays_for`) and the things laid for it (`lays`: spawn entries). It MAY name `join` in place of a favour: the things are then laid as the NPC says the lines it joins the party with. The host SHALL lay them the first time that favour is asked on an island where that rule stands the NPC, and again each time that island loads anew while the favour is open and was asked, never twice on one load. ITEM rows SHALL be laid as pick-ups that every peer and every player who joins later see, with the harvest hold of their set; their cells are cells of their terrain within their reach of the NPC's cell, beside one of their listed terrains when they list any, apart from each other, never on another NPC's cell or under an interactable; when fewer cells fit than a row needs, the cells are drawn again without the listed side terrain, then without the spacing. CREATURE rows SHALL be laid as the island's creatures, one beside each item laid before them in laying order, on a cell of their terrain at exactly their reach from that item, else nearer, never on the item. A row whose chance is under 1 is laid only when its draw comes up. The draw is seeded by the run seed, the island number, the NPC and the favour, so the same run lays the same cells. A favour that nobody has been asked lays nothing, and an island where nobody talks to the NPC keeps its loot and creatures. Solo: one player's ask lays everything.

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

### Requirement: Dayana on a reef cay
Dayana SHALL stand on the reef cay of islands 3 to 5 that the lot picks for her (chance 0.6), a few tiles from the landing, at most once a run. The first talk SHALL play her greeting and joining lines and she SHALL join the party with her broken ankle. As she says her deal, one aloe SHALL be laid on dry ground within 10 tiles of her, since a reef has none of its own. Her lines, spawn rule, status, skill and ending roles SHALL be data (`resources/npcs/dayana.tres`, `dialogue/dayana_*.tres`).

#### Scenario: A lone balsero meets her
- **GIVEN** one offline player on the reef cay the lot picked for her
- **WHEN** they talk to Dayana
- **THEN** they hear her greeting and her deal, and she limps after them

#### Scenario: The aloe she asks for
- **GIVEN** one offline player on the reef cay the lot picked for her
- **WHEN** she asks for an aloe and a rag
- **THEN** one aloe lies a short walk from where she stood
