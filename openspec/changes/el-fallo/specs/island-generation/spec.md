## MODIFIED Requirements

### Requirement: Flavour signs
A layout MAY list signs: a glyph with a Spanish and an English line. A player who interacts with a sign SHALL see its line in a sign note on their own HUD (inventory-hud "Sign note"), in the game's language; teammates see nothing, and reading changes nothing else, but on a POI's sign whose POI names read effects ("A POI's sign rewards its reading"). A sign's interact prompt reads "[E] Mirar" ("[E] Look" in English), because signs are looked at as much as read. The observation post's dead radio and wall slogans, and the cache's crossed sticks, are signs; their lines satirise the system and daily life and never quote a real person. Exactly 1 player, offline, reads them the same way.

#### Scenario: A solo player reads the wall
- GIVEN one offline player beside a wall slogan on the coast cay, language Spanish
- WHEN they interact with it
- THEN a sign note shows the slogan's Spanish line and the player's inventory and meters are unchanged

#### Scenario: A teammate's reading stays on their screen
- GIVEN a host and a client on the coast cay, the client beside the dead radio
- WHEN the client interacts with it
- THEN the client's HUD shows the radio's line in a note, and the host's HUD shows no note and no bubble

#### Scenario: A sign's prompt has its verb
- **GIVEN** one offline player within 1 tile of a sign on the coast cay and of nothing else, language Spanish
- **WHEN** the HUD is drawn
- **THEN** the prompt over the sign reads "[E] Mirar"

### Requirement: A POI's sign
A POI whose data has a sign (`sign_es`, with `sign_en` and `sign_look`) SHALL put an island sign on its anchor: the layout gives the anchor cell a glyph of its own, standing for the anchor's ground, and an `IslandSignData` with the POI's lines, look and id (`poi_id`); the island's text writes it in a `sign` line, the POI's id its fifth word, and reads it back, refusing a POI id the catalog does not have. A sign that is no POI's (a layout's own, a dressing's) has no id and its line has four words, as before. An island with no such POI writes no sign line from a POI, so its text and hash are unchanged. The island's sign node carries the POI's id.

#### Scenario: The piling's board is read
- **GIVEN** a final bar with the piling
- **WHEN** the layout is built and written to text and read back
- **THEN** it has one sign on the piling's anchor with the board's lines, the look `pilote` and the POI id `el_pilote`, and the text round-trips with the same hash

#### Scenario: Other chains keep their hash
- **GIVEN** the reef, the lighthouse, the mangrove and the rocky key at their test seeds
- **WHEN** they are generated
- **THEN** none writes a sign line from a POI

#### Scenario: A dressing's sign names no POI
- **GIVEN** an island text whose `sign` line has four words, and one whose fifth word names no POI
- **WHEN** each is read back
- **THEN** the first reads a sign with no POI id and the second is refused

## ADDED Requirements

### Requirement: A POI's sign rewards its reading
A POI MAY name read effects for its sign (`PoiData.sign_read_effects`). When a player's sign note opens at such a sign, the host SHALL land those effects on that player if the player is alive, standing and on the island, within the reach the host holds every interaction to (`PlayerBody.HOLD_REACH_PX`), each effect under its own limit, claimed in the run record as every limited effect is (`EffectApplier.apply`); a read that fails a check lands nothing. The piling's board (`el_pilote`) names two: +5 Ánimo to the reader once a run (`ONCE_PER_RUN`: each player's first read) and the run flag `pilote_leido`. A later read shows the ruling as ever and lands nothing more. With exactly 1 player, offline, the lone player swims out and reads it alone.

#### Scenario: Solo reads the ruling once for 5 Ánimo
- **GIVEN** one offline player on a final bar with the piling, Ánimo 50, in the flats within reach of the board
- **WHEN** they press E at the board, close the note, and press E again
- **THEN** the note shows the ruling both times, their Ánimo is 55 after the first read and still 55 after the second, and the run flag `pilote_leido` is set

#### Scenario: Out of reach lands nothing
- **GIVEN** the board's sign and a player 3 tiles from it
- **WHEN** the host hears that player read it
- **THEN** their Ánimo is unchanged and the flag is not set

#### Scenario: Any other sign changes nothing
- **GIVEN** a sign with no POI id, or a POI's sign whose POI names no read effects (the blue hole's, the buoy mast's)
- **WHEN** a player reads it
- **THEN** nothing is told to the host and nothing changes
