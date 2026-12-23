## MODIFIED Requirements

### Requirement: Rest button and hint
The input map SHALL have a `rest` action (R on the keyboard, the right stick's button on a gamepad), listed on the Controles card as "Descansar, dormir" with its current bindings. While this peer's own player is on their feet and a rest would be accepted where they stand (by the rules a peer can read: the hour, the ground, the shade, a lit fire or a roof), the screen shows the standing hint "[R] Echar una siesta", "[R] Esperar la noche" or "[R] Acostarte a dormir" (the siesta and the sleep followed by the energy they give now, "(+60 de energía)", when there is any to gain: survival-meters "What a night's sleep pays is said") with the button's label for the device in use; within `wait_hint_tiles` (6) of a ready raft that waits for the dark, a player in the sun reads "Pa' esperar la noche, [R] bajo techo" (a palm's shadow is no shade by the rules); a player awake at night with nowhere to sleep reads "Fogatica y [R] al lado: la noche vuela" once a night, for `night_tip_s` (10) after `night_tip_after_s` (8) of it, while at least `night_tip_left_s` (90) of night is left, the island's raft is not built, no threat is known and no friend is out on a crossing; with more than one living player on the island it reads "Fogatica y [R] to's: la noche vuela" ("Small fire, everyone [R]: the night flies"), since the night flies only when all of them lie down; otherwise no hint. A line too wide for the room beside the meters window goes under it. A solo player sees the same hint.

#### Scenario: The hint follows the place
- **GIVEN** one offline player at 12:40 with energy 40
- **WHEN** they stand in shade, then in the sun, then at night by a lit fire, then the fire goes out
- **THEN** the hint reads "[R] Echar una siesta (+28 de energía)", nothing, "[R] Acostarte a dormir (+60 de energía)", nothing

#### Scenario: Solo, told how the night goes by
- **GIVEN** one offline player on their feet at nightfall, with no fire or roof near and the raft not built
- **WHEN** 9 s pass, then 10 more
- **THEN** the strip reads "Fogatica y [R] al lado: la noche vuela", then nothing for the rest of that night

#### Scenario: Two friends, told how the night goes by
- **GIVEN** a host and a client on their feet at nightfall, with no fire or roof near and the raft not built
- **WHEN** 9 s pass
- **THEN** both read "Fogatica y [R] to's: la noche vuela"; with the friend out at sea instead, the one ashore reads nothing

### Requirement: Friends who rest say so
While teammates rest and the local player is on their feet and free to rest, the hint row SHALL read how many of the party rest and how to join them, or what is missing where they stand (shade, a fire, a roof in the hurricane). It SHALL say that time flies only to the last one up, whose rest makes it so; to the others it says how to join. While teammates only take a siesta, a player who cannot take one there reads nothing. A resting player whose party has one player up reads that player's name after the count. Solo shows none of it.

#### Scenario: One waits, one works
- **GIVEN** a host and a client by day beside a raft that waits for the dark, the client resting in shade
- **WHEN** the host's player stands in shade, then in the sun
- **THEN** the host reads "1 de 2 descansan. [R] y el tiempo vuela", then "1 de 2 descansan. [R] a la sombra", and the client reads "1 de 2 descansando. Falta" and the host's name

#### Scenario: One of three rests
- **GIVEN** three players by day beside a raft that waits for the dark, one of them resting in shade
- **WHEN** a second one stands in shade, and then lies down
- **THEN** the second reads "1 de 3 descansan. [R] pa' sumarte", and then the third, in shade, "2 de 3 descansan. [R] y el tiempo vuela"

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, in shade beside a raft that waits for the dark
- **WHEN** they stand, then lie down
- **THEN** the hint reads "[R] Esperar la noche", and no count or name shows over their closed eyes
