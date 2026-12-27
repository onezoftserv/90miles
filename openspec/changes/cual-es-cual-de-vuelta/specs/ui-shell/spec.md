## MODIFIED Requirements

### Requirement: A friend hard to make out has their name over them
A living teammate's name SHALL show over their head, with no health strip while their health is full, for as long as this player cannot tell them by their clothes: while they swim, float or dive and there are two or more living friends it could be where they are, on the island or on the crossing; while the dark of an island's night, as this screen draws it, hides them; and while the fog hides them from whoever this screen looks at, the player or, once they are dead or gone from the island, the friend they watch. It SHALL go one second after they can be seen again, so that it does not blink at the edge of a light. By day and dry, inside a light, and aboard a raft at night, no name shows for this. Each peer decides it for its own screen; nothing is sent and the simulation never changes. A dead friend's crab has its player's name in the same colour. With exactly 1 player there is nobody to name.

#### Scenario: Three heads in the water
- **GIVEN** four players on an island by day, three of them swimming
- **WHEN** the fourth looks at them
- **THEN** each of the three has their name over their head, in their own colour

#### Scenario: Overboard
- **GIVEN** four players on a crossing by day, three of them in the water
- **WHEN** the fourth looks at them
- **THEN** each of the three has their name over their head

#### Scenario: The rest are at sea
- **GIVEN** a player who died ashore and whose three friends set out, two of them now in the water
- **WHEN** they watch the crossing
- **THEN** each of the two has their name over their head

#### Scenario: The only friend there is
- **GIVEN** two players on an island by day, one of them swimming
- **WHEN** the other looks at them
- **THEN** no name shows, and at night outside every light it does

#### Scenario: Round the fire
- **GIVEN** two friends inside the light of a fire at night
- **WHEN** one of them walks out of it
- **THEN** their name shows once the dark hides them, and goes a second after they are back in the light

#### Scenario: Exactly one offline player at night
- **GIVEN** a run with exactly 1 player, offline
- **WHEN** they swim, and when they stand in the dark
- **THEN** no name shows over anybody

### Requirement: The map page
The run menu's "Mapa" SHALL open a paper page inside the 640×360 view with the island this peer's player stands on, north up: seen cells in full ink, cells only the charts showed lighter, nothing where the map knows nothing; the landmarks it knows; this player in red and the other living players on the island in the colour of their clothes ("The map is a chart"); a line with the island's name and how it was drawn, or "En el mar" at sea; a legend. Solo: one offline player sees the same page, the run frozen under it.

#### Scenario: A solo player opens the map
- **GIVEN** a solo run, offline, with exactly 1 player who has just landed on the reef
- **WHEN** the player opens the run menu and picks "Mapa"
- **THEN** a paper page shows the cells round the landing in ink and the rest blank, a red mark where the player stands, a line with the reef's name and "Lo que has visto", and the run stays frozen

### Requirement: The lobby's raft
The lobby SHALL show a raft at sea with everybody aboard standing on it, the host first and then by look slot, so that whoever left and came back stands where they stood, each over their own name, in the clothes of the look slot they will have in the run and in the look they picked in "Tu pinta", or the one the host dealt them. With somebody else aboard, a small arrow over one figure SHALL say which is this screen's own player. A free seat SHALL be an empty place on the deck over "Libre". While the host's session opens the raft is empty. The whole lobby SHALL fit the picture with four players aboard and its longest lines, in Spanish and in English.

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting, with nobody joined, who picked a look in "Tu pinta"
- **WHEN** the lobby shows
- **THEN** they stand alone at the raft's first place in that look, over their name, and the other three places are empty over "Libre"

#### Scenario: Four aboard
- **GIVEN** a host and three friends
- **WHEN** the lobby shows on any of the four computers
- **THEN** the four stand on the raft, each over their own name and in clothes of a different colour

#### Scenario: Picking a look in the lobby
- **WHEN** a player steps the hair in "Tu pinta" and closes it
- **THEN** their figure on the raft has it, on their own screen and on everybody else's

#### Scenario: A friend goes out and comes back
- **GIVEN** a host and three friends in the lobby
- **WHEN** the second leaves and joins again
- **THEN** nobody else changes clothes meanwhile, the rest stand in the same order, and the second is back where they stood, in the same clothes

#### Scenario: Which one is me
- **GIVEN** three friends aboard and exactly 1 player hosting another game alone
- **WHEN** each of the four looks at their lobby
- **THEN** each of the three has the arrow over their own figure, and the one alone has none

### Requirement: Tu pinta
Ajustes (on the title) and the lobby SHALL offer "Tu pinta", a window where a player picks their body (man or woman), skin (light, olive or dark) and hair (one of eight), sees their figure as it changes, and can go back to their seat's usual look. Each change SHALL be saved at once and kept across launches. A fresh install uses the seat's usual look. Inside a run the row is hidden. It works the same with exactly 1 player, offline.

Over a lobby with friends aboard the window SHALL show each of them as they look now, over the same clothes they wear on the raft, beside their name. While the player's picked hair is a friend's too, its note SHALL say whose, and that in the water and at night the two look the same; the look is still the player's to keep. While the host has dealt them another hair (coop-networking "Nobody is dealt a friend's hair") the figure SHALL have it and the note SHALL say why. On a phone the mirror is smaller while the row of friends shows, so the whole window stays in the picture. With nobody else aboard, or outside a lobby, there is no such row or note.

The figure SHALL be the player's own: in a lobby, their seat's look and colour, also when the seat changes while the window is open; elsewhere, the first seat's. It SHALL stay in its place through every change. A press of a key, a button or the mouse, and a push of a controller's stick however long, SHALL each be one change.

A change of body SHALL bring the hair that body usually has in the four seats' looks, unless the player's hair is another one, which was picked and stays. Changing the body and changing it back SHALL end in the same look, also when the window is closed and opened again in between.

#### Scenario: Picking a look for a solo run
- **GIVEN** one offline player in the title's Ajustes
- **WHEN** they open "Tu pinta", step the body and the hair, and start a solo run
- **THEN** their player is drawn with that body and hair

#### Scenario: Back to the usual look
- **GIVEN** a picked look
- **WHEN** the player presses "La de siempre"
- **THEN** the setting is empty and the seat's look is drawn

#### Scenario: Picking in the lobby
- **GIVEN** a client in a host's lobby
- **WHEN** it changes its look
- **THEN** the host keeps the new look for when the run starts

#### Scenario: Solo, back and forth
- **GIVEN** exactly one offline player with the usual look, a man, in "Tu pinta"
- **WHEN** they press the body's row ten times
- **THEN** the figure is a woman with her own hair and clothes after every odd press, the same man after every even one, and always in the same place

#### Scenario: A hair picked by hand
- **GIVEN** a player who picked hairstyle 6
- **WHEN** they change the body
- **THEN** the hair stays

#### Scenario: Solo, the window closed in between
- **GIVEN** exactly one offline player, a man who picked hairstyle 7, a woman's usual one
- **WHEN** they change the body, close the window, open it again and change the body back
- **THEN** he has hairstyle 7

#### Scenario: One push of the stick
- **GIVEN** a controller, with the focus on the body's row
- **WHEN** the player pushes the stick to one side and lets go
- **THEN** the body changes once

#### Scenario: A guest in the second seat
- **GIVEN** a client in a host's lobby whose usual look is the second seat's woman in red
- **WHEN** it opens "Tu pinta"
- **THEN** the window shows her, and changing the body twice shows her again

#### Scenario: The hair of a friend
- **GIVEN** a lobby with José, who has hairstyle 7, and Yuni
- **WHEN** Yuni picks hairstyle 7 in "Tu pinta"
- **THEN** the window shows José beside his name and its note says that the two have the same hair, and Yuni keeps it

#### Scenario: Exactly one offline player sees no friends
- **GIVEN** exactly one offline player in the title's Ajustes
- **WHEN** they open "Tu pinta"
- **THEN** there is no row of friends, and the note speaks only of their own look

### Requirement: The game speaks to who the player is
Each screen SHALL read its texts for its own player: a woman when their body, or before a run the look picked in the seat they sit in, is a woman's; in a lobby whoever picked none has the look the host dealt them. A change of body in "Tu pinta" SHALL change the words at once, and changing it back SHALL change them back. It works the same with exactly 1 player, offline.

Whoever gave no name SHALL be shown as "Balsera" when she is a woman and "Balsero" when he is a man, with the same number, on every screen; the name in the settings and in the party's list stays "Balsero". Where a run writes down somebody who is no longer there (a kept co-op run, a guest's own part of one, a player removed after a drop), it keeps the name as it was shown. A name somebody wrote stays as it is.

In the run's summary, each player's nickname and the line of how they arrived or were lost SHALL be in that player's form, and the title of the ending where only one arrived SHALL be in the form of the one who did.

The window where a trade is picked, and the endings kept in "Recuerdos", SHALL draw the player's own seat's look when they picked none, and in a lobby the one the host dealt them (coop-networking "Nobody is dealt a friend's hair").

#### Scenario: Solo, there and back
- **GIVEN** exactly one offline player with no name of their own, in the title's Ajustes
- **WHEN** they pick a woman in "Tu pinta", and later a man
- **THEN** the name reads "Balsera", and later "Balsero"

#### Scenario: A man and a woman in one raft
- **GIVEN** a run with a man and a woman
- **WHEN** her character says she is soaked
- **THEN** both screens read it in her form

#### Scenario: The only one who arrived
- **GIVEN** a run where only a woman landed
- **WHEN** the summary opens on a man's screen
- **THEN** the ending is called "Sola"

#### Scenario: A hair dealt by the host
- **GIVEN** a client in the lobby who picked no look and whose usual hair is on somebody else
- **WHEN** they open "Tu oficio", and then "Recuerdos"
- **THEN** both draw them with the hair they have on the lobby's raft
