## ADDED Requirements

### Requirement: A phone keeps the game's log
On a phone the game SHALL keep its log and the trail of the run as on a computer, and the trail SHALL name the phone's model. A session SHALL count as a crash only when it ended with the game in sight. One that the phone ended out of sight SHALL NOT.

#### Scenario: Ended out of sight
- **GIVEN** exactly 1 player, offline, in a run on a phone
- **WHEN** they leave for another program, the phone ends the game, and they open it again
- **THEN** the title says nothing of a crash

#### Scenario: It dies in the middle of a run
- **GIVEN** a player alone who took a call, came back and went on playing
- **WHEN** the game dies in sight and is opened again
- **THEN** the title says once that it closed suddenly, and "Contar un fallo" holds that session's log

### Requirement: Telling of a fault from a phone
On a phone "Contar un fallo" SHALL take the whole picture, in the large letters, with its text moving under a finger and its buttons at least 32 pixels high. Its button SHALL open the phone's menu to send the text with, and copy it too. The window SHALL say that it is copied.

#### Scenario: By WhatsApp
- **GIVEN** 1 player on a phone, in a run that will not go on
- **WHEN** they open the run menu, Ajustes and "Contar un fallo", and tap "Mandar"
- **THEN** the phone asks what to send it with, and the whole text goes

#### Scenario: Nothing to send with
- **WHEN** the phone has no program that takes a text
- **THEN** the text is copied, and the window says where to paste it
