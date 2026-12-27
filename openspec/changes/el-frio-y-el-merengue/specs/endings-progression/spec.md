## MODIFIED Requirements

### Requirement: The big thing on the last page
When the crossing that lands the party ends with Felo's thing come ashore, the host SHALL mark the run with it (`tareco:<id>`) before any peer is told that they landed; nothing else sets that mark. In the four endings that land, a marked run's credits SHALL have that thing's line (`lines.md`), by an ending role of Felo's on the run's flags, as the drowned man's is; the cake has one line while it has a tier left and another when it has none. The line SHALL be read over the ending's own picture, where the thing stands ("The ending's picture"): in *Todos* right after the raft's page; in *El Niño* on the beach, after Yunior's first step, among the lines of whoever came ashore with him; and in *Los que llegamos* and *Solo* in the credits. A run that did not land, or ends with the family on the storm key, has none. With exactly 1 player, offline, the same.

#### Scenario: Solo, ninety miles with a toilet
- **GIVEN** one offline player who lands on the raft that carries the toilet
- **WHEN** the ending plays
- **THEN** its credits say "Cruzaste noventa millas con una taza de baño. En la primera esquina hay tres, en la acera, gratis."

#### Scenario: Solo, left on the last bar
- **GIVEN** one offline player who brought the chair as far as island 6 and leaves it by another way than the raft
- **WHEN** they land
- **THEN** no page speaks of the chair

#### Scenario: Solo, lost within sight of land
- **GIVEN** one offline player whose raft breaks up on the last crossing with the bust aboard, and who swims ashore
- **WHEN** the ending plays
- **THEN** no page speaks of the bust

#### Scenario: Solo, a fridge at the pay phone
- **GIVEN** one offline player who lands alone at the marina with the Russian fridge
- **WHEN** the ending plays
- **THEN** the marina's pages say nothing of it, and over the pay phone, with the fridge in line behind them, the credits say "Llegaste con un refrigerador ruso. Tu tía lo enchufó y se fue la luz en to' el barrio. Fue como 'tar en tu casa."

#### Scenario: Solo, what was left of a cake
- **GIVEN** one offline player who lands with a cake that lost its three tiers
- **WHEN** the ending plays
- **THEN** the credits have the gallery's line and not the bakery's

### Requirement: The ending's picture
A run whose ending has a picture SHALL show it behind that ending's scene: a drawn place seen from above in the game's own ground art, at the hour the ending names, with the props its data lists. *Todos* SHALL show the party walking up a beach at dawn from the vessel they landed in; *Los que llegamos* the survivors at the root of a pier in the morning beside a row of chairs; *Solo* the lone survivor at a pay phone at dusk with a trail of footprints from the waterline; *Devuelto* the party crouched on the cutter's deck at night, a coast guard standing over them and the coast's lights behind; *El Niño* the kid at the waterline at sunrise with the others behind him. A run that landed in a place ("A place behind the beach") SHALL show two pictures, one after the other and once each: where the ending's own is the arrival (*Todos*, *El Niño*), that one first, and the place's from its first page to the end of the scene; where it is what comes after (*Los que llegamos*, *Solo*), the scene SHALL open under the full shade, as if before day, the place's picture come out of it with the place's first page and stay until its last is read, and then the ending's own. Each change SHALL go down into the shade and up out of it while the next page is already being written: it takes no reading time and a press skips nothing by it. The photo over the line written on land ("The landing card", whose words on it this narrows) SHALL be cut from the picture that goes last, the place in *Todos* and *El Niño* and the ending's own in *Los que llegamos* and *Solo*, also when the pages were hurried past the change. A prop tied to a vessel SHALL show only when the party landed in that vessel, and a prop tied to a run flag only while that flag holds (the galleguito, `galleguito_a_bordo`). A run that landed with Felo's thing ("The big thing on the last page") SHALL have it standing in the ending's own picture, at the one spot that picture has for it, as it was when it landed (the cake with the tiers it has, the mattress wet if a squall hit it, the backdrop open as on the beach, the fridge empty), whichever of the eight it is, hiding nobody; never in a place's picture, nor in the pictures the Recuerdos page builds, which know no flag. A picture with no such spot (*Devuelto*, the family's) shows none. The scene's pages SHALL be written on a caption card low on the picture, like subtitles, its first page (the title) as the caption's heading and its last two lines on show, keeping to the lower half of the screen so the people stay in view; after a landing, once the scene's pages are written, the picture SHALL darken under the shade and the libreta SHALL be read back as "The landing card" says. Reading times, presses and the end of the card SHALL be as before. The picture SHALL be drawing only, made on each peer from its own summary and never sent. An ending with no picture SHALL play the card as before, and a place with no picture its pages over the ending's. Solo: the picture works with one player and needs no teammate.

#### Scenario: Solo, a lone balsero lands
- **GIVEN** one offline player whose final crossing ends with them alive, with no place known
- **WHEN** the summary shows
- **THEN** the *Solo* picture is behind the card with exactly one figure drawn in that player's look, at the pay phone, and the caption's heading is "Solo."

#### Scenario: Solo, first the grass and then the telephone
- **GIVEN** one offline player who lands at the golf course with nobody
- **WHEN** the scene plays
- **THEN** the title, the raft and the wet sand are read in the dark, the golf course comes up with the grass without a cow and stays until the man's answer, with exactly one figure in that player's look beside him, and the pay phone is behind the rest, under the same heading "Solo."

#### Scenario: Everybody, first the beach and then the marina
- **GIVEN** two players who land at the marina with Papo
- **WHEN** *Todos* plays
- **THEN** the beach at dawn with the raft is behind the pages up to the epilogue's, and from the hundred yachts to the end the three of them stand on the dock

#### Scenario: The libreta after the picture
- **GIVEN** that landing card, with the scene's pages written
- **WHEN** the first libreta entry is written
- **THEN** the caption hides, the shade darkens over the picture and the open libreta shows the entry

#### Scenario: Devuelto
- **GIVEN** one offline player whose raft the cutter rams on the final crossing
- **WHEN** the summary shows
- **THEN** the *Devuelto* picture is behind the caption with that player crouched on the deck, and the card ends after the scene's pages

#### Scenario: The galleguito rode the last crossing
- **GIVEN** a landing in *Todos* with the flag `galleguito_a_bordo` set
- **WHEN** the picture is drawn
- **THEN** the gull stands on the sand ahead of the party; without the flag there is no gull

#### Scenario: Solo, a toilet on the beach
- **GIVEN** one offline player with a companion who lands on the raft with the toilet, in *Todos*
- **WHEN** the picture is drawn
- **THEN** the toilet stands on the sand to the left of them, hiding nobody, and it is in no other picture of that landing

#### Scenario: Four and nine
- **GIVEN** a landing in *Los que llegamos* with nine people (four players and five companions), five chairs and the backdrop
- **WHEN** the picture is drawn on a host and a client
- **THEN** on both the backdrop stands behind the first chairs and every head can be seen

#### Scenario: Solo, and ten chairs
- **GIVEN** the picture of *Los que llegamos* for one player and ten who were lost, with the backdrop
- **WHEN** it is drawn
- **THEN** the backdrop hides none of the ten chairs
