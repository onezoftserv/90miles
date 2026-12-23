## ADDED Requirements

### Requirement: A route's words are true of the route
What the game says of a way off an island (its hint, its description, the note of the place its vessel lies in, what a companion says of the crossing) SHALL hold for that route as its island lays it and its crossing runs: no weather named that the island's own sky does not bring, no more vessels, oars or pieces than the island is sure to lay, and no help promised that nobody gives. A hint MAY say what is likely as likely. Both languages SHALL say the same.

#### Scenario: Solo at the rowboat
- **GIVEN** exactly one offline player who found the rowboat
- **WHEN** they read its hint and its description
- **THEN** both say it takes two oars and that a paddle does for one

#### Scenario: Solo at a sail's hint
- **GIVEN** one offline player on Caridad's island or the wreck's, whose sky brings no trade wind of its own but after a squall
- **WHEN** they read the tarp sail's hint
- **THEN** it says the squall leaves the breeze, and to furl if another is called

#### Scenario: One board, four riders
- **GIVEN** a party of four on an island that lays one board and may lay a second
- **WHEN** they read the board's hint
- **THEN** it promises no board for each of them

#### Scenario: Ramón aboard
- **GIVEN** one offline player with Ramón along on the last island
- **WHEN** he speaks of the crossing
- **THEN** he says that the current takes you from the side and pulls less with you aboard, which is what the drift does; he neither orders a paddling that would change nothing nor offers to tell the way

## MODIFIED Requirements

### Requirement: Ride the Gulf Stream
The `gulf_stream` route SHALL be a BUILD_SITE route started by the raft itself (`game/resources/routes/gulf_stream.tres`), needing the raft built and, among those the launch takes aboard, the compass, the charts and somebody who is a Maestro or has Navegación 2: three riders may bring one each, and whoever launches need have none of them. What a player on the beach out of the raft's reach carries SHALL NOT count, and a refusal names what nobody aboard has; it is found by a player carrying the charts. The compass and the charts are read as their capabilities (STEER, NAVIGATE_STREAM), so any item with those capabilities counts for them, and a start refused for one names the tool by what it does. An island offering it SHALL lay a compass and the charts. It takes everyone the raft takes, sails the raft, lasts 40–50 s and rides the Stream's east push of 2 tiles/s (crossing "Riding a current"). The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; a lone navigator launches and stays aboard.

#### Scenario: Solo navigates the Stream
- **GIVEN** exactly one offline player with Navegación 2 on an island offering the Stream, whose next island is the coast cay, with a beached raft
- **WHEN** the player picks up the laid compass and charts, launches the raft and stays aboard
- **THEN** the Gulf Stream route starts, the drift stays 0 and they land on the coast cay with the raft beached

#### Scenario: Refused for a missing tool
- **GIVEN** exactly one offline Maestro with the charts, a beached raft and nothing that steers
- **WHEN** they start the Gulf Stream
- **THEN** nobody leaves and the refusal reads "Te falta con qué saber dónde queda el Norte (con las cartas, aguantas el rumbo)."

#### Scenario: The secret instruments never count
- **GIVEN** a player with Navegación 2 carrying the charts and the broken compass
- **WHEN** they launch the raft
- **THEN** the launch is the raft route

#### Scenario: The navigator falls in
- **GIVEN** a solo navigator aboard the Stream
- **WHEN** they are in the water for 20 s
- **THEN** the drift reaches 40 tiles and the crossing is carried past the island

#### Scenario: A crew shares what it takes
- **GIVEN** a host with the compass and a client who is a Maestro and has the charts, both beside the built raft
- **WHEN** the host launches the raft
- **THEN** the Gulf Stream route starts for both, and its course is held whoever launched it

#### Scenario: The papers stayed on the beach
- **GIVEN** the same crew with the compass's bearer out of the raft's boarding reach
- **WHEN** the other launches the raft
- **THEN** the launch is the raft route

### Requirement: The raft's variants
A launch from a built structure (the BUILD_SITE route named as its recipe: the raft) SHALL sail the first offered, discovered route from the same structure whose requirements hold for the sender or, where the route's data says any player will do, for anybody the launch takes aboard, and the raft route otherwise. Every route started from the raft SHALL leave a fresh raft site and carry the raft's locker, as the raft's own launch does. The same holds with exactly 1 player.

#### Scenario: The launch hands over
- **GIVEN** an island offering the raft and the tarp sail, the raft fitted with the sail, the trade wind blowing and the tarp sail discovered
- **WHEN** a player launches the raft
- **THEN** the tarp sail route starts, and the raft site is empty again

### Requirement: El fogón de lata
The fogón fitting SHALL give the beached raft a tin stove. A hold with one fuel and one tinder SHALL light it for the tuning's time. The pot the fitting is made with SHALL stand on it from the moment the work ends, so no second one is needed. While it burns the pot SHALL cook on it as on a fire. A player with something in hand who can light a cold stove SHALL light it with the pot on it; an empty hand, or one with nothing to light it with, SHALL be given what is in the pot and the pot back. Lighting SHALL raise smoke, but it SHALL NOT count as a lit fire. A launch SHALL take the stove and the pot on it to sea (fogon-a-bordo, crossing "The fogón goes to sea"). Every peer SHALL see it lit and the pot on it.

#### Scenario: A lone player cooks on the raft
- **GIVEN** exactly one player, offline, at a raft with the fogón, who spent their only pot on it, carrying a stick, dry grass and 2 raw fish
- **WHEN** they light it, put the fish in and cook
- **THEN** the dish is theirs, and when it burns out the pot offers its contents back

#### Scenario: Solo, what crosses
- **GIVEN** one offline player who launches with the stove lit and 2 raw fish in its pot, carrying a third
- **WHEN** they press at the stove at sea
- **THEN** they eat of the stew and the third fish stays in their bag: nothing more goes in the pot out there, as the fitting's note says
