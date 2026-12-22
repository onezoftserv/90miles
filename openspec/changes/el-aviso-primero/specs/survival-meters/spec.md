## MODIFIED Requirements

### Requirement: Speech stays sharp under the sunstroke blur
While the sunstroke blur is on the local player's screen, every speech bubble on screen (a meter voice, a quick-chat phrase, a sign, a loudhailer line), up to eight at once, SHALL be drawn unblurred: the blur leaves the bubble's plate and tail, grown by 1 px, as it is. The crossing's strip and its line row, while they show, are left sharp the same way and come first among the eight. When the blur is off, or a bubble goes, nothing is cut out. Drawing only; with exactly 1 player, offline, the same.

#### Scenario: A solo player reads the meter voice under sunstroke
- **GIVEN** a solo player, offline, with sunstroke, and a meter voice's bubble over them
- **WHEN** the screen is drawn
- **THEN** the screen is blurred except the bubble's plate and tail, which stay sharp

#### Scenario: A solo player reads the squall's call under sunstroke
- **GIVEN** a solo player at sea, offline, with sunstroke, 10 s before a squall
- **WHEN** the screen is drawn
- **THEN** the screen is blurred except the crossing's strip and "¡Amárrate, que ahí viene!", which stay sharp
