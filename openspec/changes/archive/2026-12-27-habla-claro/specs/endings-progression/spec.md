## MODIFIED Requirements

### Requirement: Who stands in the picture
The picture SHALL draw the living players, in the summary's order, each in their own look (their slot's clothing and their *pinta*), then the companions who arrived, in NPC id order, each in their NPC look; a companion with no look SHALL be left out rather than drawn as anyone else. The companion whose NPC names the ending as its arrival ending (Yunior in *El Niño*) SHALL stand at the picture's lead spot when it has one. In a picture with chairs (*Los que llegamos*), there SHALL be one empty chair for each loss: one for each lost companion (any fate but arrived or stayed), with what their empty-chair role leaves on it (Papo's dented flask, Dayana's aloe, Alfredo's pills, Marisol's coconut, Ramón's son's photo, El Chino's internet card, Tomás's straw hat, Yusnavy's baseball), then one plain chair for each dead player. Every peer SHALL draw the same people in the same places.

#### Scenario: Two players, Papo lost
- **GIVEN** two players who land after Papo died of thirst
- **WHEN** the *Los que llegamos* picture is drawn
- **THEN** two figures stand at the pier in their own looks and one empty chair carries the dented flask

#### Scenario: The kid leads
- **GIVEN** one offline player who lands with a companion whose NPC names *El Niño* as its arrival ending
- **WHEN** the picture is drawn
- **THEN** that companion stands at the lead spot at the waterline and the player stands behind

#### Scenario: Both peers draw the same party
- **GIVEN** a host and a client who land together
- **WHEN** each summary shows
- **THEN** both pictures draw the same two figures, in the same looks, at the same places
