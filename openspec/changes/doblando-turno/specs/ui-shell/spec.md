## ADDED Requirements

### Requirement: Where the errand is
While the local player has an errand ("Errands" of `npcs-dialogue`), carries the guard's coffee or follows the rings of the picture, a mark SHALL stand over the place or the person it goes to next, and on the frame of the view toward it when it is out of the picture, by the rules of the teammate pointers ("Off-screen teammate pointers"): never over a window, the raft's arrow or another pointer. Only that player sees it. A ring on the ground says where to stand for the picture. For whoever is in the pool game, and on their screen alone, the entertainer's call stands at the foot of the picture, over the item bar, until the next, in both languages and both sizes of letters, told by a drawing of a body that walks, stands or crouches as well as by its word. With exactly 1 player, offline, the same.

#### Scenario: Solo, where is that tap
- **GIVEN** one offline player by the boats whom the guard has asked to shut the tap
- **WHEN** the screen is drawn
- **THEN** a mark at its upper edge points to the tap, and it goes when the tap is shut

#### Scenario: Solo, statue
- **GIVEN** one offline player in the pool game who plays without sound
- **WHEN** she calls for a statue
- **THEN** they can read it and see it, with the second they have to do it

## MODIFIED Requirements

### Requirement: Guest, or what shows
At the hotel, while the local player wears a wristband that is good, the meters' window SHALL have a row for it, last under the statuses: the wristband's picture, "De huésped" ("Guest") in the cream of the letters, and a bar that empties until six. Outside its hours the row of whoever wears one says when it opens, in grey, with its bar empty. The moment something shows ("What shows") the row says what, with the open eye in place of the wristband and in the alert's red (`lines.md`), whether anybody is looking or not, and it goes back by itself. While they wear the hotel's cap the row is there at any hour: the cap's picture and "De turno" ("On shift"), with no bar; and while they have an errand its name ("El hielo"), with a bar that empties until its time is up, and then the open eye in place of the cap and the name in the alert's red, with its bar empty; with the guard's coffee in hand it reads "El café", with no bar. A guest who has left the pool game halfway reads "El juego". A player with neither has the row only while something shows in the lifeguard's sight. The first time ever that somebody calls this player for what shows with no cap on, a notice says how a guest goes about, in place of the notice of a first call ("Called by the guard" of `npcs-dialogue`), which then waits for the first call that names nothing that shows. The peer works it out for its own player from what the host sends and the clock, and draws nothing over anybody's head. With exactly 1 player, offline, the same.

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

#### Scenario: Solo, what was it
- **GIVEN** one offline player with the cap on who was asked for ice 20 s ago
- **WHEN** the row is drawn
- **THEN** it reads "El hielo" with half of its bar, and a mark stands over the buffet's counter, or over the guest once the glass is in hand

### Requirement: The goal row at the hotel
While the raft is on its hook the goal row SHALL say so ("Desengancha la balsa: es la número siete"), and while the man of the boats sits there it says in how many hours he goes, to his lunch before noon and for the night after it ("Balsa: el de los botes almuerza en 2 h"). A raft under the 50 its launch is warned at is still told to be mended first. To a player who wears a wristband that is good, while he sits there, the row says instead that the raft is signed for ("Firma por la balsa: es la número siete"). To one with the hotel's cap on, wristband or not, it says while he sits there to count the boats ("Cuenta los botes: la siete no cuenta"). Unhooked, the row is what it is on any island. The libreta's answer about the ways off reads the same row. With exactly 1 player, offline, the same.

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
