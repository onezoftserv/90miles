## MODIFIED Requirements

### Requirement: A choice says what it costs
A set piece's choice that takes an item from the player who picks it, or their Salud, SHALL say so in its label, in both languages, and one that takes time SHALL say how many hours. The radio contest's prompt SHALL say that the call uses up the VHF radio. Solo: the same words, read by the one player who pays.

#### Scenario: Solo at the radio contest
- **GIVEN** one offline player with a VHF radio at El Loco's radio while the station is on
- **WHEN** the prompt offers the call
- **THEN** it says the radio is used up, before they press

#### Scenario: Solo at the queue
- **GIVEN** one offline player at the queue at the well
- **WHEN** they read the choices
- **THEN** cutting in says it costs Salud, and waiting says it takes 5 hours

### Requirement: The radio contest at El Loco's cave
On an on-graph island whose chain fits the radio contest's set piece (`radio_contest`: the rocky key by its chain id, in both its looks, the colony and the quarry; content-data "A set piece's place filters") and that holds the piece's POI (the radio cave), the contest SHALL stand when the piece's roll holds for that island: `chance` 0.5 on dice of its own (the run seed, the island's number in the run and the piece's id), never at run seed 0 and never before its `min_island`, so every peer knows it with no message and no other roll of the island moves. A run in which the contest was won (its choice's run flag) never stands it again.

The show SHALL air once in the stay, at the first moment its clock trigger holds (data: at night, from 30 s into the night to 150 s into it, 21:00 to 01:00) while a player is on the island (not every one put to sea, gone by a route or dead), and stay on the air for 150 s (data). A stay that lands too late in the night waits for the next night's window; a party that put to sea first never hears it. As it starts, every player on the island reads that El Loco's radio, batteries or none, has picked up a Miami station giving a prize to the first balsero who calls, and that whoever has a VHF radio should run to the cave.

While it is on the air, a player who can act (alive, on their feet, nobody's captive, on the island) and carries the VHF (`docs/ITEMS.md`, anywhere in the inventory) MAY hold interact 3 s (data) at the radio in the cave mouth (the cave's anchor, within interact reach) to call the station; the call comes before El Loco's talk beside it. The first call held to its end while that holds SHALL win: the VHF leaves the caller's inventory (its one call), every living player within 6 tiles of the caller gains 15 Ánimo, the host sets the run flag `pescador_concurso` (its line: content-data "Flag lines"; what it brings: crossing "The Miami fisherman on the Strait") and the contest's choice flag, and the show is over. When the show runs out with no call, every player on the island reads that a lady from Hialeah won it and the signal went the way it came; nothing else changes. A player off the island reads neither the opening line nor the closing one. The contest lays nothing, calls no patrol and moves nothing of the island's. Solo: the one offline player hears it, calls and gains the Ánimo alone.

#### Scenario: Solo, the call
- **GIVEN** one offline player on the rocky key (island 4) carrying the VHF, the contest's roll holding there
- **WHEN** the show is on the air and the player, at the radio, holds interact 3 s
- **THEN** the VHF is gone, the player's Ánimo is 15 higher, `pescador_concurso` is set and its line shows once, and the show is over

#### Scenario: No radio, no call
- **GIVEN** the same player carrying no VHF, at the radio while the show is on the air
- **WHEN** the prompt is read
- **THEN** no call is offered, and when the show runs out the flag is not set and the closing line shows

#### Scenario: Only at night
- **GIVEN** the contest's roll holding on the rocky key and one player on it
- **WHEN** the clock runs from the landing at noon to 20:59, and then to 21:00
- **THEN** the show is not on the air before 21:00, it is from 21:00, and it goes off the air 150 s later

#### Scenario: Too late in the night
- **GIVEN** the contest's roll holding and the party landing at 02:00
- **WHEN** the rest of that night passes
- **THEN** the show does not air that night, and airs at the next 21:00 if a player is still on the island

#### Scenario: Once a stay
- **GIVEN** a show that ran out with no call
- **WHEN** the next night's 21:00 comes on the same stay
- **THEN** it does not air again

#### Scenario: The party gone first
- **GIVEN** one offline player on the rocky key the contest's roll holds for, who puts to sea before 21:00
- **WHEN** the night's window comes
- **THEN** the show does not air and the player reads nothing of it

#### Scenario: Only the rocky key
- **GIVEN** the contest's set piece pinned to stand
- **WHEN** a reef and a rocky key are furnished as island 4
- **THEN** the rocky key has the contest and the reef has none

#### Scenario: One stay in two
- **GIVEN** 2,000 run seeds and island 4
- **WHEN** the contest's roll is read for each
- **THEN** it holds for 45 to 55% of them, and never at run seed 0

#### Scenario: Nothing else moves
- **GIVEN** one run seed with the contest pinned to stand and pinned not to stand on the rocky key
- **WHEN** the island is built and furnished
- **THEN** its rows, POIs, pick-ups, creatures and NPCs are the same
