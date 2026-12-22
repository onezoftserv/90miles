## MODIFIED Requirements

### Requirement: The botija
The botija (`botija`) SHALL be an item, the fuel jug with nothing left in it (`docs/ITEMS.md` "Oddities"; the old *son* groups blew their bass into a botija, `docs/LORE.md` §8). Its one use is to play it: 20 s, only within 2 tiles of a lit fire, never spent. When the use ends, every living player within 5 tiles of the one who played it gains 5 morale, once a day for each of them; when one of those players plays songs (a Músico, or whoever carries the *Casete de son*), each of them gains 5 more, also once a day. The note is a noise of 8 tiles at the player, heard by the patrol and the creatures by their own noise rules and by every peer as the botija's sound, so playing it again on the same day still sounds and gives no morale. Without a lit fire within 2 tiles the use is refused with the fire line. It plays no tune. With exactly 1 player, offline, the lone player gains the 5 (and the songs' 5 when they are the Músico or carry the cassette) once a day.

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

#### Scenario: With the cassette and no Músico
- **GIVEN** one offline player at morale 40, a Pescador with the *Casete de son* and a botija, a lit fire 1 tile away
- **WHEN** they play the botija
- **THEN** their morale is 50

## ADDED Requirements

### Requirement: The signed baseball
The keepsake *Pelota firmada* (`pelota_firmada`) SHALL have one use, to throw it: 3 s, never spent. Every living player within 8 tiles of the thrower, the thrower included, gains 10 Ánimo, once a day for each of them. The throw is a noise of 4 tiles heard on every screen, so a second throw the same day still sounds and gives nothing. Solo alternative: with exactly 1 player, offline, the thrower gains the 10.

#### Scenario: Solo, twice in a day
- **GIVEN** one offline player at Ánimo 40 with the ball
- **WHEN** they throw it twice on one day
- **THEN** their Ánimo is 50 and the ball is still in the bag
