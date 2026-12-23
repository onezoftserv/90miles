## ADDED Requirements

### Requirement: A joke has one owner
A line that a person says SHALL be theirs: two people SHALL NOT end a line on the same four words, in Spanish or in English, unless the words are everyday ones (an order, a request, a year, a place) or belong to two crews of one trade; each exception is listed with its reason. A person MAY come back to a joke of their own.

What a line says SHALL be true under the conditions it is said: nobody SHALL offer shade at a place that has none, and what a second capture in the same run says of the first SHALL NOT put days or weeks between them. A word a person uses to address others SHALL keep to that person's voice as `docs/CHARACTERS.md` gives it. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, two people end on the same words
- **GIVEN** every line a lone player can hear in every talk
- **WHEN** a new line of one person ends on the same four words as a line of another
- **THEN** the check names both, unless the words are listed with a reason

#### Scenario: Solo, caught twice in one run
- **GIVEN** a lone player caught for the second time in the same run
- **WHEN** Rodríguez opens the scene, in any of its ways
- **THEN** he speaks of the first capture as something of today

#### Scenario: Solo, the lady of the cay in the heat
- **GIVEN** a lone player who talks with the lady of the cay beside her palm, on a day of heat
- **WHEN** she says what to do about the sun
- **THEN** every way sends them under a roof, and none to the shade beside her
