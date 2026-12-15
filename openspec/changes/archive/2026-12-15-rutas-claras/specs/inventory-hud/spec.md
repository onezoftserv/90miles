## ADDED Requirements

### Requirement: A tended carrier says what it lacks
While a tended carrier is being fed or mended, its prompt SHALL add a line naming what the step under way takes (its items joined by "o") and how many of that step are in: "Pescado crudo: 1/3" for a player carrying one of them, "Te falta pescado crudo: 1/3" for a player carrying none, broken into two lines when one is wider than the prompt. At any other stage, or once the carrier is spurned, it SHALL add none.

#### Scenario: Out of fish
- **GIVEN** exactly one offline player with no fish beside a freed Vieja who has eaten two fish
- **WHEN** the prompt shows
- **THEN** its need line reads "Te falta pescado crudo: 2/3"
