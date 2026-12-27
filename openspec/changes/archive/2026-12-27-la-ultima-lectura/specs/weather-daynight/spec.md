## MODIFIED Requirements

### Requirement: Rain with the sun out
When a squall's first drops are drawn while the noon sun is still out, a peer's own player who stands in it, in the open, SHALL say one of the data's handwritten lines, once a run, in turn after whatever they are saying: that the sun burns as before. It SHALL be the one they have not heard, or heard longest ago. In the shade, in the water, outside 10:00 to 16:00, under the grey sky of a norte, under a screen or before a hurricane nothing is said. No meter changes. With exactly 1 player, offline, the one player says it.

#### Scenario: Solo, drops at noon
- **GIVEN** one offline player in the open at 11:00 with a squall 40 s away
- **WHEN** it is 29 s away and the first drops fall
- **THEN** they say one of the lines, and nothing more of it for the rest of the run

#### Scenario: Solo under a roof
- **GIVEN** one offline player in the shade at noon
- **WHEN** the first drops fall
- **THEN** they say nothing of the sun

#### Scenario: Solo, a hurricane's first drops
- **GIVEN** one offline player in the open at noon on the storm key
- **WHEN** the hurricane is 8 s away and its first drops fall
- **THEN** they say nothing of the sun, and a later squall still gets its line

#### Scenario: Solo under a norte
- **GIVEN** one offline player in the open at noon while a norte has the sky grey
- **WHEN** the first drops fall
- **THEN** they say nothing of the sun
