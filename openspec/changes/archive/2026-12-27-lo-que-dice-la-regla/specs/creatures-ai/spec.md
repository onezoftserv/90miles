## ADDED Requirements

### Requirement: A pack is called once
A land crab SHALL call its kind as its chase of a player begins, and not at each pinch, and at most the number its data gives; one that was called SHALL call nobody while it is after them. One that nobody called, and that comes to pinch as a place is free, begins a chase of its own and calls too. One that has given its pinches SHALL answer no call, and takes no place among those who do; struck by a player, it still calls its kind ("Struck"), though it wants no more of anybody itself. Solo: the same with one offline player.

#### Scenario: Solo, one pinch and the next
- **GIVEN** exactly 1 player, offline, beside a land crab with four more within its call
- **WHEN** it pinches them three times
- **THEN** its first pinch brings at most two, and its second and third bring nobody

#### Scenario: One that had enough
- **GIVEN** exactly 1 player, offline, and three crabs near the one that pinches, the two nearest with all their pinches given
- **WHEN** it calls
- **THEN** the third comes
