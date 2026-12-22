## ADDED Requirements

### Requirement: Hairs and hats won
When a run ends, each peer's profile SHALL keep every head it wins then and does not hold: one won by an item when anyone of the party put that item on during the run, one won by a count when the profile's lifetime count reaches it. The summary names each new one. A head is drawing only. Solo: the lone player's own deeds win them all.

#### Scenario: Solo, the yarey hat
- **GIVEN** one offline player who puts on a yarey hat
- **WHEN** the run ends, landed or not
- **THEN** the summary names it and *Tu pinta* offers it from then on

#### Scenario: Carried in the bag
- **WHEN** nobody puts the hat on
- **THEN** nothing is won

#### Scenario: One hat, four players
- **WHEN** one of four players wears the secret cay's hat
- **THEN** all four profiles keep it at the run's end
