## ADDED Requirements

### Requirement: The loudhailer in other words
The coast guard SHALL have several ways to say each thing it calls out on an island: at least three for each cause of an alert, each level of the watch, giving up, landing, spotting a player and leaving, and as many for the jet ski and the launch that passes by. The first is the plain one. Each player's own game SHALL show the first way they have not read, in this run or an earlier one of their profile, and once all were read, the one read longest ago; two players side by side MAY read different ways of one call. A call to a player who is away from the island is not read and SHALL NOT count.

Every way SHALL name what it is about (the smoke, the swimmer, the search of the coast), be in Spanish and English and fit the call window's three rows. On duty they speak formal Spanish; the jet ski's crew talk Cuban. A boat that ends an alert with a player it caught in its dinghy or aboard SHALL call lines of its own for that, never one that says nobody was there. Words only: what the coast guard sees and does, and when it calls, stay the same, and nothing more is sent. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the first smoke and the second
- **GIVEN** a lone player on the first run of their profile, whose fire a boat sees twice
- **WHEN** it calls out each time
- **THEN** the first call is the plain one, and the second speaks of the smoke in other words

#### Scenario: Solo, the next run
- **GIVEN** that player on their next run
- **WHEN** a boat sees their smoke
- **THEN** it says it in a way they have not read yet

#### Scenario: Two players
- **GIVEN** a player with ten runs behind them and a friend on their first
- **WHEN** a boat calls out about the same smoke
- **THEN** both windows open at once over the boat, the friend's with the plain line

#### Scenario: A friend is taken
- **GIVEN** two players, one of them in the squad's dinghy when it rows back to its boat
- **WHEN** the boat goes on its way and calls out
- **THEN** the other player reads that somebody was arrested, and not that the sector is clear

#### Scenario: Nobody there to read it
- **GIVEN** a player who has left the island
- **WHEN** a boat calls out on it
- **THEN** they are shown nothing, and that way still waits for them

## MODIFIED Requirements

### Requirement: Telling the player the watch has tightened
The first time a boat is in sight at a higher level, its loudhailer SHALL call one of that level's lines (formal Spanish, an official notice): the plain one of `vigil_lines_es` or `vigil_lines_en`, or another way of `vigil_more_es` or `vigil_more_en` (The loudhailer in other words). Each says what the level brings: every line of the second level announces the search of the coast its sweep makes, and no line claims that every departure will be stopped. The horizon chip SHALL show one lit pip per level under it, as the landing warning's pips. Both read only synced state and never change the simulation.

#### Scenario: The line and the pips
- **GIVEN** a solo player and a boat out of sight when the vigilance reaches 1
- **WHEN** the boat comes into sight, and later is on the horizon at level 2
- **THEN** a level 1 line is shown once when it comes into sight, and the horizon chip shows two lit pips

#### Scenario: The second level says the search
- **GIVEN** the shipped patrol boat
- **WHEN** the lines of its second level are read
- **THEN** the plain one says "Se procederá a registrar la costa.", the others tell of that search too, and none speaks of departures
