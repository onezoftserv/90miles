## ADDED Requirements

### Requirement: Nothing left to wait for
A player downed ashore whom no other player of the run could come to ("Nobody left standing"), with nothing of their own that would stand them up, SHALL be able to end their wait by holding interact for the data's `let_go_hold_s` (1.5 s), and the hint row SHALL say so. The button SHALL have come up since they fell. The host checks both conditions when it is asked, and the seconds run out as if they had passed; the other players' seconds stay as they are. With exactly 1 player there is no such wait: they get the solo last stand, whose 12 s the button does not shorten.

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
