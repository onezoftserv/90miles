## ADDED Requirements

### Requirement: The road to whoever ordered it
When the party stands on an island where Felo's thing lies, and the fork ahead offers the island of whoever ordered it ("Somebody ordered it" of `npcs-dialogue`), every peer on the island SHALL be told once: a page of its own on the notice row, after the fork's line and every other page of it, with who it is, the island by the name the arrow gives it, the thing, and that they pay well. It is worked out on each peer from the run's number and what lies on the beach, and nothing is sent for it; a joiner reads it with the rest of the fork's pages. A fork that does not offer that island says nothing, and neither do the needle and the secret cay. The arrow, a vote and the crossing treat that heading like any other. With exactly 1 player, offline, the same.

#### Scenario: Solo, the page
- **GIVEN** one offline player in a run where Mirta ordered it, landing on island 3 with the barber's chair beside the raft, whose fork offers the lighthouse and the reef
- **WHEN** the fork's line and its small print have had their time
- **THEN** the row says "Mirta 'tá en el cayo del arrecife, esperando el sillón de barbero, y paga bien."

#### Scenario: Solo, the thing was sold
- **GIVEN** the same player, who gave it to the balseros of island 2
- **WHEN** they land on island 3
- **THEN** no page speaks of Mirta

#### Scenario: Solo, an earlier fork
- **GIVEN** one offline player with the thing on island 2, in a run where Tito, on island 5, ordered it
- **WHEN** they land there
- **THEN** no page speaks of him, and one does on island 4

#### Scenario: Somebody who joins there
- **GIVEN** a client who joins on island 3 of that run, with the chair on the beach
- **WHEN** they read the fork's pages
- **THEN** the page about Mirta is one of them
