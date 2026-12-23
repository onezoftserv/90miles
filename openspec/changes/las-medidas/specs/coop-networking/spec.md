## ADDED Requirements

### Requirement: The host's medidas
In a party only the host SHALL pick the medidas, in the lobby, before the trip starts, and only the host needs to have them open. When the window closes with another set than the one the lobby had, the lobby SHALL be made again on the connections there are, once and not at each tick, as "The party's clave" does with a number: nobody joins again and each keeps their name, seat, oficio and look. The host SHALL tell everybody in the lobby, and whoever joins it later, which medidas the trip has, beside its kind, its date and its number. Every lobby SHALL show one row for each, its name and its plain line, and the row SHALL be a button that opens the window to read only, so nobody sets out without a way of knowing what they are getting into. The window that picks SHALL change nothing else of the lobby, a code among it, nor a code what was ticked. The run's medidas SHALL go with the rest of the world's state to whoever joins or comes back, in time for their island to be built by them. The players' bodies are there before that word comes: whatever of them was measured as they were made (the slots of a bag) SHALL be measured again at that moment, for every body on that screen. A message about them from anybody but the host SHALL be ignored, names this copy does not know SHALL be left out (only a broken message has any: two copies meet only when both know every medida of the newer one), and a set SHALL be cut down as "How many, and which together" says. Each player's own profile counts the stamp. Alone there is nobody to tell.

#### Scenario: Three in a lobby
- **GIVEN** a host, Papo and Dayana in a lobby
- **WHEN** the host ticks two medidas and closes the window
- **THEN** the three lobbies are made again once, with the same three in the same seats and the code there was, and each shows two rows with the names and the plain lines, which a guest can open to read

#### Scenario: A guest's bag
- **GIVEN** a host's trip with a medida that changes the size of the bag
- **WHEN** a friend joins it on island 3
- **THEN** their bag has on their screen the slots it has on the host's

#### Scenario: Back from a bad line
- **GIVEN** a guest whose game went back to the title when the line fell, so that its numbers are the usual ones again
- **WHEN** they come back to the same run
- **THEN** the medidas are in force on their copy before their island shows

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** a trip with medidas starts
- **THEN** nothing is sent, and they are in force from the first moment
