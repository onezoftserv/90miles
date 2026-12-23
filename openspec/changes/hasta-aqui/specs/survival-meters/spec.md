## ADDED Requirements

### Requirement: Nothing left to wait for
A player downed ashore whom no other player of the run could come to ("Nobody left standing"), with nothing of their own that would stand them up, SHALL be able to end their wait by holding interact for the data's `let_go_hold_s` (1.5 s), and the hint row SHALL say so; with a promise still owed it SHALL say that the promise gets them up ("Mantén [E] y la promesa te levanta", "Hold [E] and the promise gets you up"), and it does. The button SHALL have come up since they fell. It is a real hold with "Un toque en vez de mantener la tecla" too: a tap never ends anybody's wait. On a phone the button it names SHALL be bright. On a crossing, or held on the next shore, nobody is offered it. The host checks both conditions when it is asked, and the seconds run out as if they had passed; the other players' seconds stay as they are. With exactly 1 player there is no such wait: they get the solo last stand, whose 12 s the button does not shorten.

#### Scenario: Two on the ground with nothing to drink
- **GIVEN** two players downed on an island with no reviving cup
- **WHEN** one lets go of interact and holds it for 1.5 s
- **THEN** that one's wait is over and the other's goes on

#### Scenario: Somebody may still come
- **GIVEN** a downed player whose teammate stands
- **WHEN** they hold interact
- **THEN** nothing changes

#### Scenario: Solo
- **GIVEN** exactly one player, offline, in a last stand with 12 s left
- **WHEN** they hold interact for 3 s
- **THEN** the hold takes nothing from their seconds

#### Scenario: On the raft
- **GIVEN** two players on a crossing, one of them down with no drink
- **THEN** the hint row is empty and holding interact does nothing: the shore ends that wait

#### Scenario: A promise still owed
- **GIVEN** two players downed ashore with no drink, one of them owed the Virgencita's promise
- **WHEN** that one holds interact for 1.5 s
- **THEN** the row had said that the promise gets them up, and they stand
