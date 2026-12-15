## ADDED Requirements

### Requirement: The botija
The botija (`botija`) SHALL be an item, the fuel jug with nothing left in it (`docs/ITEMS.md` "Oddities"; the old *son* groups blew their bass into a botija, `docs/LORE.md` §8). Its one use is to play it: 20 s, only within 2 tiles of a lit fire, never spent. When the use ends, every living player within 5 tiles of the one who played it gains 5 morale, once a day for each of them; when a Músico is among those players, each of them gains 5 more, also once a day. The note is a noise of 8 tiles at the player, heard by the patrol and the creatures by their own noise rules and by every peer as the botija's sound, so playing it again on the same day still sounds and gives no morale. Without a lit fire within 2 tiles the use is refused with the fire line. It plays no tune. With exactly 1 player, offline, the lone player gains the 5 (and the Músico's 5 when they are the Músico) once a day. ITEMS.md's "+5 more with the cassette present" is not built: there is no cassette.

#### Scenario: Solo, a note at the fire
- **GIVEN** one offline player at morale 50 holding a botija, a lit fire 1 tile away, on day 1
- **WHEN** they play it, and play it again
- **THEN** after the first their morale is 55 and one noise of 8 tiles with the source `botija` is on the bus; after the second their morale is still 55 and a second noise is on the bus; the botija is still in their bag

#### Scenario: The next day
- **GIVEN** the same player after both notes of day 1
- **WHEN** they play it at the fire on day 2
- **THEN** their morale rises by 5

#### Scenario: No fire, no note
- **GIVEN** one offline player holding a botija with no lit fire within 2 tiles
- **WHEN** they try to play it
- **THEN** it is refused with "Hace falta un fuego al lado.", nothing is spent, no noise is made and their morale does not move

#### Scenario: Round the fire
- **GIVEN** a host and two clients, the first client 4 tiles from the host and the second 7 tiles away, a lit fire beside the host
- **WHEN** the host plays the botija
- **THEN** the host and the first client gain 5 morale and the second client gains none

#### Scenario: With a Músico among them
- **GIVEN** a host whose background is the Músico and a client 3 tiles away, a lit fire beside the client
- **WHEN** the client plays the botija
- **THEN** both gain 10 morale; played again that day, neither gains any

### Requirement: A meter effect for the players nearby
An effect that adds to a meter and names the players nearby as its target SHALL land on every living player within its radius (in tiles) of the player whose action it is, that player included, on the host. Each of them claims the effect's limit on their own, so a limited effect skips only those who already claimed it. The effect's conditions SHALL hold for each player it lands on, read with those players as the party: a party-scoped background condition holds when one of them has that background. A body in no session is the only player nearby. With exactly 1 player the effect lands on that player alone.

#### Scenario: Solo, the only player nearby
- **GIVEN** one offline player and a use whose effect gives 5 morale to the players within 5 tiles
- **WHEN** they use it
- **THEN** their morale rises by 5

#### Scenario: A condition read over the listeners
- **GIVEN** a host who is a Músico 3 tiles from a client who is not, and an effect for the players within 5 tiles that gives 5 morale when a Músico is among them
- **WHEN** the client's action fires it, and later the host walks 6 tiles away and the client's action fires it again on another day
- **THEN** both gain 5 the first time; the second time the client alone is within 5 tiles, no Músico is among the players nearby, and nobody gains
