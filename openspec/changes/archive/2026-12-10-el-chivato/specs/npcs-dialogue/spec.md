# Spec Delta

## ADDED Requirements

### Requirement: The informer
A standing NPC with an informer file SHALL watch the island he stands on. On the host, a living player he can see (not hidden, not submerged) within his reach (the file's day reach, or its shorter night reach from dusk to dawn) is noticed, and so is a player who talks to him. Being noticed starts one grace clock for the party. As the grace runs out he SHALL call his warnings, shown over him on every peer. A party he never notices owes him nothing. His lines are handwritten in Spanish and English and he speaks formally. He cannot be harmed. One offline player can pay him, avoid him or let him inform; no rule needs a teammate.

#### Scenario: Solo goes round him unseen
- **GIVEN** one offline player on Eusebio's island who never comes within 6 tiles of him by day
- **WHEN** 200 s pass
- **THEN** he is idle, has called nothing and no patrol was brought

#### Scenario: Seen, the grace runs
- **GIVEN** one offline player who walks within his reach in plain sight
- **WHEN** 89 s pass
- **THEN** he has called two warnings and has not informed; one second later he has

### Requirement: The daily tribute
A player who has met the informer and holds out an item of value SHALL pay him with the hold: the host takes the number of units of that one item that cover the file's tribute value, rounded up. The prompt offers this only while a tribute is owed and the hand can pay. Once paid he SHALL be silent until the day changes, when a new tribute is owed if he notices the party again. A tribute paid after he informed SHALL stop his signals. In co-op one payment by any player covers the party.

#### Scenario: Solo pays for the day
- **GIVEN** one offline player who has heard his demand and holds 2 coconuts (worth 2 each; the tribute is 3)
- **WHEN** they hold interact on him
- **THEN** both coconuts are gone, he is paid, and 200 more seconds that day bring no warning

#### Scenario: A new day
- **GIVEN** a paid informer
- **WHEN** the day changes and he notices the player again
- **THEN** the grace starts again

#### Scenario: Nothing of worth in hand
- **GIVEN** a player whose hand is empty
- **WHEN** they hold interact on him
- **THEN** he talks, nothing is taken and the tribute is still owed
