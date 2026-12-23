## ADDED Requirements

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
- **GIVEN** a player still ashore whose three friends set out, two of them now in the water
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

### Requirement: The crew list has one order
The crew list SHALL list the friends by the place each has in the party (their look slot), not by when they came in, so the list has the same order on every screen, but for the reader who is left out of it, and the same from one trip to the next. The lobby's raft and the map's legend go by the same places. With exactly 1 player there is no list.

#### Scenario: Whoever comes back
- **GIVEN** a party of four in a trip
- **WHEN** the second drops out and joins again
- **THEN** on every other screen the four still go in the order they had

#### Scenario: Exactly 1 player
- **GIVEN** a run with exactly 1 player, offline
- **WHEN** the HUD is drawn
- **THEN** it has no crew list

## MODIFIED Requirements

### Requirement: The map page
The run menu's "Mapa" SHALL open a paper page inside the 640×360 view with the island this peer's player stands on, north up: seen cells in full ink, cells only the charts showed lighter, nothing where the map knows nothing; the landmarks it knows; this player in red and the other living players on the island in the colour of their clothes ("The map is a chart"); a line with the island's name and how it was drawn, or "En el mar" at sea; a legend. Solo: one offline player sees the same page, the run frozen under it.

#### Scenario: A solo player opens the map
- **GIVEN** a solo run, offline, with exactly 1 player who has just landed on the reef
- **WHEN** the player opens the run menu and picks "Mapa"
- **THEN** a paper page shows the cells round the landing in ink and the rest blank, a red mark where the player stands, a line with the reef's name and "Lo que has visto", and the run stays frozen

### Requirement: Lobby
The lobby SHALL show four seats, the host first and marked, then the others by their place in the party ("The lobby's raft"), with empty seats reading "Libre"; its heading counts who is aboard ("A bordo (2/4)"). Only the host can start ("Empezar viaje", or "Seguir el viaje" where the party goes on with a run it left), alone or with others; clients see that they wait for the host. The host's lobby shows its local addresses first, then how others join from the active backend ("Inviting from the lobby"). A lobby opened by "Otra vez" says which trip of the group is about to start ("What the group has behind it"), or "Otro viaje con el mismo grupo." in a game that has ended no run with it. Under the seats stand, in one row, "Tu oficio: <nombre>", "Tu pinta" and "Recuerdos", which opens this install's Recuerdos page over the lobby; what is chosen there counts for the run about to start. The place on the raft of a friend who is still on the summary of the run before stays empty until they come. A client's focus on arrival SHALL be on "Tu oficio", never on the button that leaves, and on the host's Down from any of the three SHALL go to "Empezar viaje", never to the button that closes the game. Solo never shows the lobby: a lone player has the same three on the run summary.

#### Scenario: Two players meet
- **GIVEN** a host named Yuni in the lobby
- **WHEN** a client named Papo joins
- **THEN** both lobbies read "A bordo (2/4)" over the seats Yuni (hospeda), Papo, Libre and Libre, and only Yuni's has "Empezar viaje"

#### Scenario: Host on another port
- **GIVEN** a host that opened UDP port 7780
- **WHEN** its lobby shows
- **THEN** the host's LAN addresses show with ":7780", and the steps under "Desde otra casa" name port 7780

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** the lobby shows
- **THEN** it reads "A bordo (1/4)" with three seats "Libre" and "Empezar viaje" focused

#### Scenario: The rematch lobby
- **GIVEN** a host and a client on their run summaries
- **WHEN** the host picks "Otra vez"
- **THEN** both lobbies say that it is trip 2 of this group and read "A bordo (2/4)" once the client is listed

#### Scenario: The host closes the lobby
- **GIVEN** a host's lobby with a joined client
- **WHEN** the host picks "Cerrar partida"
- **THEN** "¿Cerrar la partida? Quien esté a bordo vuelve al inicio." shows with "Cancelar" focused; "Cancelar" keeps the lobby, and "Cerrar" returns the host to the title and the client to the host-lost screen

#### Scenario: A host alone closes at once
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** they pick "Cerrar partida"
- **THEN** the title shows with no question asked and the game is offline

#### Scenario: One player goes on with the party's run
- **GIVEN** a host alone who left a party's run for later
- **WHEN** they go on with it from the title
- **THEN** the lobby's button reads "Seguir el viaje"

#### Scenario: Recuerdos in the lobby
- **GIVEN** exactly 1 player hosting, with a keepsake open and not chosen
- **WHEN** they open "Recuerdos" in the lobby, choose it, go back and start the run
- **THEN** the keepsake is in their bag, and "Recuerdos" had the focus when the page closed

#### Scenario: A careless press does not leave
- **GIVEN** a client whose lobby has just shown
- **WHEN** they press the accept button once
- **THEN** their oficio window opens and they are still aboard

#### Scenario: Exactly 1 player hosting, with a controller
- **GIVEN** exactly 1 player hosting, with the focus on "Tu pinta"
- **WHEN** they push Down
- **THEN** the focus is on "Empezar viaje"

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

### Requirement: The map is a chart
The map page SHALL be drawn as a chart: a frame marked off, a rose with north up, the coast in ink where the map knows both the land and the water. Each landmark SHALL be a picture of its own, the same on the chart and in the legend, and no two alike. This player is a red pin with its tip on the ground they stand on, drawn over everything. Each living friend on the island SHALL be a square in the colour of their clothes, the one of the crew list, with a dark line round it, on the ground they stand on or beside this player's pin or another friend's square that would cover it; the legend SHALL show each square with the friend's name, cut short where it has no room and never the same for two. The cells of one roof SHALL be marked once. When the whole island is known the sea reaches the frame; otherwise what the map does not know is blank paper.

#### Scenario: Just landed, exactly 1 player, offline
- **GIVEN** a solo player who has just landed
- **WHEN** they open the map
- **THEN** the ground round them shows with a red pin on it, and the rest of the chart is paper inside its frame

#### Scenario: With the charts
- **GIVEN** a solo player who carries the charts
- **WHEN** they open the map
- **THEN** the sea fills the frame, the island keeps inside it, and its hut is one picture

#### Scenario: Three friends on the island
- **GIVEN** a player with three friends on the island, one of them on the same spot
- **WHEN** they open the map
- **THEN** it shows their red pin whole and three squares of three colours, none over another, and the legend names the three

### Requirement: The look of a teammate's name over their head
While a teammate's name shows over their head ("HUD layout"), it SHALL be in the colour of their square in the crew list, lightened to read over the ground and the sea, with the game's dark line around every letter. While their health is not full, the health strip under it SHALL be a framed bar 18 px wide with 2 px of health in it: green, orange from the step where the Salud row warns (50 or less) and red from its alert step (25 or less). Any health at all SHALL show at least 1 px. Neither the night nor the weather SHALL dim them. The strip SHALL end on the head's anchor and cover no hair. No name SHALL cover another: with friends side by side, whoever stands nearest the viewer keeps their name in its place and the others' go up a row at a time, each strip still on its own head. A solo player sees no name over anybody.

#### Scenario: A hurt friend in the rain
- **GIVEN** two players on bright sand in a squall, one of them with 12 health
- **WHEN** the other looks at them
- **THEN** the name reads in that friend's colour with a dark line round it, and the strip under it shows 2 px of red

#### Scenario: Three friends round a fire
- **GIVEN** four players, three of them hurt and a tile and a half apart
- **WHEN** the fourth looks at them
- **THEN** the three names stand one over another, every letter seen, and each strip stays over its own head

#### Scenario: One player offline
- **GIVEN** a run with exactly 1 player
- **WHEN** they are hurt
- **THEN** no name or strip shows over their head; their health is the Salud row

### Requirement: Whose arrow it is
While two or more living teammates are on the local player's island, the pointer of each one who is out of view and on their feet SHALL carry the start of their name (8 glyphs at most, data, and more only where that is the start of another friend's name too) beside it, in the colour of their square in the crew list lightened to read over the ground; where that would touch a HUD window it carries the first letter instead, and where that would too, nothing. Arrows so near each other that a name of one would touch another's arrow or name SHALL each carry the first letter, so one friend's name never reads as the name of all. Where two friends' first letters are the same, each carries as many as tell them apart, or their number where the names are the same (coop-networking "Names aboard are told apart"); capitals and accents tell nobody apart. Every arrow is placed before any name. With one teammate the pointer carries no name while they stand. With exactly 1 player, offline, nothing is drawn.

#### Scenario: Three friends the same way
- **GIVEN** four players on one island and three of them far to the east of the host's view
- **WHEN** the host's HUD refreshes
- **THEN** three arrows show on the east side, each with its own friend's name in that friend's colour, and no name or arrow touches another

#### Scenario: Three friends side by side
- **GIVEN** the same three far to the south, their arrows in a row at the foot of the view
- **WHEN** the host's HUD refreshes
- **THEN** each arrow has its own friend's first letter in that friend's colour

#### Scenario: Two players
- **GIVEN** a host and one client on the island, the client out of view and standing
- **WHEN** the host's HUD refreshes
- **THEN** the arrow has no name

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** the raft site is out of view
- **THEN** only the raft's arrow shows, with no name

#### Scenario: Three names with one beginning
- **GIVEN** Yuni, Yoel and Yanet far to the south of the host's view, side by side
- **WHEN** the host's HUD refreshes
- **THEN** their arrows read "Yu", "Yo" and "Ya"

### Requirement: Player name
The player name SHALL be at most 16 characters, default "Balsero". Cleaning removes control characters and the marks that change text direction or draw nothing (zero-width characters, bidi overrides and isolates), and SHALL put together a letter and an accent that come as two characters. A player's name SHALL be shown as it is in every language, also where it is a word of the menus. A blank or unprintable name falls back to "Balsero".

#### Scenario: Name cleaned
- **WHEN** the player enters a 30-character name with control characters
- **THEN** the control characters are removed and the name is cut to 16 characters

#### Scenario: A name with a right-to-left override
- **GIVEN** a name that wraps "Yuni" in a right-to-left override
- **WHEN** it is cleaned
- **THEN** it reads "Yuni", with no direction marks left

#### Scenario: An accent in a piece of its own
- **GIVEN** a name whose ñ was copied as an n and a tilde
- **WHEN** it is cleaned
- **THEN** it has one ñ, which the game's letters can draw

#### Scenario: Somebody called Salir
- **GIVEN** a game in English and a friend called "Salir"
- **WHEN** the lobby, the crew list and the map show their name
- **THEN** it reads "Salir"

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
