# Spec Delta

## ADDED Requirements

### Requirement: Practice in a run
Each player SHALL have a level in Pesca, Construcción, Medicina and Navegación that grows with use during one run. Levels follow an XP table in `practica_tuning.tres` (10, 30, 60, 100, 150 XP for levels 1 to 5). A skill of the player's background SHALL start at level 1 and stop at 5; any other SHALL start at 0 and stop at 3, and XP SHALL NOT pass the cap's XP. Nothing is kept between runs. Solo: the same for one offline player.

#### Scenario: A Mecánico and his cap
- **GIVEN** a player whose background is Mecánico at the start of a run
- **WHEN** their levels are read, and again after far more building and fishing practice than the table holds
- **THEN** Construcción is 1 and Pesca 0 at the start, and Construcción 5 and Pesca 3 at the end

#### Scenario: No background
- **GIVEN** a body with no background set
- **WHEN** its levels are read
- **THEN** all four are 0 and each stops at 3

### Requirement: Practice events
The host SHALL add XP where the action completes, to the player who completed it. Construcción: a bench or ground craft 3, a vessel built 10, a mend or fitting 5. Pesca: a cast that brings fish up 4, a fish landed on the stern line 6, la nasa's catch collected 6, a lobster harvested from its trap 3. Medicina: a medicine used 5, standing somebody up 15. Navegación: a crossing finished alive 8, plus 3 per whole minute. Solo: the same.

#### Scenario: Solo, bench crafts earn a level
- **GIVEN** one offline Pescador in a run at the workbench with Construcción 0
- **WHEN** they finish 4 bench crafts
- **THEN** Construcción is 1 after the fourth and not before

#### Scenario: Unfinished work teaches nothing
- **GIVEN** a player half way through a bench craft
- **WHEN** they walk away
- **THEN** their Construcción XP is unchanged

#### Scenario: Solo, a crossing
- **GIVEN** one offline player on a raft crossing 65 s long
- **WHEN** it ends with them alive
- **THEN** they have 11 Navegación XP and Navegación 1; a rider who is dead at the end has none

#### Scenario: A lobster off the sand
- **GIVEN** a lobster lying loose and another still in its trap
- **WHEN** a player takes each
- **THEN** only the one harvested from the trap gives Pesca XP

### Requirement: What a level gives
Each level SHALL give a modest, data-set share: Construcción 7% faster bench, build and mend work, multiplied with the recipe's background multiplier and the oficio's work factor (a Mecánico: 2.14 times at level 1, 2.70 at level 5); Pesca 8% shorter net cast and 8% better odds for bait that player puts in la nasa; Medicina 8% more health from an item tagged medicine; Navegación divides the energy lost when thrown into the water on a crossing by 1 + 8%. Solo: the same.

#### Scenario: Solo, the next craft is shorter
- **GIVEN** one offline player who has just reached Construcción 1
- **WHEN** they start a 10 s bench recipe
- **THEN** it takes 10 / 1.07 s

#### Scenario: Medicine in practised hands
- **GIVEN** a player with Medicina 1 at 50 health
- **WHEN** they use aloe, which gives 5 health
- **THEN** their health is 55.4 and the item's file is unchanged

#### Scenario: A fall at sea
- **GIVEN** a rider with Navegación 1 and 100 energy
- **WHEN** they are thrown into the water
- **THEN** they lose 10 / 1.08 energy

### Requirement: Practice is the host's
XP and levels SHALL live on the host. The host SHALL send each player's XP to every other peer when it changes and to a peer that joins, so every peer holds the same levels. No message SHALL let a client report XP: practice asked of a client's copy changes nothing. A peer SHALL drop a state that is malformed or holds XP no table allows. Solo: one offline peer is the host and nothing is sent.

#### Scenario: A client hears the levels
- **GIVEN** a host who is a Mecánico and a client who is a Médico
- **WHEN** the host's player finishes enough crafts for Construcción 2
- **THEN** the client's copy of the host's player reads Construcción 2 and its own Medicina 1

#### Scenario: A client cannot grant itself XP
- **GIVEN** a client in a run
- **WHEN** its own copy is asked to practise
- **THEN** nothing changes on the client or on the host

#### Scenario: A late joiner
- **GIVEN** a run under way where the host's player has Medicina 1
- **WHEN** a third player joins
- **THEN** the joiner holds the same XP for both players as the host

### Requirement: Practice feedback
The player who gains a level SHALL read one line on the HUD's notice row for 4 s, on their own peer only: "Le vas cogiendo la vuelta: <skill> <level>", or at their last level "Ya eres un bárbaro: <skill> <level>", with the skill in standard menu Spanish. A starting level and the state a joiner receives show no line. The run menu SHALL show one row with the local player's four levels, at most 240 px wide. Solo: the same.

#### Scenario: Solo, the line and the row
- **GIVEN** one offline Pescador who reaches Construcción 1
- **WHEN** the HUD is read and the run menu opened
- **THEN** the notice row reads "Le vas cogiendo la vuelta: Construcción 1" and the menu's row "Pes 1 · Con 1 · Med 0 · Nav 0"

#### Scenario: Somebody else's level
- **GIVEN** a host and a client
- **WHEN** the host's player gains a level
- **THEN** the client's notice row shows no line for it
