## ADDED Requirements

### Requirement: The goal row at the hotel
While the raft is on its hook the goal row SHALL say so ("Desengancha la balsa: es la número siete"), and while the man of the boats sits there it says in how many hours he goes, to his lunch before noon and for the night after it ("Balsa: el de los botes almuerza en 2 h"). A raft under the 50 its launch is warned at is still told to be mended first. Unhooked, the row is what it is on any island. The libreta's answer about the ways off reads the same row. With exactly 1 player, offline, the same.

#### Scenario: Solo, by night
- **GIVEN** one offline player who has just landed at the hotel at four in the morning with a raft at 70
- **WHEN** the HUD is drawn
- **THEN** the row reads "Desengancha la balsa: es la número siete", inside its box in both languages and both sizes of letters

#### Scenario: Solo, by day
- **GIVEN** the same player at ten in the morning, and then at three in the afternoon
- **WHEN** the HUD is drawn
- **THEN** the row says that he has lunch in 2 h, and then that he leaves in 6 h

### Requirement: Whom he means
While the guard has called a player, a mark SHALL stand over that player on every peer: the open eye the patrol's light uses, with its bar empty at the call and full when the seconds are up, as the patrol's fills. While he does not see them the eye is closed and the bar runs on; it is gone when he gives up. It takes the place of the patrol's own, which is never there at the hotel. It is told by its shape and its movement and not by its color alone, is drawn in both sizes of letters, and with reduced flashes it does not blink. With exactly 1 player, offline, the same.

#### Scenario: Solo, seconds that run
- **GIVEN** one offline player whom he has called 3 s ago and still sees
- **WHEN** the screen is drawn
- **THEN** the bar over them is half full, and when they step under a thatched umbrella the eye closes and the bar runs on

#### Scenario: Two in his light
- **GIVEN** a host called for the first time and a client called again within the minute
- **WHEN** 2 s have passed
- **THEN** the host's bar is at one third and the client's at two thirds, on both screens
