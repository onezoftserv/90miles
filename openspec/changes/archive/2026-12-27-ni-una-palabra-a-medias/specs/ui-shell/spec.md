## ADDED Requirements

### Requirement: A word that waits under a note loses nothing
A word beside the meters window that is not drawn because a note at the top or a paper lies on it ("A window at the top never cuts the word beside a bar") SHALL come back as fresh as it was, in its arrow's colour, and the seconds for which a row says what a rest did ("What a rest did is said on waking") SHALL not run meanwhile. What counts is the letters: a word that the note only comes near, as on Energía's row, stays. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, a wide note
- **GIVEN** one offline player whose Ánimo row says "soledad", whose Energía row says "come o duerme" and whose Sed row says "sed"
- **WHEN** a note as wide as it gets shows under the clock
- **THEN** "soledad" is not drawn while the note is up, the other two stay, and "soledad" is back in its arrow's colour when the note goes

#### Scenario: Solo, a note as one gets up
- **GIVEN** one offline player who slept in the dark and whose Ánimo row says "-5 a oscuras"
- **WHEN** a note of thirteen seconds covers it one second later
- **THEN** the row says it again for the rest of its nine seconds once the note has gone

### Requirement: The raft's work hides no salt
Beside a job that costs Sed (the raft's), Sed's row SHALL say "obra" while the place, the hour, a sting and the job account for how fast it falls, and "sal" or "tóxico" when it falls clearly faster than all of them together, unless the job takes clearly more than what is left over. With exactly one player, offline, this is the same.

#### Scenario: Solo, sea water and the raft
- **GIVEN** one offline player in the shade who drank a glass of the sea and works on the raft
- **WHEN** Sed falls 0.62 a second (0.12 the place, 0.25 the job, 0.25 the salt)
- **THEN** its row says "sal"; with no sea water in them it says "obra"
