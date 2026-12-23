## ADDED Requirements

### Requirement: Whoever talks is seen
The host SHALL stand a person, a camp's mates and its pile where no palm's drawing hides a quarter or more of a figure (the cell behind its foot and the crown over the four rows behind) and not right beside a fixed thing that answers the interact button: a palm, the workbench, the raft's site, the arrow post, the chest, a sign, drinking water, a set piece, the manual, the place of Ánimo or a page by a POI. The same island and run SHALL give the same cells. Exactly 1 player, offline, the same.

#### Scenario: Solo, the camp that calls you
- **GIVEN** one offline player on the coast cay's village, where the balseros camp by the last palm
- **WHEN** they walk up to the one who shouted, from any side
- **THEN** no palm hides the talker, the mates or the pile, none of them stands right beside the bench, a palm or the arrow post, and the button talks to them

#### Scenario: Solo, the page by the camp
- **GIVEN** one offline player on a reef where the balseros camp by the palm grove whose songbook lies there
- **WHEN** the camp is pitched
- **THEN** neither its pile nor a mate is on the songbook's cell

#### Scenario: Solo, the first person of the game
- **GIVEN** one offline player on the sandbar with la señora del cayo by her palm
- **WHEN** they look for her
- **THEN** she stands in plain sight within 5 tiles of that palm

### Requirement: How far a person steps aside
"Whoever talks is seen" SHALL choose among the cells a rule allows: its ground, its tiles apart and the cells closed to people come first. A person SHALL take the clear cell nearest their place when it is at most 4 tiles farther than the nearest cell of all; else, by the same measure, the nearest that no palm hides; else the nearest. A camp's mates and pile SHALL take theirs round the talker, within the camp, in the same order, and never on a page by a POI.

#### Scenario: Solo, nowhere else to stand
- **GIVEN** one offline player on an island where every cell within 4 tiles of a person's nearest is hidden by palms
- **WHEN** the host stands that person
- **THEN** they stand on the nearest cell, as before

#### Scenario: Solo, who hides still hides
- **GIVEN** one offline player on the coast cay where El Chino hides in the scrub
- **WHEN** the host stands him
- **THEN** he is on a scrub cell

### Requirement: What the seed lays does not follow the people
What is laid by dice that ask where the people are (the locked box and its clue, the slogans and their cache, a favour's things, the boatman's parts, the found pages) SHALL be drawn by the people's places, as if nobody had stepped aside from them. Only what somebody then stands on SHALL go to the nearest free cell. Exactly 1 player, offline, the same.

#### Scenario: Solo, the seed's box stays
- **GIVEN** one offline player on an island whose people stepped aside
- **WHEN** the locked box and its clue are laid
- **THEN** each lies where the same run seed laid it when nobody did, unless somebody stands there

## MODIFIED Requirements

### Requirement: A standing NPC on the journey
An NPC whose data has presence `STANDING` and a spawn rule with timing `ON_GENERATE` SHALL stand on each island whose index lies in the rule's island range and whose chain is one of the rule's chains, on at most `max_per_run` islands of a run. The host SHALL choose the cell: the free dry cell (beach, dune, scrub or rock) nearest the anchor of the rule's POI on the generated island that a player can walk to from the landing, never the anchor itself; or, when the island has no such POI, the nearest such cell 3 or more cells from the first landing cell; and from there the NPC steps aside when nobody would see them ("Whoever talks is seen"). The host SHALL tell every peer, and every player who joins later, where the NPC stands, and each peer SHALL show the NPC there, at the same node path, until the island's furniture goes. An island loaded again (a restart) SHALL show the NPC on the same cell. The NPC SHALL not move, SHALL have no meters and SHALL belong to no group that creatures, patrols or the capture rules read, so it is never a target and cannot be hurt. Its figure SHALL be composed from the tracked people parts with a clothing ramp of its own, not a look slot's. In v1 a matching rule always places (chance and conditions are not rolled). Ramón (`game/resources/npcs/ramon.tres`) SHALL stand on island 3, the first reef of the journey, beside the `lobster_traps` POI, and on no other island.

#### Scenario: Solo, the first reef
- GIVEN a 1-player offline run
- WHEN the player reaches islands 1, 2, 3 and 4 in turn
- THEN Ramón stands on island 3 only, on the cell nearest the lobster traps' anchor that fits and is in plain sight, and islands 1, 2 and 4 have no NPC

#### Scenario: Solo, a restart keeps him
- GIVEN a 1-player offline run that left island 3 for island 4
- WHEN the party is sent back to island 3
- THEN Ramón stands on the same cell as before

#### Scenario: Nothing hunts him
- GIVEN a 1-player offline run on island 3
- WHEN creatures, patrols and the capture rules list the players
- THEN each lists the one player and never Ramón

#### Scenario: A client sees him
- GIVEN a host and a client (with 1 player the host's own placement is the whole case)
- WHEN the party reaches island 3
- THEN the client shows Ramón at the host's position under the same node name

#### Scenario: A joiner is told
- GIVEN a host on island 3 whose party has done the favour
- WHEN a player joins
- THEN the joiner shows Ramón at the host's position and knows the favour is done

### Requirement: What a favour lays
A spawn rule MAY name one favour of its NPC (`lays_for`) and the things laid for it (`lays`: spawn entries). It MAY name `join` in place of a favour: the things are then laid as the NPC says the lines it joins the party with. The host SHALL lay them the first time that favour is asked on an island where that rule stands the NPC, and again each time that island loads anew while the favour is open and was asked, never twice on one load. ITEM rows SHALL be laid as pick-ups that every peer and every player who joins later see, with the harvest hold of their set; their cells are cells of their terrain within their reach of the NPC's place (the cell nearest it, whether or not they stepped aside from there: "Whoever talks is seen") that a player walks to from it, beside one of their listed terrains when they list any, apart from each other, never on another NPC's cell or under an interactable; when fewer cells fit than a row needs, the cells are drawn again without the listed side terrain, then without the spacing. CREATURE rows SHALL be laid as the island's creatures, one beside each item laid before them in laying order, on a cell of their terrain at exactly their reach from that item, else nearer, never on the item. A row whose chance is under 1 is laid only when its draw comes up. The draw is seeded by the run seed, the island number, the NPC and the favour, so the same run lays the same cells. An ITEM row MAY be laid `only_short`: its count is then what the favour takes, and the host SHALL lay only what is missing after what every living player on the island carries and what lies on its ground, and nothing when a player there can already pay the favour; those cells also keep off the raft's ground and the other places kept clear for the interact button. A favour that nobody has been asked lays nothing, and an island where nobody talks to the NPC keeps its loot and creatures. Solo: one player's ask lays everything.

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
