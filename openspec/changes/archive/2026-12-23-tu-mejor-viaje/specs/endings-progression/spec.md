## MODIFIED Requirements

### Requirement: How far the run got
The run summary SHALL say, under its heading, the furthest mile from Cuba the run got to out of the journey's total, with one remark that weighs it, and draw it on a strip to scale with a flag at the furthest mile of the runs this install played before. The mile is that of the furthest island reached or, further out, of the crossing sailed, finished or not; a landing is the whole journey, and a detour off the journey adds none. The remark is the first that fits: landed (for a player who landed before and lived this one: the first time with people picked up on a cay, the shortest trip so far with the one before it, or else the shortest one to beat), stayed with the family, 20 miles or less from land, the first run, further than ever, the same as the best, 10 miles or less short of the best, and otherwise the best. A trip's length is the one the summary shows; only landings the player lived to see are compared, and a run cut short never is. A shortest trip SHALL sound as a further mile does. The profile SHALL keep the furthest mile, and the Recuerdos page SHALL show it. In co-op the mile is the party's and the best is each player's own. The same with exactly 1 player, offline.

#### Scenario: Solo, a first run
- **GIVEN** one offline player with a new profile who reached island 3 (mile 20)
- **WHEN** they die there and the summary shows
- **THEN** it reads "Milla 20 de 90. Primera marca: ya hay a quién ganarle."

#### Scenario: Solo, further than ever
- **GIVEN** one offline player whose best run got to mile 35
- **WHEN** a run ends at mile 52
- **THEN** the summary reads "Milla 52 de 90. ¡Más lejos que nunca! Antes: 35.", the flag moves to mile 52, and the profile keeps 52

#### Scenario: Solo, a death at sea
- **GIVEN** one offline player halfway through the crossing that leaves island 1
- **WHEN** they drown
- **THEN** the run's mile is halfway between those of islands 1 and 2, while "Islas" still reads 1

#### Scenario: Near land
- **GIVEN** a run that ends at mile 84
- **WHEN** the summary shows
- **THEN** it reads "Milla 84 de 90. ¡A 6 millas de la Yuma!"

#### Scenario: Two players, one dead before the landing
- **GIVEN** a party of two whose first player died on island 5 and whose second lands
- **WHEN** the dead player's summary shows
- **THEN** it reads "Milla 90 de 90. Tu gente llegó. Que te guarden café."

#### Scenario: A profile from before the miles were kept
- **GIVEN** a profile whose furthest island is 4 and that never landed
- **WHEN** it is read
- **THEN** its furthest mile is island 4's, so an equal run is no record

#### Scenario: Solo, a shorter trip
- **GIVEN** one offline player whose shortest landing took 32:40
- **WHEN** they land in 30:08 with nobody new
- **THEN** the summary reads "Milla 90 de 90. ¡Tu viaje más rápido! Antes: 32:40."

#### Scenario: Solo, people first
- **GIVEN** one offline player who has landed twice, never with anybody from the cays
- **WHEN** they land with Papo, in more or less time than before
- **THEN** the summary reads "Milla 90 de 90. ¡Primera vez con gente de los cayos!"

#### Scenario: Solo, a longer one
- **GIVEN** one offline player whose shortest landing took 27:11, who has landed with people
- **WHEN** they land in 35:55
- **THEN** the summary reads "Milla 90 de 90. Tu viaje más rápido: 27:11."

