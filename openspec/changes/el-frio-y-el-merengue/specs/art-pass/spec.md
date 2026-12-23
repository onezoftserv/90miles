## MODIFIED Requirements

### Requirement: Felo, his sign and his things
Felo SHALL be drawn as the game's people are (`docs/ART_RULES.md`), from the parts there are and one head of his own, with a moustache that is nobody else's; the same clothes whatever he closed that morning, because the sign says it. He, his sign and the first six things SHALL look as `docs/v2/art/felo-y-el-tareco.md` shows. The fridge and the cake SHALL look as `docs/v2/art/el-frio-y-el-merengue.md` shows; they join the six on the same sheets, after those that are there, on the same point: two drawings for the fridge (empty, with one striped sock in it, and full of rain) and four for the cake (three tiers, two, one and none), a plastic couple on top of all four. The eight are own work, each at most 24 pixels wide and 32 tall (the backdrop 32 wide while it is open), standing on the cell they lie on, and told apart at a glance in daylight, at night and in fog. Where one lies ashore no bush and no low plant SHALL show under it or behind it. On the deck they SHALL not hide a rider's head, a leak's drops, the lashings' prompt or the stove, and a companion who sits by it is drawn in front of it; a leak's drops are drawn over whoever uses the thing as well. The backdrop SHALL be rolled up on the deck, and stand open there only for as long as the cutter's line about the yacht is up. The chair and the bike have a front part drawn over the legs of whoever uses them, so a standing figure reads as sitting; whoever uses the mattress lies on it with their eyes shut, under a blanket from the chin down, so that nobody takes them for a fallen one. The rope that ties a thing down is drawn over it, one drawing a thing, fitted to it. A thing that a swell or a squall takes, or that is thrown over, SHALL be seen in the water, cut at the waterline and falling astern until it is off the sea. The bust looks like nobody, the toilet's label and the fridge's door have no brand, the fridge's door hangs a hand open (the latch is broken) and it is smaller than the one that lies among the wrecks of a reef, whose door is wide open, and no letter is drawn that would need translating: the sign's words are read, not drawn. A fridge that a squall has filled SHALL be seen full from that moment to the end of that crossing, and empty anywhere else. At sea the gulls that are only drawn SHALL sit on the cake, each on its own place for the tiers it has, over the cake and under the drops of a leak; while the galleguito rides, the third place is his and that gull stays in the air. When the galleguito spends its bite on the cake, its picture SHALL be seen to go there, peck and come back to the head it sits on, and the words come after that and leave the gull in view. With exactly 1 player, offline, the same.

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

#### Scenario: Solo, a full fridge
- **GIVEN** one offline rider with the fridge aboard and tied down
- **WHEN** a squall hits, and later they land
- **THEN** from the hit on there is water in the gap of its door, up to the upper shelf, with the sock afloat, and on the beach it is as it was beside Felo

#### Scenario: Solo, two tiers and three gulls
- **GIVEN** one offline rider by day with the cake aboard, and the three drawn gulls on it
- **WHEN** a squall takes the first tier
- **THEN** the couple stands on the second tier, and the gulls that come back sit on the places of a cake of two tiers, none of them on the air

#### Scenario: Solo, the bite is seen
- **GIVEN** one offline rider with the galleguito on their head and a cake with two tiers aboard
- **WHEN** its theft roll comes up
- **THEN** the gull is seen at the cake for a moment, pecks twice, looks out of the screen and is on the head again, and then the words hang over the gull and cover none of it
