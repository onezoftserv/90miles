## ADDED Requirements

### Requirement: What was in the box
In a run with El encargo the last page SHALL say what was in the box: one of six things, each as likely, by the run's number alone, so a party reads the same thing and so does everybody on the same day's trip. Each SHALL be told in one of three ways. **Dry**: it came ashore with the party and never got to an island by itself. **Wet**: it came ashore with the party and got to an island by itself at least once. **By itself**: the party landed and the box did not; it went on, and the line says where it got to. Every one of the eighteen SHALL say what was in the box, and none SHALL leave the clucking unexplained. The host SHALL set which one it is before any peer is told that they landed. A run that does not land, or that ends with the family on the storm key, SHALL say nothing of what was in it: not on the last page, nor on the summary, nor in the libreta. Nobody in any of the lines comes to harm. A run without El encargo SHALL have no line of a box. With exactly 1 player, offline, the same.

#### Scenario: Solo, all the way
- **GIVEN** one offline player whose box rode all six crossings, on a number that deals `tia`
- **WHEN** they land
- **THEN** the credits say "En la caja iba tu tía. Lo que cacareaba era ella, dándole quejas de ti a tu primo por teléfono.", and the summary gives the stamp ENTREGADO

#### Scenario: Solo, it came and went
- **GIVEN** one offline player whose box a swell took on the way to island 3 and who has it on the raft at the end
- **WHEN** they land
- **THEN** the line is the wet one, and the stamp is given

#### Scenario: Solo, without it
- **GIVEN** one offline player who lands with the raft whole and the box swept off it on the last crossing
- **WHEN** the ending plays and the summary shows
- **THEN** the line is the one of a box that went on by itself, no stamp is given, and the totals say "Medidas: El encargo (sin la caja)."

#### Scenario: Solo, drowned at mile 52
- **GIVEN** one offline player who dies with the box beside the raft
- **WHEN** the summary shows
- **THEN** nothing says what was in it

#### Scenario: Solo, no such medida
- **GIVEN** one offline player who lands in a run with none
- **WHEN** the last page is read
- **THEN** it has no line of any box

#### Scenario: The same for everybody
- **GIVEN** a host and two guests who land
- **WHEN** each reads their last page, one of them in English
- **THEN** the three read of the same thing, told in the same way

#### Scenario: Solo, one in six
- **GIVEN** 20,000 run numbers
- **WHEN** each is asked what is in the box
- **THEN** each of the six comes in 16 to 18 of 100, and the same number always answers the same
