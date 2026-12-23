## MODIFIED Requirements

### Requirement: The passenger in the libreta
On landing from a crossing that carried a passenger, the libreta of each living player who rode it SHALL gain one extra line, the one in `lines.md` for that passenger and for how the trip went ("How the trip went" of `crossing`), after the island's own and after the heading's. It is written without a card: he has just said it aloud, and the row is telling the fork. For the man who knows, a good trip has two, by whether he guessed; for the inspector a fair one has two, by whether somebody looked. It is kept as every line about somebody met. It SHALL be written also in a run of one player put down on that island and gone on with, and not twice. A crossing that ended in a capture writes none, nor does one from which nobody who rode it is left; a player who was not aboard gets none. With exactly 1 player, offline, the same.

#### Scenario: Solo, not one oink
- **GIVEN** one offline player who brought the pig from island 2 to island 3 without a squeal, by the heading with `crucero`
- **WHEN** they land
- **THEN** the libreta has, after the island's line and the cruise ship's, "Crucé con un puerco que emigra to's los diciembres. No dijo ni oinc. Yo sí.", and no card shows it

#### Scenario: Solo, caught together
- **GIVEN** one offline player caught at sea with the groom aboard
- **WHEN** the island before the one they left begins again
- **THEN** no line speaks of him

#### Scenario: Two rafts
- **GIVEN** a party of two who leave island 3 on two vessels, the first with the man who knows
- **WHEN** both have landed
- **THEN** only the one who rode the first has a line about him

#### Scenario: Solo, neither of us saw a thing
- **GIVEN** one offline player who took two pieces with the inspector aboard and then looked in the briefcase
- **WHEN** they land
- **THEN** the libreta has "Le miré el maletín a un inspector. Desde entonces los dos vemos muy mal de lejos."
