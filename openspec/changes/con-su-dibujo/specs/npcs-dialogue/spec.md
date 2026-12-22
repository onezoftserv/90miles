## MODIFIED Requirements

### Requirement: Traders
A standing NPC with a trader file SHALL trade. The file lists his offers (an item and count, or a favour applied as effects to the buyer), each offer's worth and stock, how wary he starts, and his reach. When a player's talk with a trader ends, that player's trade panel SHALL open and list the offers with their price in units of the item the player holds out, and show at its right, in slots like the strip's, that item with the highlighted offer's price and under it what the offer gives. Ramón (rope, fishing line), Mirta (island 4) and Tito (island 5, the last reef, since island 6 became the final bar) are the first three; their lines are handwritten in Spanish and English. One offline player trades alone; no rule needs a teammate.

#### Scenario: Solo, the panel follows the talk
- **GIVEN** one offline player who has done Ramón's favour and holds coconuts
- **WHEN** they talk to him and the talk's last line is dismissed
- **THEN** the trade panel opens with a row for rope, a row for fishing line and a gift row

#### Scenario: The last reef's trader
- **GIVEN** the shipped journey and NPCs
- **WHEN** Tito's and Fefa's spawn rules are read
- **THEN** both stand on island 5 only, on the reef, and no NPC's rule names island 6 with the reef's chain

### Requirement: Choices in a talk
A dialogue state MAY end with one to three choices, each with words in Spanish and English, conditions, effects and the state whose lines follow. When a talk with a standing NPC runs to its last line on the peer of the player who talked, and the state that holds that line has choices whose conditions hold for that player, a choice panel SHALL open on that player's HUD at the NPC: the NPC's portrait and name, one row per choice, and the keys, in a window as wide as its words centred where the talk's card stood. Up and down move the highlight, interact asks the host for the highlighted choice, pause closes the panel and picks nothing; it also closes as the trade panel does (out of reach, downed, the HUD taken). The host SHALL accept the ask only from a player who can act, has met the NPC, stands within 3 tiles of it, and whose last talk with that NPC ended on that line, for a choice of that line's state whose conditions hold for them; then it applies the choice's effects to that player and the NPC says the choice's next lines to them alone, and that offer is spent (the last of those lines is what a later choice may answer). Any other ask changes nothing. An NPC that trades keeps its trade panel after a talk and opens no choices. Solo: the ask is a local call and the one player picks. Co-op: only the player who talked picks; run flags the choice sets reach every peer.

#### Scenario: Solo, a pick
- **GIVEN** one offline player whose talk ended on a line whose state has two choices that hold for them
- **WHEN** they pick the second
- **THEN** its effects apply to them and its next lines play in their talk panel

#### Scenario: Closing picks nothing
- **GIVEN** that panel open
- **WHEN** the player presses pause
- **THEN** the panel closes and no effect applied

#### Scenario: A client's stale ask is refused
- **GIVEN** a host and a client whose player's last talk with the NPC ended on a line with no choices
- **WHEN** the client asks for a choice of an earlier talk's line
- **THEN** the host applies nothing and says nothing

#### Scenario: Out of reach, or a choice the line lacks
- **GIVEN** a player whose talk ended on a line with choices
- **WHEN** they ask from 4 tiles away, or ask for a choice that line does not have
- **THEN** the host applies nothing and the offer stands

#### Scenario: One pick per offer
- **GIVEN** a player who has picked a choice
- **WHEN** they ask for a choice of the same line again without a new talk
- **THEN** the host applies nothing
