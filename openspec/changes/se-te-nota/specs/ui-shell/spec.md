## ADDED Requirements

### Requirement: Guest, or what shows
At the hotel, while the local player wears a wristband that is good, the meters' window SHALL have a row for it, last under the statuses: the wristband's picture, "De huésped" ("Guest") in the cream of the letters, and a bar that empties until six. Outside its hours the row of whoever wears one says when it opens, in grey, with its bar empty. The moment something shows ("What shows") the row says what, with the open eye in place of the wristband and in the alert's red (`lines.md`), whether anybody is looking or not, and it goes back by itself. A player with no wristband has the row only while something shows in the lifeguard's sight. The first time ever that somebody calls this player for what shows, a notice says how a guest goes about, in place of the notice of a first call ("Called by the guard" of `npcs-dialogue`), which then waits for the first call that names nothing that shows. The peer works it out for its own player from what the host sends and the clock, and draws nothing over anybody's head. With exactly 1 player, offline, the same.

#### Scenario: Solo, before anybody sees it
- **GIVEN** one offline player with a wristband, alone on the north beach at nine in the morning
- **WHEN** they run
- **THEN** after a second the row reads "El apuro" with an open eye, and "De huésped" again when they walk

#### Scenario: Solo, until six
- **GIVEN** the same player at three in the afternoon
- **WHEN** the row is drawn
- **THEN** its bar is a quarter full, and at six it reads "Abre a las 6" with its bar empty

#### Scenario: Solo, one notice
- **GIVEN** one offline player whom nobody ever called, with a wristband on, who runs past the guard at ten in the morning
- **WHEN** he calls them
- **THEN** they read the notice of what a guest does and not the one about hiding, and that one still comes the first time he calls them at night

## MODIFIED Requirements

### Requirement: The goal row at the hotel
While the raft is on its hook the goal row SHALL say so ("Desengancha la balsa: es la número siete"), and while the man of the boats sits there it says in how many hours he goes, to his lunch before noon and for the night after it ("Balsa: el de los botes almuerza en 2 h"). A raft under the 50 its launch is warned at is still told to be mended first. To a player who wears a wristband that is good, while he sits there, the row says instead that the raft is signed for ("Firma por la balsa: es la número siete"). Unhooked, the row is what it is on any island. The libreta's answer about the ways off reads the same row. With exactly 1 player, offline, the same.

#### Scenario: Solo, by night
- **GIVEN** one offline player who has just landed at the hotel at four in the morning with a raft at 70
- **WHEN** the HUD is drawn
- **THEN** the row reads "Desengancha la balsa: es la número siete", inside its box in both languages and both sizes of letters

#### Scenario: Solo, by day
- **GIVEN** the same player at ten in the morning, and then at three in the afternoon
- **WHEN** the HUD is drawn
- **THEN** the row says that he has lunch in 2 h, and then that he leaves in 6 h

#### Scenario: Solo, a guest's row
- **GIVEN** one offline player at ten in the morning with the raft hooked
- **WHEN** they put the wristband on
- **THEN** the row changes from the hours until his lunch to signing for number seven

### Requirement: Whom he means
While the guard or the lifeguard has called a player, a mark SHALL stand over that player on every peer: the open eye the patrol's light uses, with its bar empty at the call and full when the seconds are up, as the patrol's fills. While he does not see them the eye is closed and the bar runs on; it is gone when he gives up, or when what showed has been put right. It takes the place of the patrol's own, which is never there at the hotel. It is told by its shape and its movement and not by its color alone, is drawn in both sizes of letters, and with reduced flashes it does not blink. With exactly 1 player, offline, the same.

#### Scenario: Solo, seconds that run
- **GIVEN** one offline player whom he has called 3 s ago and still sees
- **WHEN** the screen is drawn
- **THEN** the bar over them is half full, and when they step under a thatched umbrella the eye closes and the bar runs on

#### Scenario: Two in his light
- **GIVEN** a host called for the first time and a client called again within the minute
- **WHEN** 2 s have passed
- **THEN** the host's bar is at one third and the client's at two thirds, on both screens
