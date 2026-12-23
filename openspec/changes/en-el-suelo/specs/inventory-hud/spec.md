## MODIFIED Requirements

### Requirement: Which use the button picks
The use button SHALL send the item's first use, on the player themself, with three exceptions read from the item's data: during a solo last stand, or downed with nobody left standing (survival-meters "Nobody left standing"), it sends the item's first use that revives; in co-op, when a teammate who is downed and not dead is within 1 tile and the item has a use that revives others, it sends that use on the nearest such teammate, and the selected item's line adds their name ("[F] Beber: Papo"); and when a condition of the first use does not hold (no blade for a coconut), it sends the item's first later use on oneself that would go through now (the coconut cracked on a rock), with that use's own hold time and effect line. When no later use would go through, the first use stays the plan, so the refusal still names what is missing. When the use it needs does not exist the item counts as having no use. When a player comes to lie on the ground with nobody who could help, on land, the strip SHALL select once the first slot whose item would stand them up now, unless the selected one would.

#### Scenario: Solo last stand
- **GIVEN** a solo player in a last stand holding a rain cup, selected
- **WHEN** they hold F for 1 s
- **THEN** they stand at 30 health and the cup is gone

#### Scenario: Reviving a teammate
- **GIVEN** a co-op player holding a rain cup, selected, 0.5 tiles from a downed teammate
- **WHEN** they hold F for 1 s
- **THEN** the teammate stands at 30 health with thirst 25 higher and the cup is gone; with no downed teammate in reach the player drinks it instead

#### Scenario: Solo coconut with no knife
- **GIVEN** a solo player at thirst 40 holding a coconut and no blade, the coconut selected
- **WHEN** the plan is read
- **THEN** it is the coconut's third use (crack it, 6 s) on the player themself, and not refused

#### Scenario: Solo coconut with no knife and no thirst
- **GIVEN** a solo player at thirst 100 holding a coconut and no blade, the coconut selected
- **WHEN** the plan is read
- **THEN** it is the coconut's first use, refused for the missing blade

#### Scenario: A dead teammate is skipped
- **GIVEN** a co-op player holding a rain cup, selected, 0.5 tiles from a dead teammate and 3 tiles from anyone downed
- **WHEN** they hold F for 1 s
- **THEN** they drink it themself

#### Scenario: The hand goes to the cup
- **GIVEN** a solo player, offline, with driftwood selected and a rain cup in the third slot
- **WHEN** their last stand begins
- **THEN** the third slot is selected, so the use button stands them up; if they pick another slot after that, it stays picked

#### Scenario: A friend stands, the hand stays
- **GIVEN** a downed co-op player with a rain cup and a teammate standing
- **THEN** the selected slot does not change and their own cup is refused

### Requirement: Refused uses
Before sending, the HUD SHALL check the use against the state this peer sees, by the rules the host applies, and on failure show a reason for 2 s, and 0.05 s more for each glyph past 30, above the selected item's line and send nothing. Reasons: an empty slot, no use, down with somebody standing who could help, on a crossing, a target out of reach or not usable, and a failed condition (naming the missing tool). The host still decides and, where its state differs, refuses and changes nothing. Solo the same.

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
