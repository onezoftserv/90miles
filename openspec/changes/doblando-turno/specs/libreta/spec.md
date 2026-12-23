## MODIFIED Requirements

### Requirement: The hotel in the libreta
On the landing after the hotel the libreta of each living player who was there SHALL gain one extra line: the magician who made them disappear, or else the boats they counted, if the party sailed on that raft, or else the shift they worked, if they themselves did three errands or more, or else how they were seen out if they themselves were walked to the stop, or else the raft that they signed for, or the raft that had a steady job, if it was hooked and the party sailed on it (`lines.md`); neither, no line. It comes after the island's own, without a card. The hotel's page names it "El hotel todo incluido" and has its own description, as any variant's. On the landing after Gary had his towel ("Gary's towel" of `npcs-dialogue`) whoever gave it has a line about it. Going on with a run that was put down writes it once and not twice. With exactly 1 player, offline, the same.

#### Scenario: Solo, both things happened
- **GIVEN** one offline player who was walked out once, came back, freed the raft and sailed
- **WHEN** they land on island 3
- **THEN** the libreta has the line about having been walked out, and not the one about the raft

#### Scenario: Only one of them was walked
- **GIVEN** a host who was walked out and a client who was not, who sail together on the raft that was hooked
- **WHEN** they land
- **THEN** each has their own line

#### Scenario: Solo, for one's own raft
- **GIVEN** one offline player who signed the raft out and sailed on it
- **WHEN** they land on island 3
- **THEN** the libreta says that they had to sign for their own raft

#### Scenario: Solo, a busy night
- **GIVEN** one offline player who disappeared on the stage, was walked out later and sailed
- **WHEN** they land on island 3
- **THEN** the libreta has the line about the magician and none of the others

#### Scenario: One worked, one did not
- **GIVEN** a host who did four errands and a client who never wore the cap, who sail together on the raft that the client unhooked by night
- **WHEN** they land
- **THEN** the host has the line about the shift, and the client the one about the raft
