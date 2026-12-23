## MODIFIED Requirements

### Requirement: Felo, his sign and his things
Felo SHALL be drawn as the game's people are (`docs/ART_RULES.md`), from the parts there are and one head of his own, with a moustache that is nobody else's; the same clothes whatever he closed that morning, because the sign says it. He, his sign and the first six things SHALL look as `docs/v2/art/felo-y-el-tareco.md` shows. The fridge and the cake join them on the same sheet, one drawing for the fridge and four for the cake (three tiers, two, one and none), after those that are there, on the same point. The eight are own work, each at most 24 pixels wide and 32 tall (the backdrop 32 wide while it is open), standing on the cell they lie on, and told apart at a glance in daylight, at night and in fog. On the deck they SHALL not hide a rider's head, a leak's drops, the lashings' prompt or the stove, and a companion who sits by it is drawn in front of it; a leak's drops are drawn over whoever uses the thing as well. The backdrop SHALL be rolled up on the deck, and stand open there only for as long as the cutter's line about the yacht is up. The chair and the bike have a front part drawn over the legs of whoever uses them, so a standing figure reads as sitting; whoever uses the mattress lies on it with their eyes shut, under a blanket from the chin down, so that nobody takes them for a fallen one. The rope that ties a thing down is drawn over it, one drawing a thing, fitted to it. A thing that a swell or a squall takes, or that is thrown over, SHALL be seen in the water, cut at the waterline and falling astern until it is off the sea. The bust looks like nobody, the toilet's label and the fridge's door have no brand, the fridge's door hangs a hand open (the latch is broken) and it is smaller than the one that lies among the wrecks of a reef, whose door is wide open, and no letter is drawn that would need translating: the sign's words are read, not drawn. With exactly 1 player, offline, the same.

#### Scenario: Solo, on the beach
- **GIVEN** each of the eight things beside Felo on the crescent
- **WHEN** the screen is captured at 640×360 with the player 10 tiles away
- **THEN** each can be told from the other seven, and from every find and set piece of island 1

#### Scenario: Four aboard and everything on the raft
- **GIVEN** four riders, two companions, a raft with every fitting, and the barber's chair with a rider in it
- **WHEN** the screen is captured at 640×360
- **THEN** the four heads, the two companions, the lashings' prompt and the stove can all be seen

#### Scenario: Solo, a yacht for a moment
- **GIVEN** one offline rider with the backdrop aboard, never used
- **WHEN** the cutter says "¡Adelante, capitán! ¡Bonito yate!"
- **THEN** the backdrop, rolled up until then, stands open on the deck while that line is up, and is rolled up again after it

#### Scenario: Solo, seen in the sea
- **GIVEN** one offline rider spotted by the cutter, with the toilet aboard
- **WHEN** they throw it over
- **THEN** it is on the deck no more, and floats beside the raft on the cutter's side, falling astern
