## ADDED Requirements

### Requirement: Going on without waiting
When at least one player waits alive on the next shore and every living player still on the island reads "En la luna" (ui-shell "Teammate state word"), any of those who wait MAY ask the host to go on. It SHALL NOT be offered while one of those ashore has no signal, is disconnected, or is on a route, nor while a call is already on. The host SHALL then call the ones ashore for 30 s, counted by each one's own copy of the game from when the call shows there. Any key, button, touch or move of the mouse of theirs, in any window, SHALL stop the call for everybody. Only when the copy of every called player has said that nobody answered SHALL the party go on: each called player lands with the rest, alive, with what they carry and their meters as they were, and the companions who would cross with the last player come too. Nobody else can say it for them, and a word that comes sooner than the time allows is not believed. With no word from them 8 s past the time, or when what allowed the call is no longer so, the call SHALL end with nothing changed. Solo: nobody waits, so nothing is offered, asked or sent.

#### Scenario: Nobody answers
- **GIVEN** Yuni and chela on the next shore, and Papo ashore reading "En la luna" with 2 rope and thirst 41
- **WHEN** chela asks to go on and nobody touches Papo's computer for 30 s
- **THEN** the three land on the next island, Papo alive with his 2 rope and his thirst

#### Scenario: He was only at the door
- **GIVEN** the same call
- **WHEN** Papo presses any key at second 29
- **THEN** the call ends on every screen, Papo is still on the island, and there is no more offer

#### Scenario: A friend with a bad line
- **GIVEN** the same call, and Papo's line cut for 8 s at second 20
- **WHEN** Papo presses a key at second 25
- **THEN** he is not taken along: the call ends when his line is back

#### Scenario: A line that does not come back
- **GIVEN** the same call and no word from Papo's copy
- **WHEN** 38 s have passed on the host
- **THEN** the call ends and Papo is where he was

#### Scenario: Alone
- **GIVEN** exactly one player, offline, who has touched nothing for an hour
- **WHEN** the island is looked at
- **THEN** nobody is called and nobody is moved
