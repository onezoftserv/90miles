## MODIFIED Requirements

### Requirement: A night at the dominoes table
When a player's *Jugar* use of the dominoes completes on the host (crafting-inventory "Dealing the dominoes"), the host SHALL seat a table round that player (the dealer) or tell the dealer why not, in this order: a game already at the table («Ya hay una partida en la mesa.»), the dealer in the water («En el agua no se juega dominó.»), a raid warned or marching or a patrol squad out («Con eso encima nadie se sienta a jugar.»), the dealer's thirst empty («Con esta sed no hay quien juegue.»), nobody to play with («Pa' jugar dominó hace falta con quién. Solo no se juega.»). A dealer who is not awake or cannot act is told nothing and nothing happens.

Who sits: the dealer, then every other player within 3 tiles of the dealer who can act (alive, on their feet, free, on the island), is awake (not in a siesta, asleep or in a bed), stands still at that moment (no move, run or held interact), is on land and whose thirst is not empty, nearest first, up to four players at the table. When no other player sits, the nearest companion travelling with the party within 3 tiles that is alive, not frightened and not fled takes the seat (the solo alternative: a lone player plays with a companion); with neither, nobody to play with. Every player seated reads «¡A lavar las fichas! La noche es de dominó.»

At the table a player's rest state is `DOMINO`: they stand still where they sat, and they count as asleep for the faster night (weather-daynight "The night goes faster while the party sleeps"). Nobody leaves mid-game: the game SHALL end for the whole table, everyone at it getting up at once, when anyone at it moves, runs, holds interact or presses a key («Alguien se paró de la mesa. Se acabó la partida.»), loses health by a hit (the same line), runs out of thirst (the same line), has no lit fire within `sleep_fire_radius_tiles` (5) («Se apagó la candela y ya no se ven las fichas. Se acabó la partida.»), or when a raid is warned or a patrol squad lands («¡Arriba to' el mundo, que viene algo!»). A companion who took the seat ends it the same way by dying, being frightened, fleeing, leaving the island or standing more than 5 tiles from where the game was dealt (the first line). The host counts the seconds of the night the table plays; a player at it gets none of the night's sleep counted.

When the night phase ends the game ends. If it was played at least `full_night_s` (150 s) of the night, every player at the table gets Ánimo to its ceiling (100, or the luto's ceiling for a player who carries a death) and reads «¡Amaneció jugando dominó! El ánimo por las nubes... y los ojos, por el piso.»; no player at the table receives the full night's energy at that dawn, even one who slept `full_night_s` of the night before sitting down. A shorter game gives nothing: «Amaneció con la partida a medias.»

At the dawn after a full game the host SHALL take, within 12 tiles of where the game was dealt, every loose food pick-up (an item with the food tag lying on the ground, all of its stack) and every food stack on an open bundle (a jaba spread open or a cooler with its lid up); a sealed bundle or closed cooler, lying or carried, the raft's locker, racks, pots and everything any player carries are left. Every player on the island reads «Mientras ustedes jugaban, los cangrejos se dieron banquete con to' lo que quedó destapao.» when anything was taken, else «Los cangrejos rondaron la mesa to' la noche, pero no encontraron na' destapao.» A game that broke up, or a shorter game, takes nothing. Every number is data (`domino_tuning.tres`, the rest's tuning).

#### Scenario: Solo, a night with a companion
- **GIVEN** one offline player at 22:00 by a lit fire with Ánimo 40 and energy 30, a companion 2 tiles away, a raw fish lying 6 tiles away and a sealed jaba with food in their bag
- **WHEN** they use *Jugar* with the dominoes in hand and stay at the table until dawn
- **THEN** they sat with the companion, the night ran 6 times faster, at dawn their Ánimo is 100, their energy got no night's sleep, the fish is gone, the jaba is untouched and they read the crabs' line

#### Scenario: Solo, nobody to play with
- **GIVEN** one offline player at night by a lit fire, with no companion
- **WHEN** they use *Jugar*
- **THEN** they stay on their feet and read «Pa' jugar dominó hace falta con quién. Solo no se juega.»

#### Scenario: Nobody leaves mid-game
- **GIVEN** two players at the table at night, the pace 6
- **WHEN** one of them walks off
- **THEN** both are on their feet, both read «Alguien se paró de la mesa. Se acabó la partida.», the pace is 1, and at dawn neither's Ánimo rises and nothing is taken

#### Scenario: The fire dies
- **GIVEN** one offline player at the table with a companion, the only lit fire 1 tile away
- **WHEN** the fire goes out
- **THEN** they are on their feet and read «Se apagó la candela y ya no se ven las fichas. Se acabó la partida.»

#### Scenario: The companion leaves the table
- **GIVEN** one offline player at the table with a companion
- **WHEN** the companion stands 6 tiles from where the game was dealt
- **THEN** the player is on their feet and reads «Alguien se paró de la mesa. Se acabó la partida.»

#### Scenario: A short game
- **GIVEN** one offline player who sat at the table with a companion at 03:00 (90 s of the night left)
- **WHEN** dawn begins
- **THEN** they are on their feet, read «Amaneció con la partida a medias.», their Ánimo has not risen and nothing is taken

#### Scenario: Luto keeps its ceiling
- **GIVEN** one offline player whose Ánimo ceiling is 70 for a death they carry, at the table with a companion for the whole night
- **WHEN** dawn begins
- **THEN** their Ánimo is 70

#### Scenario: No sleep for the table
- **GIVEN** one offline player who slept 150 s of the night by a fire, then got up and sat at the table with a companion for 150 s
- **WHEN** dawn begins
- **THEN** their Ánimo is at its ceiling and they receive no night's energy
