## ADDED Requirements

### Requirement: A swell about to land keeps the row
For a rider aboard, on their feet and not tied, a called swell SHALL have the line row for its last 1.5 s (data), and no call made within the line's time (3 s) of its landing takes the row before: the exception to "A danger's call comes first". What is said once (a leak, a rock that hit, a squall that asks nothing) SHALL then be read from the swell's landing, but for the last 1.5 s of what lands next. Others read as before. Nothing is sent. Solo, offline, the same.

#### Scenario: Solo, a fin called as the wave comes
- **GIVEN** one offline rider, loose, with a swell landing at 20 s and a fin that strikes at 23 s
- **WHEN** the fin is called at 18 s
- **THEN** the row says to hold on until the swell has landed, and then says which side the fin is on

#### Scenario: Solo, a hole as the wave comes
- **GIVEN** the same rider, with a hole opened 1.5 s before the swell lands
- **WHEN** the swell has landed and they held on
- **THEN** the row says that there is a hole for its whole 3 s

#### Scenario: Solo, a hole and then a fin
- **GIVEN** the same rider, with that hole and a fin that strikes 3 s after the swell
- **WHEN** the swell has landed and they held on
- **THEN** the row says that there is a hole, and in the last 1.5 s which side the fin is on

#### Scenario: Solo, a squall that asks nothing
- **GIVEN** one offline rider on the fishing boat, which no squall throws them from, with a squall called 2.5 s before a swell lands
- **WHEN** the swell has landed
- **THEN** the row says that the squall comes for its whole 3 s

#### Scenario: Solo, tied down
- **GIVEN** one offline rider tied down
- **WHEN** a fin is called 2 s before a swell lands
- **THEN** the row says which side the fin is on at once

### Requirement: A bolt in the water is a sight
The first bolt of a crossing that falls in the water near a rider aboard SHALL be spoken of once, in one of at least three ways that give no order. The line that says to get down SHALL be said at sea only of a bolt on the mast, also after one in the water, and nothing more is said after it. Ashore the line is the usual one. Each peer says it for its own player. Solo, offline, the same.

#### Scenario: Solo, one in the water and then the mast
- **GIVEN** one offline rider on a raft with its sail set in a squall
- **WHEN** a bolt falls in the water beside them and a later one on the mast
- **THEN** the first is spoken of with no order in it, and at the second they say to get down

### Requirement: The Strait's opening makes no bargain
The opening of a final crossing that has a squall in its plan SHALL name it as what nearly always comes, in every way and in both languages, and no opening SHALL say that whoever hurries is spared it.

#### Scenario: Solo, on the Strait
- **GIVEN** one offline rider on the final crossing, with a squall in its plan
- **WHEN** it opens
- **THEN** the row names the current, the sharks and a squall, within two rows
