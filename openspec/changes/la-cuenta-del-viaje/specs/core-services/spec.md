## ADDED Requirements

### Requirement: A kept run remembers how far it got
What is kept of a run SHALL hold its furthest mile, the hour of it, the most players aboard at once and who started it, up to the last save, and going on SHALL start from them, although the island begins again. Going on SHALL never lower the mile nor move its hour. A run kept before this rule SHALL start from its island's mile, at the hour it holds. The same for a lone player's file and for a party's.

#### Scenario: Solo, a trip that had been further
- **GIVEN** one offline player who sailed to mile 27, was returned to island 2 (mile 6), and left the trip for later
- **WHEN** they go on with it and die on that island
- **THEN** the summary says mile 27

#### Scenario: Solo, the program dies at sea
- **GIVEN** one offline player at mile 27 when the light goes out
- **WHEN** they go on, back on the shore of island 3 (mile 20)
- **THEN** the furthest mile is 27, or that of the last save, at most 3 seconds before
