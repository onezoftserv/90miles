## MODIFIED Requirements

### Requirement: Felo, his sign and his things
Felo SHALL be drawn as the game's people are (`docs/ART_RULES.md`), from the parts there are and one head of his own, with a moustache that is nobody else's; the same clothes whatever he closed that morning, because the sign says it. The eight things SHALL be frames of one sheet, own work, one each and the cake four (three tiers, two, one and none), each at most 24 pixels wide and 32 tall (the backdrop 32 wide on the beach and rolled to 24 on the deck), standing on the cell they lie on, and told apart at a glance in daylight, at night and in fog. On the deck they SHALL not hide a rider's head, a leak's drops, the lashings' prompt or the stove, and a companion who sits by it is drawn in front of it. The chair and the bike have a front part drawn over the legs of whoever uses them, so a standing figure reads as sitting; whoever uses the mattress is drawn as one who rests ashore. The one rope that ties a thing down is drawn over it. The bust looks like nobody, the toilet's label and the fridge's door have no brand, the fridge's door hangs a hand open (the latch is broken) and it is smaller than the one that lies among the wrecks of a reef, whose door is wide open, and no letter is drawn that would need translating: the sign's words are read, not drawn. With exactly 1 player, offline, the same.

#### Scenario: Solo, on the beach
- **GIVEN** each of the eight things beside Felo on the crescent
- **WHEN** the screen is captured at 640×360 with the player 10 tiles away
- **THEN** each can be told from the other seven, and from every find and set piece of island 1

#### Scenario: Four aboard and everything on the raft
- **GIVEN** four riders, two companions, a raft with every fitting, and the barber's chair with a rider in it
- **WHEN** the screen is captured at 640×360
- **THEN** the four heads, the two companions, the lashings' prompt and the stove can all be seen
