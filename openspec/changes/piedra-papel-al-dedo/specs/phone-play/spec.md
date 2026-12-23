## ADDED Requirements

### Requirement: Rock, paper, scissors on the glass
While a player on a phone chooses a hand, the hand, use and give buttons SHALL be on the glass and lit, and each SHALL choose the hand the line on screen names beside its picture. Beside a friend ashore the give button SHALL be bright with an empty hand too.

#### Scenario: A phone and a computer
- **GIVEN** a player on a phone beside one on a computer, with an empty slot selected
- **WHEN** the phone's player taps give, the other takes the dare, and the phone's player taps use
- **THEN** the phone's player shows paper on both screens

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline
- **WHEN** they play a run on a phone
- **THEN** the three buttons never light, and give is dim with an empty hand
