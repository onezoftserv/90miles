## MODIFIED Requirements

### Requirement: Refused uses
Before sending, the HUD SHALL check the use against the state this peer sees, by the rules the host applies, and on failure show a reason for 2 s, and 0.05 s more for each glyph past 30, above the selected item's line and send nothing. Reasons: an empty slot, no use, down with somebody standing who could help, on a crossing, a target out of reach or not usable, a failed condition (naming the missing tool), and a light that would go nowhere (a flare that would fall in the water or be one too many, a lamp set down in the water). A slot dimmed because its light would go nowhere brightens as soon as the player stands or faces where it would. The host still decides and, where its state differs, refuses and changes nothing. Solo the same.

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

#### Scenario: Solo, a flare from the water to the sand
- **GIVEN** one offline player swimming, facing the open sea, with a flare and a chismosa in the bag, both slots dimmed
- **WHEN** they come ashore
- **THEN** neither slot is dimmed, though nothing in the bag or the meters changed
