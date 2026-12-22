## MODIFIED Requirements

### Requirement: Refused uses
Before sending, the HUD SHALL check the use against the state this peer sees, by the rules the host applies, and on failure show a reason for 2 s, and 0.05 s more for each glyph past 30, above the selected item's line and send nothing. Reasons: an empty slot, no use, down outside a last stand, on a crossing, a target out of reach or not usable, and a failed condition (naming the missing tool). The host still decides and, where its state differs, refuses and changes nothing. Solo the same.

#### Scenario: No blade for the coconut
- **GIVEN** a solo player holding a coconut and no item that opens coconuts, the coconut selected
- **WHEN** they press F
- **THEN** "Te falta con qué abrir el coco." shows, nothing is sent and the coconut stays

#### Scenario: Empty slot
- **GIVEN** a solo player with an empty slot selected
- **WHEN** they press F
- **THEN** "No tienes nada ahí." shows and nothing is sent

#### Scenario: On the crossing
- **GIVEN** a solo player on the raft crossing holding a rain cup, selected
- **WHEN** the strip is drawn and they press F
- **THEN** the selected item's line shows no "[F]", "En plena travesía no se puede." shows, nothing is sent and the cup stays

#### Scenario: Forged use
- **GIVEN** a client that sends a use for a slot it has nothing in
- **WHEN** the host receives it
- **THEN** nothing changes

#### Scenario: A long reason alone
- **GIVEN** a solo player told a reason of 80 glyphs
- **WHEN** 3 s pass
- **THEN** it still shows, and an alert that waited took its place no later than 2 s in, had there been one

### Requirement: Prompt placement
The prompt SHALL sit centred over its target at whole pixels, its bottom edge just above the target, or above the name tag when the target is a player. It is at most 240 px wide, a longer line going on under itself, broken at its words, so no word of what a press does or costs is lost, and it stays inside x 4 to 636 and y 22 to 302 without covering the meters, the day phase, the teammate list, the secret-cay needle and note, or the strip and its lines. Solo the same.

#### Scenario: Over a downed teammate
- **GIVEN** a co-op player within 1 tile of a downed teammate whose name tag shows
- **WHEN** the prompt "[E] Arrastrar a Papo" is drawn
- **THEN** it sits above the tag and overlaps it nowhere

#### Scenario: At the edge of the view
- **GIVEN** a solo player at the island's west edge, where the camera stops, within 1 tile of driftwood near the view's left edge
- **WHEN** the prompt is drawn
- **THEN** its rect lies inside x 4 to 636 and y 22 to 302 and over no HUD panel

#### Scenario: Solo at the chair that ends the run
- **GIVEN** one offline player on the storm key at the family's open chair
- **WHEN** its prompt shows, in Spanish or English
- **THEN** every word of it reads, that it ends the journey included

#### Scenario: Solo at the lagoon
- **GIVEN** one offline player at the coast cay's lagoon
- **WHEN** the prompt shows
- **THEN** it reads "[E] Beber agua salobre", not the key alone
