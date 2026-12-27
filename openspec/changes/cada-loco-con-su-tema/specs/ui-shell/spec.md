## ADDED Requirements

### Requirement: Room for none of it is said in words
Where a line says how much of a gain would be useful ("Sed +15 (cabían 6)"), a gain of which nothing would SHALL say so in words, "(no cabe)" in Spanish and "(no room)" in English, and never with a zero; of a raft with nothing to mend, "(ya entera)" and "(already whole)". A gain for the players nearby is measured by whoever near has the most room for it. The same with exactly 1 player, offline.

#### Scenario: Solo, a Médico's first aloe
- **GIVEN** exactly one player, offline, with every meter full and an aloe in the hand
- **WHEN** the row above the strip is drawn
- **THEN** it ends in "Salud +5 (no cabe)", and in English in "Health +5 (no room)"

#### Scenario: Solo, a mend for a whole raft
- **GIVEN** exactly one player, offline, whose raft has every point it can have
- **WHEN** the bench says what a mend brings
- **THEN** it reads "Balsa +35 (ya entera)"

#### Scenario: Maracas beside a low friend
- **GIVEN** a player with full Ánimo who holds the maracas, and a friend beside them with 40
- **WHEN** the row above the strip is drawn
- **THEN** it says the gain and nothing of room

### Requirement: Slogans for a whole run
A background with a voice of its own SHALL have, for each step of thirst, hunger, heat and energy, five lines or more, and for each step of Ánimo and Salud four or more, for a run says each several times and it has no common line to fall back on.

#### Scenario: El Recomendado's thirst
- **GIVEN** El Recomendado's slogans
- **WHEN** those of `thirst_50` are counted
- **THEN** there are five or more, all of them formal, none twice

### Requirement: The hurricane's warning with no raft
With no raft on the beach the hurricane's warning SHALL send the player to a roof and SHALL NOT ask them to tie one. The same with exactly 1 player, offline.

#### Scenario: Solo, a storm cay reached without a raft
- **GIVEN** exactly one player, offline, on the storm cay with no raft on its beach
- **WHEN** the hurricane is warned
- **THEN** what they say names the hurricane and a roof, and orders no raft tied

### Requirement: Nobody thinks of a fire in the rain
The lesson that a fire keeps a person company SHALL wait while the weather puts fires out, and be said once it has cleared, if it is still due. The same with exactly 1 player, offline.

#### Scenario: Solo, a squall at night
- **GIVEN** exactly one player, offline, alone at night in a squall, with the lesson still to be told
- **WHEN** it would be due
- **THEN** nothing is said of a fire until the squall has passed, and then it is

### Requirement: A mend takes the landing's news off the row
Once the raft has more points than it landed with, what the landing cost it SHALL leave the notice row, on show or waiting to be read whole. The next landing is told of like the first.

#### Scenario: Solo, mended with the line half read
- **GIVEN** exactly one player, offline, who reads what the landing cost the raft and mends it at once, so that the mend's own line goes over it
- **WHEN** the mend's line ends
- **THEN** what the landing cost does not come back
