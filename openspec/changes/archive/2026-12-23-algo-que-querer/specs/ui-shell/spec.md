## MODIFIED Requirements

### Requirement: The libreta says what can be won in this run
From the second run of an install on, the libreta page SHALL have a block headed "Lo que hay pa' ganar" ("What there is to win") after what people asked for, ashore and at sea. It holds the thing to try next that the title named, without "Pa' la próxima", with how far the record is counting what this run has done so far (crossings by route, getting up, the coast guard's capture, islands reached and creatures killed). A thing this run cannot give, because it asks to land with another oficio, SHALL give its place to the next one. Nothing else is left out: the heading and the lines SHALL be true of a goal that only a later run can give, as landing alone is for a party. A closed keepsake whose record the run has completed, or that a favour done in it opens, reads "Ya está: al acabar el viaje, <nombre> entra en tus recuerdos." ("Done: <name> joins your keepsakes when the run ends."), and the next thing to try comes under it. The page still changes nothing: the profile hears of it when the run ends. In co-op each peer reads its own profile's.

#### Scenario: Solo, the knot is one crossing away
- **GIVEN** exactly one player, offline, with two raft crossings on record and the knot closed
- **WHEN** they open the libreta during a run
- **THEN** the block names the Nudo del pescador, what it asks for and "(2 de 3)"

#### Scenario: Done in this run
- **GIVEN** that player, who has just finished a third raft crossing
- **WHEN** they open the libreta
- **THEN** the block says the knot joins their keepsakes when the run ends, and names something else to try

#### Scenario: Ramón has his photo
- **GIVEN** exactly one player, offline, who has given Ramón his son's photo in this run, with one raft crossing on record
- **WHEN** they open the libreta
- **THEN** the block says the knot joins their keepsakes when the run ends, and names something else to try

#### Scenario: Another oficio
- **GIVEN** a pescador whose title named the Casete de son, which asks to land as a músico
- **WHEN** they open the libreta
- **THEN** the block names something this run can still give

#### Scenario: A first run
- **GIVEN** a player who has never finished a run
- **WHEN** they open the libreta
- **THEN** there is no such block

#### Scenario: A goal for another day
- **GIVEN** exactly one player, offline, on the fourth island, whose turn is on another way off the sandbar
- **WHEN** they open the libreta
- **THEN** the block is headed "Lo que hay pa' ganar" and names it, as the title did
