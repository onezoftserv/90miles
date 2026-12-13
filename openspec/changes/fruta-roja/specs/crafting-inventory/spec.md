# Spec Delta

## MODIFIED Requirements

### Requirement: Identification
An unknown plant (an item with an identify group, which carries the unknown tag) SHALL show its run's look until its party identifies it. Identification is party-wide: once one player learns a plant, every player of the session knows it at once, and it stays known for the rest of the run and, through the profile, for every later run (endings-progression "Identified plants are kept"). Everything here works the same with exactly 1 player, offline.

#### Scenario: Manchineel
- **GIVEN** an unidentified "Fruta verde" that is manchineel, in the bag of a player who is not a Médico
- **WHEN** they eat it
- **THEN** the manchineel is identified for the party and the eater loses 50 health over 60 s

#### Scenario: Solo, one bite names it
- **GIVEN** one offline player holding an unidentified fruit whose look is "Fruta roja" and which is noni
- **WHEN** they eat it
- **THEN** noni is identified and a second noni in their bag shows "Noni" with its own icon

## ADDED Requirements

### Requirement: The run's looks
The host SHALL give every unknown plant a look at the start of each run: a look is an id, a name in Spanish and English and an icon, kept in a data table in looks of the plant's group (fruit, mushroom, herb). A plant with a fixed look always takes it (the manchineel is "Fruta verde"); every other plant of the group takes one of the group's remaining looks, drawn from the run seed with SHA-256 dice, never the engine's hash. No two plants of a group share a look in one run, and the same seed always draws the same looks.

#### Scenario: Same seed, same looks
- **WHEN** the looks are drawn twice from run seed 7
- **THEN** both draws give every plant the same look, and no two fruits share one

#### Scenario: The manchineel's look
- **WHEN** the looks are drawn from any seed
- **THEN** the manchineel's look is "Fruta verde" and no other plant's is

### Requirement: An unknown plant hides what it is
While its party does not know it, an unknown plant SHALL show only its look: the look's name and icon wherever a player sees the item (on the ground, in the bag, on its card, on the item line, flying into a player's hands, in a bundle's, locker's or pit's list). Its card SHALL show its name, weight, each use's verb with "¿?" for what it does, and the unknown note, and nothing else: no effect, capability, tool verb, fuel, keeping time, touch, recipe or note. Its use SHALL never be refused for changing nothing. A trader's list and a recipe still name it.

#### Scenario: A fruit at full meters
- **GIVEN** one player at full hunger, thirst and health holding an unidentified jagüey fig
- **WHEN** they use it
- **THEN** the use goes ahead and the jagüey is identified

#### Scenario: The card tells nothing
- **GIVEN** one player holding an unidentified manchineel
- **WHEN** its card is built
- **THEN** its title is "Fruta verde" and no row names health, thirst, poison or its notes

### Requirement: What names a plant
The host SHALL identify a plant for the party when: a player finishes a use of it; a player picks it up and one of its pick-up effects lands on them (its conditions hold); a player whose background carries the identify-plants perk, or is listed in the plant's `identified_on_sight_by`, has it in their bag, sees it on the ground within 3 tiles or in another player's bag within 2 tiles; a player stands within the reach of a companion who identifies plants and whose skill works now (the same sight, for every plant); a trader sells it; or an `IDENTIFY_ITEM` effect names it. The Médico carries the perk, and the ex-militar is listed on the wild tobacco. Every peer SHALL say each plant so named once, on the notice row ("Fruta roja: ¡era noni!"). A plant known from the profile at the start is not said.

#### Scenario: The guao names itself
- **GIVEN** one player with bare hands beside an unidentified guao on the ground
- **WHEN** they pick it up
- **THEN** it burns them and the guao is identified

#### Scenario: Solo Médico
- **GIVEN** one offline Médico
- **WHEN** an unidentified plant lies 2 tiles from them
- **THEN** it is identified within a second without being touched

#### Scenario: A trader names his goods
- **GIVEN** the beach mushroom unidentified
- **WHEN** a player buys one from Ramón
- **THEN** the beach mushroom is identified

### Requirement: Every peer knows what the party knows
The party's identified plants SHALL live on the host in one keeper of the session. Every peer SHALL draw the run's looks itself from the run seed. Every client receives the identified plants whenever they change, and a player who joins receives them on arrival; a client never changes them and ignores a message that is not the host's or that names an item that is not an unknown plant.

#### Scenario: A client sees what the host learned
- **GIVEN** a host and a client, a fruit unidentified
- **WHEN** the host's player eats one
- **THEN** the client's copy of that fruit shows its real name and icon

#### Scenario: A joiner learns on arrival
- **GIVEN** a run whose party has identified noni
- **WHEN** a second player joins
- **THEN** their copy shows the run's looks and noni known
