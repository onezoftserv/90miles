## ADDED Requirements

### Requirement: Work without a ring says to hold
A tap on work that lasts while the button is held and shows no ring (a paddle, a rope, a brace, a drag) SHALL say to hold the button, also to a player who has filled a ring before. In the one-press mode it says nothing, since a press is enough.

#### Scenario: Solo, a tap on the paddle
- **GIVEN** one offline player at a paddle
- **WHEN** they tap the button
- **THEN** the notice says "Mantén [E] apretá."

### Requirement: The landing says what it took
When the raft lands with fewer points than it had at sea, the notice row SHALL say once how many and that it can be mended, as soon as the row is free.

#### Scenario: Solo, a hard landing
- **GIVEN** one offline player whose raft had 52 points at sea
- **WHEN** it lands with 22
- **THEN** the notice says the landing took 30

### Requirement: Rest at sea says why not
The rest key on a crossing SHALL say that nobody sleeps at sea, not that it is not the hour.

#### Scenario: Solo, the rest key on the raft
- **GIVEN** one offline player on a crossing
- **WHEN** they press the rest key
- **THEN** the notice reads "En el mar no se duerme: aguanta hasta tierra."

### Requirement: Pages wait for trouble to pass
No page of the libreta SHALL show while the viewer lies on the ground or swims on a crossing. The page on show steps aside with the time it has left and comes back after.

#### Scenario: Solo, falling with a page open
- **GIVEN** one offline player reading a page
- **WHEN** they fall to the ground and drink something in time
- **THEN** the page was away meanwhile and comes back with its time

### Requirement: The raft's list stays where it opened
The list of the raft's jobs SHALL stay open from every spot along the raft where its press is answered, and SHALL shut when the player walks off.

#### Scenario: Solo, at the raft's far end
- **GIVEN** one offline player at the end of the raft away from its jobs' own point
- **WHEN** they press to put something on it
- **THEN** the list opens and stays
