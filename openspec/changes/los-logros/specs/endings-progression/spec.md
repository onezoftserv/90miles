## MODIFIED Requirements

### Requirement: What a run leaves counted
At a run's end, however it ends, each install SHALL add to its profile's lifetime counts, once a run each: a landing its own player lived through (`landed_alive`); such a landing with nobody of the party ever taken by the coast guard, freed later or not (`landed_free`); such a landing with no animal killed by the party, nor caught for its meat by hand, in a trap or by kicking in its nest (`landed_clean`; a fish on a line is no such animal); each finished favour (`favour_<quest>`); each feat (`feat_<feat>`), one that drives a creature off only when the party did not kill it later; each choice taken in a set piece (`scene_<piece>_<choice>`); a dominoes night played until dawn (`scene_dominoes_night`); and the neighbour at sea that the run met, answered or let by (`neighbour_<id>`). The counts SHALL be read from the run's flags and the party's kills, so a player who joined later or came back counts the same. Being caught and hunting SHALL stay done when a run kept for another day begins its island again. A name, once released, SHALL NOT change its meaning. The logros SHALL read these counts and say how far each is (`logros`, "What each logro asks"); nothing else on screen names them.

#### Scenario: A quiet landing, alone
- **GIVEN** exactly one player offline who was never caught and killed nothing
- **WHEN** the run lands
- **THEN** the profile counts one landing alive, one free and one clean

#### Scenario: Caught once
- **GIVEN** exactly one player offline, taken by a soldier on island 2
- **WHEN** the run lands
- **THEN** the landing counts as alive and not as free

#### Scenario: A teammate freed in time
- **GIVEN** a party of two, one taken by a soldier and freed by the other
- **WHEN** the run lands
- **THEN** neither player's landing counts as free

#### Scenario: Rammed at sea with a teammate ashore
- **GIVEN** a party of two, one rammed by the cutter and taken while the other is still on the island
- **WHEN** the run lands with both
- **THEN** neither player's landing counts as free

#### Scenario: Meat with no blow
- **GIVEN** exactly one player offline who caught a hutía by hand and struck nothing
- **WHEN** the run lands
- **THEN** the landing counts as alive and not as clean

#### Scenario: Left for later
- **GIVEN** exactly one player offline who was caught and let go, then left the run for later and went on with it
- **WHEN** the run lands
- **THEN** the landing does not count as free

#### Scenario: Driven off, then killed
- **GIVEN** a party that drove El Tigre off and killed it later in the same run
- **WHEN** the run ends
- **THEN** the killing is counted and the driving off is not

#### Scenario: A client who joined later
- **GIVEN** a client who joined after the party was caught and drove El Viejo off
- **WHEN** the run lands
- **THEN** the client's profile counts the same feat as the host's, and no free landing

#### Scenario: Solo, the ice seller let by
- **GIVEN** exactly one player offline, beside whom the man with the ice came up and went by with no answer
- **WHEN** the run ends, landed or not
- **THEN** the profile counts one `neighbour_hielo`

#### Scenario: Solo, a count on the page
- **GIVEN** exactly one player offline with one free landing
- **WHEN** they focus "Ni el polvo me vieron" in Recuerdos
- **THEN** it reads "Vas por 1 de 3."
