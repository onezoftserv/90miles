## MODIFIED Requirements

### Requirement: Friends who rest say so
While teammates rest and the local player is on their feet and free to rest, the hint row SHALL read how many of the party rest and how to join them, or what is missing where they stand (shade, a fire, a roof in the hurricane). In a party of two it SHALL name the friend who rests in place of the count ("Papo descansa. [R] y el tiempo vuela"); one at the dominoes table does not rest and is counted. It SHALL say that time flies only to the last one up, whose rest makes it so; to the others it says how to join. While teammates only take a siesta, a player who cannot take one there reads nothing. A resting player whose party has one player up reads that player's name after the count. Solo shows none of it.

#### Scenario: One waits, one works
- **GIVEN** a host and a client by day beside a raft that waits for the dark, the client resting in shade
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

### Requirement: Teammate state word
In co-op, a teammate's row SHALL end with one state word, the first that applies: "Murió" when dead, "Sin conexión" while disconnected with their body waiting, "Cayó" when downed, "Preso" while the coast guard has them, on the island or rowed away (followed by the seconds left, "Preso 54 s", while they wait to be set ashore again), "Sin señal" while silent (coop-networking "A silent teammate is said"), "Descansa" while they lie down to rest (not at the dominoes table), "En la luna" while they have done nothing at all for 90 s, "En la mar" while they are on a crossing the reader is not on, "Ya cruzó" once they are across while the reader has not left the island, else none. Nothing at all is no step, nothing done with the hands or the bag, no phrase, no pointing, and no key, button, touch or move of the mouse in any window, the libreta and the menus too; asleep, on the ground, held by the guard, on a crossing, hidden while a squad or a raid is about, or under a roof or in a dry pit while the hurricane blows, it does not count. "Sin conexión", "Sin señal", "Descansa", "En la luna", "En la mar" and "Ya cruzó" are grey. Every peer, a later joiner included, reads the same word for a teammate, but for the last two, which say where the teammate is from where the reader is: friends on one crossing read neither of each other. Solo has no teammate rows.

#### Scenario: A dropped teammate on a client
- **GIVEN** a host and two clients, Dayana and Papo, in a run
- **WHEN** Papo's client disconnects
- **THEN** Papo's row reads "Sin conexión" on the host's HUD and on Dayana's, not "Cayó"

#### Scenario: A late joiner sees the same word
- **GIVEN** Papo's client disconnected and his body waits on the sandbar
- **WHEN** another client joins the run during his 90 s
- **THEN** Papo's row on the joiner's HUD reads "Sin conexión"

#### Scenario: Back from a drop
- **GIVEN** Papo's client disconnected and Dayana's HUD shows his row as "Sin conexión"
- **WHEN** Papo joins again within 90 s from the same install
- **THEN** Papo's row on Dayana's HUD and on the host's shows no state word, and if his meters had him downed it reads "Cayó"

#### Scenario: Dead comes first
- **GIVEN** Papo's client disconnected and his body waits
- **WHEN** his meters kill him before he is removed
- **THEN** his row reads "Murió" on every peer

#### Scenario: Solo has no rows
- **GIVEN** a solo run, offline
- **WHEN** the HUD is shown
- **THEN** there is no teammate row and no state word anywhere

#### Scenario: A silent teammate
- **GIVEN** Papo's connection still open
- **WHEN** nothing has come from his game for 2 seconds
- **THEN** his row reads "Sin señal" on every other player's HUD until he is heard or given up

#### Scenario: A teammate lies down
- **GIVEN** a host and a client on an island
- **WHEN** the client's player lies down to rest, then gets up
- **THEN** their row on the host reads "Descansa", then nothing

#### Scenario: A friend rowed away
- **GIVEN** a host and a client on an island, and the coast guard has just rowed the client's player away
- **WHEN** the host looks at the crew list
- **THEN** the client's row reads "Preso" and the seconds until they are set ashore again, in the alert red, and nothing once they are back

#### Scenario: Away from the keyboard
- **GIVEN** three friends on an island
- **WHEN** Papo touches nothing for 90 s, and then takes a step
- **THEN** his row reads "En la luna" on the other two screens, then nothing

#### Scenario: Standing still on purpose
- **GIVEN** a friend on watch at the bow for 120 s, and another hidden in the brush for 120 s while a squad searches
- **WHEN** the others look at the crew list
- **THEN** neither reads "En la luna"

#### Scenario: Reading the libreta
- **GIVEN** a friend who turns a page of the libreta every 30 s for five minutes
- **WHEN** the others look at the crew list
- **THEN** their row has no state word

#### Scenario: The party parts
- **GIVEN** Yuni and Papo on an island
- **WHEN** Yuni leaves without him, and then her crossing ends while he is still there
- **THEN** her row on his HUD reads "En la mar" from the moment she leaves, then "Ya cruzó", and his row on hers reads neither

#### Scenario: Aboard together
- **GIVEN** three friends, two of whom left on one raft
- **WHEN** each looks at the crew list
- **THEN** the one ashore reads "En la mar" beside both, and the two aboard read it beside nobody

### Requirement: Telling the hurricane
On the storm key each peer's HUD SHALL tell the hurricane from the synced weather: while it is warned the weather window reads "Ciclón" with the time left before it comes in (minutes and seconds), and while it blows "Ciclón" with a boss bar of the time it has left; this peer's own player says a line in a bubble only this peer sees when the hurricane is warned (on landing), when it comes in and when it passes (or, with no standing player of its own, the notice row shows the line's short hint). A player who joins or comes back while it is still on its way SHALL say the warning too, for there is time to heed it; one who comes while it blows, or after, is not told what already came. A refused launch shows the line that nothing leaves until the hurricane passes. Drawing only: nothing is sent for it. With exactly 1 player, offline, the lone player's HUD tells the same.

#### Scenario: Solo reads the countdown
- **GIVEN** one offline player 30 s after landing on the storm key
- **WHEN** the HUD is drawn
- **THEN** the weather window reads "Ciclón 2:00" and the player said the warning line once

#### Scenario: The storm's bar
- **GIVEN** one offline player 60 s into the hurricane
- **WHEN** the HUD is drawn
- **THEN** a boss bar named "El ciclón" stands three quarters full

#### Scenario: Joining before it comes
- **GIVEN** a host on the storm key with the hurricane warned
- **WHEN** a client's HUD comes up there before it breaks
- **THEN** the client's player says the warning line once, and with the hurricane already blowing it is not said

## ADDED Requirements

### Requirement: Who left is read by whoever stays
When some of the party leave the island by any route, every living player still on it SHALL read once who left, by name, on their own screen. Where the raft left and the sea brought the wood of another, the note about it names them ("The sea brings what the next raft needs" of `island-generation`); where one friend left and a fork lies ahead, the line about the heading does ("Who is told that the heading is set" of `journey`); in every other case, whatever they left in, the notice row reads "Yuni se fue sin ti.", or "Yuni y chela se fueron sin ti." That row SHALL not add to either of those two when they name the same players, but for a player who sleeps, whose eyes the departure closes over the raft's note: they SHALL read the row's line once they are up. An alert on show that is said only once SHALL be read before it. The warning that they are about to go SHALL leave the row as they go. Whoever left, the dead, whoever is off the island and whoever joins later read none of it. Solo: nobody is ever left behind, and nothing is read.

#### Scenario: Left by another way
- **GIVEN** Yuni and Papo on an island with no fork ahead
- **WHEN** Yuni swims away without him
- **THEN** Papo reads "Yuni se fue sin ti." once, and Yuni nothing

#### Scenario: Left by the raft
- **GIVEN** the same two on an island that lays the wood of a raft
- **WHEN** Yuni leaves on the raft
- **THEN** Papo reads the note that says that Yuni took it, and no other line says that Yuni left

#### Scenario: Asleep as the raft leaves
- **GIVEN** the same two on that island, Papo asleep by a fire and Yuni up
- **WHEN** Yuni leaves on the raft, Papo's eyes close and he gets up later
- **THEN** he reads "Yuni se fue sin ti."

#### Scenario: Under an alert
- **GIVEN** the same two on an island with no fork ahead, and the raid's line on Papo's row
- **WHEN** Yuni swims away without him
- **THEN** he reads the raid's line for all its time, and then "Yuni se fue sin ti."

#### Scenario: The raft where no wood is laid
- **GIVEN** the same two on the last bar, which lays no raft's materials
- **WHEN** Yuni leaves on the raft
- **THEN** Papo reads "Yuni se fue sin ti."

#### Scenario: With a fork ahead
- **GIVEN** the same two on an island with a fork ahead
- **WHEN** Yuni leaves by a route that is not the raft
- **THEN** Papo reads "Yuni ya salió pa'" and the island, that the heading does not change, and no other line says that Yuni left

#### Scenario: Two leave at once
- **GIVEN** three friends on an island
- **WHEN** Yuni and chela leave together by a route that is not the raft
- **THEN** Papo reads "Yuni y chela se fueron sin ti."

#### Scenario: Solo leaves nobody
- **GIVEN** exactly one player, offline
- **WHEN** they leave the island by any route
- **THEN** no line says that anybody left without anybody
