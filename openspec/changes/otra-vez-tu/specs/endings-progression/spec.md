## MODIFIED Requirements

### Requirement: NPC memory
Everybody a player can talk to on the way SHALL remember them (`remembers_across_runs`), except the drowned man, the smugglers and Teniente Delgado: they SHALL greet a player who met them in an earlier finished run with other lines than a stranger's, everyone but Rodríguez in at least two ways that take turns as "Nobody starts over" says. Ramón, Caridad, Fefa, Mirta, Tito, El Loco and Rodríguez SHALL have a further set from the fourth such run on. The profile SHALL count the runs in which its player met each of them, once a run; for Rodríguez, being questioned by him is meeting him. The counts SHALL reach the host with the player's keepsakes, checked there, and each player SHALL be greeted by their own past; Rodríguez opens so when anyone he holds is known to him. A greeting that answers this run or its place (a trip shared, the photo in hand, the hurricane, a colleague, the stolen dinghy, a second capture, the mangrove, the dark lighthouse, the freighter) SHALL come first. A known face's greeting SHALL still say what a player needs to know there, in every one of its ways, and none SHALL say where they met before, what was traded or how an earlier run ended. It changes words only: no price, favour or trust. In v3 the AI context of an important NPC SHALL include `returning: true` for such a player.

#### Scenario: Returning player
- **GIVEN** a 1-player offline profile whose last run talked to Ramón twice
- **WHEN** the next run's player first talks to him
- **THEN** he greets them as a face he knows, and the profile counted one run

#### Scenario: A party with one veteran
- **GIVEN** a client who has met Ramón in two runs and a host who never has
- **WHEN** each first talks to him
- **THEN** the client is greeted as a known face and the host as a stranger

#### Scenario: What happened this run
- **GIVEN** a player he has met in five runs, who left the sandbar in his boat this run
- **WHEN** they first talk to him on the reef
- **THEN** he speaks of the trip

#### Scenario: Caught in another run
- **GIVEN** a lone player Rodríguez questioned in an earlier run
- **WHEN** he first catches them in this one
- **THEN** he opens with the face he has on a planilla, in the singular

#### Scenario: A third and a fourth meeting
- **GIVEN** exactly one player offline who met Yoyo in each of three finished runs
- **WHEN** they first talk to him in the next one
- **THEN** he greets them with other words than in the run before, and still says that the tow costs three parts
