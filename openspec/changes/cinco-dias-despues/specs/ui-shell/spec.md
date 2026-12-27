## MODIFIED Requirements

### Requirement: Rest button and hint
The input map SHALL have a `rest` action (R on the keyboard, the right stick's button on a gamepad), listed on the Controles card as "Descansar, dormir" with its current bindings. While this peer's own player is on their feet and a rest would be accepted where they stand (by the rules a peer can read: the hour, the ground, the shade, a lit fire or a roof), the screen shows the standing hint "[R] Echar una siesta", "[R] Esperar la noche" or "[R] Acostarte a dormir" (the siesta and the sleep followed by what they give and take now, "(Energía +60)", when there is any: survival-meters "What a night's sleep pays is said"; the wait, for whoever would have more energy by nightfall, by "(y coges fuerza)") with the button's label for the device in use; within `wait_hint_tiles` (6) of what they leave on (the raft, or another way off that is ready: "The goal follows another way off") while it waits for the dark, a player in the sun reads "Pa' esperar la noche, [R] bajo techo" (a palm's shadow is no shade by the rules); at siesta time one with less than 25 energy who stands in the sun reads "Pa' una siesta, [R] bajo techo" ("Where the island has its shade" says what both read on an island with no roof); a player awake at night with nowhere to sleep reads "Fogatica y [R] al lado: descansas y la noche vuela" once a night, for `night_tip_s` (10) after `night_tip_after_s` (8) of it, while at least `night_tip_left_s` (90) of night is left, there is nothing ready to leave on (no raft built and no other way off ready), no threat is known and no friend is out on a crossing; with more than one living player on the island it reads "Fogatica y [R] to's: la noche vuela" ("Small fire, everyone [R]: the night flies by"), since the night flies only when all of them lie down; otherwise no hint. A line too wide for the room beside the meters window goes under it. A solo player sees the same hint.

#### Scenario: The hint follows the place
- **GIVEN** one offline player at 12:40 with energy 40
- **WHEN** they stand in shade, then in the sun, then at night by a lit fire, then the fire goes out
- **THEN** the hint reads "[R] Echar una siesta (Energía +28)", nothing, "[R] Acostarte a dormir (Energía +60)", nothing

#### Scenario: Solo, told how the night goes by
- **GIVEN** one offline player on their feet at nightfall, with no fire or roof near and the raft not built
- **WHEN** 9 s pass, then 10 more
- **THEN** the strip reads "Fogatica y [R] al lado: descansas y la noche vuela", then nothing for the rest of that night

#### Scenario: Two friends, told how the night goes by
- **GIVEN** a host and a client on their feet at nightfall, with no fire or roof near and the raft not built
- **WHEN** 9 s pass
- **THEN** both read "Fogatica y [R] to's: la noche vuela"; with the friend out at sea instead, the one ashore reads nothing

#### Scenario: Solo, the skiff is ready and no raft is built
- **GIVEN** one offline player on their feet at nightfall, with no fire or roof near, no raft and the skiff mended
- **WHEN** 9 s pass
- **THEN** no night tip shows

#### Scenario: Solo, worn out at noon
- **GIVEN** one offline player with 20 energy in the sun at siesta time
- **WHEN** they stand there
- **THEN** the hint reads "Pa' una siesta, [R] bajo techo"; with 40 energy there is none

#### Scenario: Solo, worn out at noon on the last bar
- **GIVEN** one offline player with 20 energy in the sun at siesta time, on an island with not one cell of shade
- **WHEN** they stand there
- **THEN** no hint sends them to a roof

### Requirement: What a stop costs
"Guardar y salir" SHALL say first how many whole minutes this island has been played since it was reached or gone back to, or, under 3 minutes, that there is no better moment. A player who has played 25 minutes since they sat down, or since they last read it, SHALL read once, 8 seconds after an island begins, that it is a good moment to stop: the host and a solo player that everything up to there is saved, a guest that the host is who saves. While another window's run is in the file, so that nothing of this one is kept, the host or the solo player of this window SHALL NOT be told so, and it stays owed until the next island. A guest's game does not know what the host's file holds, so a guest reads their own line as always.

#### Scenario: Solo, 22 minutes in
- **GIVEN** exactly 1 player, offline, 22 minutes into an island
- **WHEN** they pick "Guardar y salir"
- **THEN** the window begins "Llevas 22 minutos en esta isla."

#### Scenario: Just landed
- **GIVEN** a host whose party landed a minute ago
- **WHEN** they pick "Guardar y salir"
- **THEN** the window begins "Acaban de llegar a esta isla: es el mejor momento."

#### Scenario: Solo, a second window
- **GIVEN** exactly 1 player, offline, 25 minutes into a run whose file another window holds
- **WHEN** an island begins
- **THEN** nothing says that it is saved up to there; once the file is free, the next island says so

### Requirement: Free hands ashore are told a job
While the local player stands on an island, free and awake, and the goal row leaves them nothing to do (the others bring what is missing; another hand mends or works the raft; the launch waits for the dark; or the ready raft waits for a teammate who is away from it), the notice row SHALL name one job after a quiet spell, then another after a pause (both data). In order: a drink for the thirstiest teammate, when the player carries one and they do not; then drinks to have before setting off and for the landing, a spare plank and rope once the raft is built, food for the same, and watching the patrol boat, each player beginning one further on by their place in the party; then, with the raft ready, a fire on the shore, far from it, to draw the guard; the fishing line, for whoever has one, and never under a red tide, when what bites makes them sick; and a coconut thrown to a friend to bat. A drink is what gives at least `drink_gain` (10) of thirst once it has taken back what it takes, so neither sea water, rum nor beer is one. A job already covered by what the party carries is skipped. Each is said once an island. Nothing is said over another line, an open paper or a screen, while a raid comes or while soldiers are ashore. It changes nothing in the run. With exactly 1 player, offline, the jobs that take a friend are never named.

#### Scenario: Four friends, the raft in the making
- **GIVEN** four players and a raft site that has everything
- **WHEN** a quiet spell passes
- **THEN** the first reads only the goal row, and each of the others a job

#### Scenario: Somebody has work
- **GIVEN** a player whose goal row asks for wood
- **THEN** no job is named, however long they stand

#### Scenario: A thirsty friend
- **GIVEN** Papo's thirst at 20 with nothing to drink, and Yuni with free hands and a coconut
- **THEN** Yuni's next job is to take Papo something to drink

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, by day with the raft built and a patrol boat out
- **WHEN** they wait on their feet
- **THEN** they read, one after another, of drinks, spares and food, and never of a friend, a lookout or the decoy fire

#### Scenario: Solo, a red tide
- **GIVEN** exactly 1 player, offline, with a fishing line, waiting for the dark on a cay under a red tide
- **WHEN** they wait on their feet
- **THEN** they read of drinks and spares, and nothing sends them to fish

### Requirement: A player on the ground is told what gets them up
While the local player is downed or in a last stand the objective row SHALL say so before any other goal, in the session's language, with the whole seconds left (a second begun counts), in the kit's yellow: with a teammate standing who could come, "En el suelo: pide agua · 72 s" ("You're down: ask for water · 72 s"); with nobody who could come and something in the bag that would stand the player up now, "En el suelo: tómate algo · 9 s" ("You're down: drink something · 9 s"); with nobody and nothing that would, "En el suelo y sin agua limpia · 9 s" ("Down, with no clean water · 9 s"), also with rum or dirty water in the bag; on a crossing, where nobody drinks, "Sin fuerzas: aguanta hasta tierra · 60 s" ("Out of strength: hold on till land · 60 s"); across already, while the others are still to land, "Llegaste, pero no te puedes parar" ("You made it, but you can't stand up"), with no seconds ("A friend down across the sea"). Something that would stand them up is an item whose reviving use the host would accept this moment, so a coconut counts only with a blade. The dead and captives read no such line. Every line fits the row. With exactly 1 player, offline, the lines are those of nobody who could come.

#### Scenario: Alone with water in the bag
- **GIVEN** a solo player, offline, on land on run 1 with driftwood and a rain cup in the bag
- **WHEN** their health reaches 0
- **THEN** the row reads "En el suelo: tómate algo · 12 s" in yellow, and after they drink and stand it is the usual goal in its usual colour

#### Scenario: Alone with nothing
- **GIVEN** a solo player, offline, with only driftwood
- **WHEN** their health reaches 0
- **THEN** the row reads "En el suelo y sin agua limpia · 12 s"

#### Scenario: A coconut and no blade
- **GIVEN** a solo player in a last stand with a coconut and nothing that opens it
- **THEN** the row says there is no clean water; with a knife in the bag too, it says to drink

#### Scenario: A friend stands
- **GIVEN** two players on an island, the local one downed and the other standing
- **THEN** the row reads "En el suelo: pide agua · 90 s"

#### Scenario: Across on the ground
- **GIVEN** two friends, one of whom landed on the ground while the other is still to come
- **THEN** the first one's row reads "Llegaste, pero no te puedes parar", with no seconds, and once the other lands "En el suelo: pide agua" with the seconds that were left

### Requirement: A friend down across the sea
On a crossing, while another player is downed and off the island, the goal row of a player on their feet out there SHALL name the one with the least time left, with their seconds, and say that they need water on landing ("Al llegar, agua pa' Papo · 60 s"), in the color of a warning. A player whose crossing ended with them on the ground SHALL read "Llegaste, pero no te puedes parar", with no seconds, since the count stands still until the others land; not one the patrol took. As that crossing ends, every living player still on the island SHALL read once that they made it and that clean water is to be brought. On the final crossing nobody is told to bring water or to land with it: the run ends ashore. With exactly 1 player, offline, none of it is ever shown.

#### Scenario: Down on the same raft
- **GIVEN** Yuni on her feet and Papo down with 60 s left, on one raft
- **THEN** her row reads "Al llegar, agua pa' Papo · 60 s", and his that he is to hold on till land

#### Scenario: Yuni lands first
- **GIVEN** Maikel on the second island, and Yuni on the ground as her crossing ends
- **THEN** he reads "Yuni llegó a la otra orilla, pero no se puede parar: lleva agua limpia.", and her row "Llegaste, pero no te puedes parar"

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, on a crossing
- **THEN** the row reads "Aguanta hasta tierra"

### Requirement: Friends who rest say so
While teammates rest and the local player is on their feet and free to rest, the hint row SHALL read how many of the party rest and how to join them, or what is missing where they stand (shade, a fire, a roof in the hurricane). In a party of two it SHALL name the friend who rests in place of the count ("Papo descansa. [R] y el tiempo vuela"); one at the dominoes table does not rest and is counted. It SHALL say that time flies only to the last one up, whose rest makes it so; to the others it says how to join. While teammates only take a siesta, a player who cannot take one there reads nothing. A resting player whose party has one player up reads that player's name after the count. Solo shows none of it.

#### Scenario: One waits, one works
- **GIVEN** a host and a client by day, on an island that has a roof, beside a raft that waits for the dark, the client resting in shade
- **WHEN** the host's player stands in shade, then in the sun
- **THEN** the host reads the client's name and "descansa. [R] y el tiempo vuela", then the name and "descansa. [R] bajo techo", and the client reads "1 de 2 descansando. Falta" and the host's name

#### Scenario: One of three rests
- **GIVEN** three players by day beside a raft that waits for the dark, one of them resting in shade
- **WHEN** a second one stands in shade, and then lies down
- **THEN** the second reads "1 de 3 descansan. [R] pa' sumarte", and then the third, in shade, "2 de 3 descansan. [R] y el tiempo vuela"

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, in shade beside a raft that waits for the dark
- **WHEN** they stand, then lie down
- **THEN** the hint reads "[R] Esperar la noche", and no count or name shows over their closed eyes

### Requirement: Heat where there is no shade
On an island with no roof ("Where the island has its shade") a player's spoken lines for Calor and sunstroke SHALL name the water as the way to cool down, and SHALL NOT send them to a roof, under a norte's grey sky as well, also where roots, the beached car or a pit give shade; those for a burn, and for Calor while they bleed, do the same only where no cell gives shade. As soon as there is a roof the usual lines are said. While the player bleeds their Calor lines name the cut first, and the water only for after it is closed (survival-meters "Heat under a grey sky, and with a wound"). A burn told by night, a plant's burn and one whose cure is in the bag keep their own words (survival-meters "A burn is said"). A speaker with their own set of lines keeps it. The same with exactly 1 player, offline.

#### Scenario: Solo on the last bar at noon
- **GIVEN** exactly 1 offline player on the last bar, which has no roof
- **WHEN** their Calor rises past 50
- **THEN** their character says a line that names the water

#### Scenario: A roof goes up
- **GIVEN** the same player, with a roof now over one cell of the bar
- **WHEN** their Calor rises past 75
- **THEN** one of the usual lines is said

#### Scenario: Solo on the last bar, bleeding
- **GIVEN** exactly 1 offline player on the last bar, which has no roof, with an open cut
- **WHEN** their Calor rises past 50
- **THEN** their character says to see to the cut first, and sends nobody to a roof or to shade

#### Scenario: Solo, only roots
- **GIVEN** exactly 1 offline player on an island whose only shade is its mangroves
- **WHEN** their Calor rises past 50
- **THEN** their character says a line that names the water and no roof to go to

## ADDED Requirements

### Requirement: Where the island has its shade
A line that sends a player out of the sun to rest (the two hints beside "Rest button and hint", the two refusals of a siesta and of a wait in the sun, and the line that says how to join a friend who rests) SHALL name what gives the island its shade: a roof wherever the island has one, a ship's deck and one dressed on bare rock included ("bajo techo", "busca un techo"); with no roof, its mangroves, the tarp hung among them included ("entre los mangles"); with neither, the beached almendrón ("junto al almendrón"), and then the pit somebody dug, while the sea has not taken it ("en el hueco"). Where the island has no shade at all no hint SHALL be shown, and the refusal SHALL say that there is no roof there ("y aquí no hay ni un techo") and send nobody to look for one. It reads the ground of the player's own screen and changes no rule of who may rest where.

#### Scenario: Solo, among the mangroves
- **GIVEN** exactly 1 player, offline, worn out in the sun at siesta time on a mangrove island with no roof
- **WHEN** they stand there, press rest, and then stand on the roots
- **THEN** the hint reads "Pa' una siesta, [R] entre los mangles", the refusal "Al sol no hay siesta: métete entre los mangles.", and on the roots they lie down

#### Scenario: Solo, no shade at all
- **GIVEN** exactly 1 player, offline, at siesta time on the last bar
- **WHEN** they press rest
- **THEN** they read "Al sol no hay siesta, y aquí no hay ni un techo."; with a pit dug, "métete en el hueco", until the sea takes the pit

### Requirement: Food and drink are for before and after the crossing
The jobs that send free hands for drinks and for food SHALL say that they are had before setting off and carried for when the player lands, and never that they are for the trip: at sea nobody drinks, and nobody eats what they carry; only the pot of a stove that sailed lit feeds the riders (crossing "Eating from the pot at sea"). On the last island, where landing ends the run, they SHALL say only the first half.

#### Scenario: Solo, waiting for the dark
- **GIVEN** exactly 1 player, offline, by day with the raft built and nothing to drink
- **WHEN** they wait on their feet
- **THEN** the job tells them to drink before they set off and to take some for the landing; on the last island, only to drink before they set off
