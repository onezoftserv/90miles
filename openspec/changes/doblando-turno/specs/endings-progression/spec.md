## ADDED Requirements

### Requirement: The cap at another hotel
When a run lands at the hotel pool in its first scene and somebody who lands wears the hotel's cap, the first page of that scene SHALL be the one of `lines.md` with the cap, before the wristband's ("The wristband at another hotel"), and the second stays as it is. With exactly 1 player, offline, the same.

#### Scenario: Solo, a colleague
- **GIVEN** one offline player who lands at the hotel pool for the first time with the cap on and a wristband in the bag
- **WHEN** the ending plays
- **THEN** the man with the towels takes them for a colleague and hands over half the tower

## MODIFIED Requirements

### Requirement: The wristband at another hotel
When a run lands at the hotel pool in its first scene ("A place behind the beach") and somebody who lands has a wristband on or in the bag, and nobody who lands wears the hotel's cap ("The cap at another hotel"), the first page of that scene SHALL be the one of `lines.md` with the wristband, and the second stays as it is. It changes nothing else, and nobody is named. With exactly 1 player, offline, the same.

#### Scenario: Solo, one more time
- **GIVEN** one offline player who took a wristband on island 2 and lands at the hotel pool for the first time
- **WHEN** the ending plays
- **THEN** the man with the towels is shown a paper wristband from another hotel, and then asks about the view

### Requirement: The hotel on the last page
When a run ends that landed at the hotel, its last page SHALL have one line more, a guest's review: one for a party that was never walked out, one for a party of which somebody was, once (flag `hotel:paseo`), and one for more than once (`hotel:paseos`); a party of which nobody was walked out and whose raft was signed for (`hotel:firmada`) has one of its own, about the boat that is still to be returned; and before that one, a party whose players did three errands or more between them (flag `hotel:turno`) and of which nobody was walked out has the staff's; the flags are kept with a run that is put down (`lines.md`). It stands where the page tells of whom the party met and is not repeated anywhere else on it. With exactly 1 player, offline, the same.

#### Scenario: Solo, never walked out
- **GIVEN** one offline player who landed at the hotel, freed the raft and was never walked out
- **WHEN** the run ends, landed or lost
- **THEN** the last page says that the front desk still hasn't heard

#### Scenario: Solo, another island
- **GIVEN** one offline player whose island 2 was the village
- **WHEN** the run ends
- **THEN** the last page has no review

#### Scenario: Solo, one boat short
- **GIVEN** one offline player who signed number seven out and sailed on it without ever being walked out
- **WHEN** the run ends
- **THEN** the last page says that one boat is still to be returned

#### Scenario: Solo, a shift
- **GIVEN** one offline player who did four errands and was never walked out
- **WHEN** the run ends
- **THEN** the last page has the staff's review, which asks when they get paid
