## ADDED Requirements

### Requirement: A rider stays in sight
On a crossing no rider, aboard or in the water, SHALL go where the HUD covers the sea: the strip under the goal, the crossing's bar and its notice at the top, and the strip under the bag at the bottom. What a rider lost SHALL float in the part in sight as well. The host holds every rider to it, and a client's own prediction stops at the same line.

#### Scenario: Solo, swimming north
- **GIVEN** one offline player in the water on a crossing
- **WHEN** they swim up for twelve seconds
- **THEN** their head is still seen under the notice

#### Scenario: Solo, swimming south
- **GIVEN** that player
- **WHEN** they swim down for twelve seconds
- **THEN** they are still seen over the bag

### Requirement: What the sea takes has a name
The line that says a rider's thing floats, or that the sea took it, SHALL end with the name of that very thing in the reader's language, as its reader knows it: an unidentified plant goes by its look's name.

#### Scenario: Solo, the pliers go in
- **GIVEN** one offline player who falls in with the pliers in their hand
- **WHEN** the line shows
- **THEN** it reads "¡Al agua! Súbete. Lo tuyo flota (Alicate)."
