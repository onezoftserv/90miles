## ADDED Requirements

### Requirement: The ending's picture
A run whose ending has a picture SHALL show it behind that ending's scene: a drawn place seen from above in the game's own ground art, at the hour the ending names, with the props its data lists. *Todos* SHALL show the party walking up a beach at dawn from the vessel they landed in; *Los que llegamos* the survivors at the root of a pier in the morning beside a row of chairs; *Solo* the lone survivor at a pay phone at dusk with a trail of footprints from the waterline; *Devuelto* the party crouched on the cutter's deck at night, a coast guard standing over them and the coast's lights behind; *El Niño* the kid at the waterline at sunrise with the others behind him. A prop tied to a vessel SHALL show only when the party landed in that vessel, and a prop tied to a run flag only while that flag holds (the galleguito, `galleguito_a_bordo`). The scene's pages SHALL be written on a caption card low on the picture, like subtitles, its first page (the title) as the caption's heading and its last two lines on show, keeping to the lower half of the screen so the people stay in view; after a landing, once the scene's pages are written, the picture SHALL darken under the shade and the libreta SHALL be read back on the centred card as before. Reading times, presses and the end of the card SHALL be as before. The picture SHALL be drawing only, made on each peer from its own summary and never sent. An ending with no picture SHALL play the card as before. Solo: the picture works with one player and needs no teammate.

#### Scenario: Solo, a lone balsero lands
- **GIVEN** one offline player whose final crossing ends with them alive
- **WHEN** the summary shows
- **THEN** the *Solo* picture is behind the card with exactly one figure drawn in that player's look, at the pay phone, and the caption's heading is "Solo."

#### Scenario: The libreta after the picture
- **GIVEN** that landing card, with the scene's pages written
- **WHEN** the first libreta entry is written
- **THEN** the caption hides, the shade darkens over the picture and the centred card shows the libreta entry

#### Scenario: Devuelto
- **GIVEN** one offline player whose raft the cutter rams on the final crossing
- **WHEN** the summary shows
- **THEN** the *Devuelto* picture is behind the caption with that player crouched on the deck, and the card ends after the scene's pages

#### Scenario: The galleguito rode the last crossing
- **GIVEN** a landing in *Todos* with the flag `galleguito_a_bordo` set
- **WHEN** the picture is drawn
- **THEN** the gull stands on the sand ahead of the party; without the flag there is no gull

### Requirement: Who stands in the picture
The picture SHALL draw the living players, in the summary's order, each in their own look (their slot's clothing and their *pinta*), then the companions who arrived, in NPC id order, each in their NPC look; a companion with no look SHALL be left out rather than drawn as anyone else. The companion whose NPC names the ending as its arrival ending (Yunior in *El Niño*) SHALL stand at the picture's lead spot when it has one. In a picture with chairs (*Los que llegamos*), there SHALL be one empty chair for each loss: one for each lost companion (any fate but arrived or stayed), with what their empty-chair role leaves on it (Papo's dented flask, Dayana's aloe, Alfredo's pills, Marisol's coconut, Ramón's son's photo, El Chino's internet card, Tomás's cap, Yusnavy's baseball), then one plain chair for each dead player. Every peer SHALL draw the same people in the same places.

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

## MODIFIED Requirements

### Requirement: The ending scene
A run that lands or ends as `devuelto` SHALL get its ending by the design's order (devuelto, el niño, solo for one survivor, todos, los que llegamos). Its handwritten scene, an ENDING dialogue file whose first line is the title, SHALL open the landing card before the libreta, written over the ending's picture when it has one ("The ending's picture"). For `devuelto` the scene SHALL be the whole card, under the heading "Devuelto". A player dead at a landing SHALL see no card. A scene line that names conditions SHALL show only when they hold against the run's flags at its end (a flag set, a quest done, all of, any of, each one negated or not); a line with none always shows.

#### Scenario: A lone balsero lands
- **GIVEN** one offline player whose final crossing ends with them alive
- **WHEN** the summary shows
- **THEN** the card opens on "Solo." before the libreta is read back

#### Scenario: A line that waits for a flag
- **GIVEN** a scene line that shows only while `almendron_a_bordo` is set
- **WHEN** one offline player lands after crossing in the almendrón, and another lands having never used it
- **THEN** the first card shows the line and the second does not
