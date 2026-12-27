## MODIFIED Requirements

### Requirement: A place behind the beach
A run that lands SHALL land in one of the places the game knows: at first the golf course, the marina, the coffee window and the dog beach. The run's number SHALL deal three of them, all different, for the left, straight ahead and the right, from dice of their own, so nothing else that number brings moves; the run lands at the one whose light its vessel took (`crossing`, "Three lights on the coast"), and at the one straight ahead when nothing was chosen or it was towed. Each place SHALL have two scenes: the first the first time the host lands there and every other time after, the second in between, by the host's own count ("The places you know"). The first vessel to settle its light with somebody of hers alive, or to touch land so where there were none, decides for the whole party.

The four scenes that land (*Todos*, *Los que llegamos*, *Solo*, *El Niño*) SHALL have a `place` slot, filled with the three pages of `lines.md` for that place: what is behind the sand, and the two of the dealt scene. It SHALL stand, so that the shore is always touched first and no place falls on a loss or on a call home: in *Todos* and *El Niño* after the piling's epilogue line and before Rodríguez's; in *Los que llegamos* after the vessel's page and before the pier's; in *Solo* after the wet sand and before the telephone. No other page of an ending SHALL change, but for the third telling of *Solo*'s wet sand, which stays on the beach, and no page SHALL be lost. A place's pages SHALL name nobody aboard, and their narrator says no number of those who arrived and speaks to nobody, so the same are true for one and for a full raft. With no place known the slot adds no page. Where this player, by their own book, had never landed at the place it tells ("The places you know"), neither Esc nor a gamepad's B SHALL leave the card, nor the hint offer it, before the last of the place's pages is written; from there on, and at a place they know, they do what "The landing card" says (its one exception). *Devuelto* and *Los que se quedan* have no place. A place is no ending: it changes neither which ending is picked, nor its music, nor the count of endings read. A new place SHALL be a dialogue file, a picture file and its name in the list. With exactly 1 player, offline, everything is the same.

#### Scenario: Solo, somebody on the grass
- **GIVEN** one offline player whose number deals the golf course ahead and its first scene
- **WHEN** they land with nobody
- **THEN** *Solo* reads its title, the raft, the loss if there was one, the wet sand, then the grass without a cow, the man in the cart and his answer, and then the telephone, the call home and the rest as before

#### Scenario: Solo, the same place again
- **GIVEN** one offline player who has landed once at the marina, and a number that deals it ahead
- **WHEN** they land there again, and then a third time
- **THEN** the second time they are asked for their port of departure, and the third they are charged by the foot as the first

#### Scenario: Solo, a known ending at a new place
- **GIVEN** one offline player who has read *Solo* and has never landed at the marina
- **WHEN** they land there alone and press Esc on the title
- **THEN** nothing happens and no button is offered to leave, until the last page of the marina is written: then Esc leaves for the summary; and the next time they land there it leaves from the title

#### Scenario: Solo, towed in
- **GIVEN** one offline player whose number deals the dog beach ahead and who called the fisherman on the radio
- **WHEN** he tows them across and they land
- **THEN** the place is the dog beach

#### Scenario: El Niño calls first
- **GIVEN** a party of two who land with Yunior after losing Papo
- **WHEN** *El Niño* plays
- **THEN** Yunior is the first on the sand, saves a place in line for whoever is missing, asks for a telephone and calls his mother; then the place's three pages come, and he closes with his credits as before

#### Scenario: Solo, sent home
- **GIVEN** one offline player whose raft the cutter rams on the last crossing
- **WHEN** *Devuelto* plays
- **THEN** no place is told and none is kept

#### Scenario: Solo, the raft came apart on the reef
- **GIVEN** one offline player who swims the last stretch
- **WHEN** they land alive
- **THEN** they land in the place whose light they had taken, and none of its pages speaks of a raft

#### Scenario: Solo, the light on the left
- **GIVEN** one offline player whose number deals the golf course to the left
- **WHEN** they paddle for that light and land
- **THEN** the three pages are the golf course's, over its picture
