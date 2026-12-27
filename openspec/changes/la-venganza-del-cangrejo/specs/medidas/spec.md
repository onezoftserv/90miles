## ADDED Requirements

### Requirement: La venganza del cangrejo
With La venganza del cangrejo every island a nest can be dug on SHALL have one, the first island included, and a raid each night of the party's stay that is not bought off ("La cuota"). It is the exception to "Night raid" and to "Landing grace" (`creatures-ai`) in four numbers: the first island with a raid is 1 and not 2; the wave is 4 for each player on islands 1 and 2, and after them 5 plus the stage for each, not 2 and 3; and the warning does not start sooner than 45 s after the landing, not 150. It is also the exception to the line of "The raid is announced", for the warning has its own. While it is announced the wave SHALL stand in a line that begins beside the nest, one behind the other on open ground, and never on the tile from which one pays, which stays free. The discount for standing together, the growth of the nest, the cap of 24, the length of the warning and of the raid, what a crab bites, takes and will not go near are as they are. An island that has a nest without the medida SHALL have it in the same place. Off-graph islands have neither, as today.

It goes with every other medida. With exactly 1 player, offline, the waves are 4, 4, 6, 7, 8 and 9 on islands 1 to 6.

#### Scenario: Solo, the first night
- **GIVEN** one offline player on island 1 with La venganza del cangrejo, who has left nothing at the nest
- **WHEN** night falls and its wait has passed
- **THEN** the row says "¡Ahí vienen los cangrejos, y con la queja firmada! Con 3 cosas de comer, viran.", 4 raid crabs stand at the nest for 24 s, and then they come

#### Scenario: Solo, in the shallows
- **GIVEN** the same player with 3 coconuts, standing in the shallows from the warning on
- **WHEN** the raid is over
- **THEN** they have the health and the coconuts they had

#### Scenario: Solo, with the raft half built
- **GIVEN** one offline player on island 1 with parts already laid at the raft's site, who paid nothing
- **WHEN** the wave comes and they go on working from the shallows beside the site
- **THEN** nothing bites them, nothing that was laid is lost, and the raft can be finished

#### Scenario: Solo, landing by night
- **GIVEN** one offline player with the medida who lands on island 3 by night
- **WHEN** 44 s pass
- **THEN** no warning has started, and it starts within the 17 s after, if the night has that much left

#### Scenario: Solo, still on their feet on the last island
- **GIVEN** one offline player at full health on island 6 with the medida and no food, standing on dry sand
- **WHEN** the whole raid passes and they never move
- **THEN** 9 crabs have bitten twice at most and they are alive, with 46 of health or more (the 58 of "Raid crab" is for the waves of a run without the medida)

#### Scenario: Four players
- **GIVEN** four players on island 1 with the medida, together
- **WHEN** the warning starts
- **THEN** 12 raid crabs stand at the nest, three for each

### Requirement: La cuota
With this medida a player with food in hand SHALL be able to leave it at the nest, one piece a press, within 1.5 tiles, from dawn until a raid's warning starts. Two pieces for each player alive on the island and one more for each night the nest has grown SHALL pay it: from then until that night is over no wave comes out of it, however many land or die meanwhile. The land crabs that walk the beach by night come from elsewhere and are as they are, so what is said of a paid night speaks of the nest. Anything one can eat counts as one piece, raw, cooked or gone bad; the smallest food (sea grapes, ripe or green, and hicacos; data) goes by threes, three in one press for one piece, and with fewer in hand the press is refused. A plant that the party has not named yet (tag `UNKNOWN`) SHALL be refused, for some lie on every island and nobody would eat them. The sleeping bait does what it always did and counts for nothing.

The pieces may come from anybody and stay counted until the night ends. A dead friend who walks as a crab can lay what they carry at the nest, one piece a press as anybody's (small food by threes, and fewer are refused), and the row names them: it is the exception to "Back as a crab" (`coop-networking`), by which nothing in the world reacts to one. What is owed SHALL be looked at again whenever somebody lands, dies or leaves the island, and as the warning starts: if the pieces left are enough, it is paid at that moment, with the row of the last piece. A friend whose line has dropped counts until they are taken off the run.

While the wave stands at the nest he SHALL still take what is missing, for one piece more; the last one sends the wave back into the hole before it has gone anywhere. Once it has left there is nothing to pay.

It is the exception to "Crab nest" (`creatures-ai`), where a quiet nest can always be kicked in: from the first piece left until the night is over it SHALL not be, and one that was kicked in SHALL take nothing until then. Each refusal says why and costs nothing, and when somebody kicks in a nest that has nothing, everybody else on the island SHALL read who. A night that ends grows the nest as ever, paid or not. A run put down and gone on with SHALL have the nest as it was, for one player and for a party: the nights it has grown, the pieces left, paid or kicked in, and whether that night's raid has already come. With exactly 1 player, offline, it is two pieces.

#### Scenario: Solo, a quiet night
- **GIVEN** one offline player on island 1 with two coconuts, by day
- **WHEN** they leave both at the nest and stay the night on the sand
- **THEN** the row said "Cuota completa. Con ese coco tienen pa' to'a la noche, y sin machete.", no raid crab comes out, and the next evening it is three pieces

#### Scenario: Solo, small change
- **GIVEN** one offline player with seven sea grapes in hand
- **WHEN** they press twice, and a third time
- **THEN** six are gone and the nest is paid; before that, with two in hand, the press is refused with "Eso es menudo: van tres por una. El cangrejo cobra en billete grande."

#### Scenario: Solo, a plant without a name
- **GIVEN** one offline player with a fruit in hand that nobody aboard has named
- **WHEN** they press at the nest
- **THEN** it is refused with "Eso no sabes ni cómo se llama. El cangrejo no lo firma.", and they keep it

#### Scenario: Solo, one short
- **GIVEN** one offline player who left one piece and has no more
- **WHEN** night falls
- **THEN** the wave comes as if they had left nothing

#### Scenario: Solo, with the wave in line
- **GIVEN** one offline player with three pieces of food beside the nest as the warning starts
- **WHEN** they leave the three
- **THEN** the crabs go back into the hole, the warning's line goes from the row, and there is no raid that night

#### Scenario: Solo, first the kick
- **GIVEN** one offline player who kicked the nest in at noon
- **WHEN** they come back with food in hand
- **THEN** it is refused with "Le tumbaste la oficina. Hoy no atienden.", they keep the food, and that night the wave comes

#### Scenario: Solo, put down halfway
- **GIVEN** one offline player who left one of two pieces and put the run down
- **WHEN** they go on with it
- **THEN** the prompt says "Dejar la cuota (1 de 2)"

#### Scenario: Solo, a day without the medida
- **GIVEN** one offline player in a run with no medida, with a coconut in hand beside a nest
- **WHEN** the prompt is read
- **THEN** it offers what it always did, and nothing about a ration

#### Scenario: Fewer to pay for
- **GIVEN** three players on island 3 on its first night, with four pieces left of the six it takes
- **WHEN** one of them dies
- **THEN** the nest is paid at that moment, for two are alive, and it stays paid when a friend joins

#### Scenario: Whoever comes in halfway
- **GIVEN** a host alone on island 1 whose nest has one of its two pieces
- **WHEN** a guest joins and stands at it with food in hand
- **THEN** both players' prompts say "Dejar la cuota (1 de 4)"

### Requirement: The ration is asked for
The prompt at the nest SHALL say, on every screen, how many pieces have been handed in and how many the nest takes in all; the row SHALL say the same at each piece and, at the last one, that nobody comes out that night; the first piece of small food in the run, when it is not the last, SHALL say in its place that small food goes three for one. The nest SHALL show it as well, on every screen and from the moment it owes: one plate on the ground for each piece it takes, empty until it is handed in, where whoever stands paying does not cover them, and none once it is paid or kicked in. The first time in a run that a player comes within 7 tiles of the nest by day they SHALL say its line, once, on their own screen: it is a line of its own and not the album's.

At dusk, to whoever is on an island with a nest that has not been paid nor kicked in, the row SHALL say it once: the first time in the run with how much is missing and which way the nest lies. Whoever lands after dusk has begun and before the warning, with the nest neither paid nor kicked in, SHALL be told as they step ashore, with how much and which way, in a row of its own. The first warning of the run SHALL say that food still turns the wave back. While the wave stands, the rows of the ration SHALL be shown at the warning's own priority, for 2 s each, and the warning's line comes back after them; the row of the last piece takes its place. At the end of the first night of the run in which a nest that was paid sent nobody out, the libreta of whoever left something at it gains its line. With exactly 1 player, offline, the same.

#### Scenario: Solo, the plates
- **GIVEN** one offline player on island 1 by day, who has left one piece
- **WHEN** they look at the nest, and again as the wave stands in line that night
- **THEN** it has two plates, one of them served, and then three; and had they kicked the nest in at noon it would have none all night

#### Scenario: Solo, told at dusk
- **GIVEN** one offline player on island 1 who has left nothing
- **WHEN** dusk begins, that evening and the next one
- **THEN** the first time the row says how many things to eat and which way, and the second only that he has had no ration

#### Scenario: Solo, told on landing
- **GIVEN** one offline player who lands on island 3 at night
- **WHEN** they step ashore
- **THEN** the row says that there is a nest here too, which way, and how many things to take it before they come out

#### Scenario: Solo, a row over the warning
- **GIVEN** one offline player who leaves the first of three pieces with the wave in line
- **WHEN** it is taken
- **THEN** the row says "Van 1 de 3. El cangrejo lleva la cuenta con las muelas." for 2 s, and the warning's line is back after it
