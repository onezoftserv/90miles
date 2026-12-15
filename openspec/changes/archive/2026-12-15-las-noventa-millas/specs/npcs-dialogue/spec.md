## MODIFIED Requirements

### Requirement: Traders
A standing NPC with a trader file SHALL trade. The file lists his offers (an item and count, or a favour applied as effects to the buyer), each offer's worth and stock, how wary he starts, and his reach. When a player's talk with a trader ends, that player's trade panel SHALL open and list the offers with their price in units of the item the player holds out. Ramón (rope, fishing line), Mirta (island 4) and Tito (island 5, the last reef, since island 6 became the final bar) are the first three; their lines are handwritten in Spanish and English. One offline player trades alone; no rule needs a teammate.

#### Scenario: Solo, the panel follows the talk
- **GIVEN** one offline player who has done Ramón's favour and holds coconuts
- **WHEN** they talk to him and the talk's last line is dismissed
- **THEN** the trade panel opens with a row for rope, a row for fishing line and a gift row

#### Scenario: The last reef's trader
- **GIVEN** the shipped journey and NPCs
- **WHEN** Tito's and Fefa's spawn rules are read
- **THEN** both stand on island 5 only, on the reef, and no NPC's rule names island 6 with the reef's chain
