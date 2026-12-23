## ADDED Requirements

### Requirement: The libreta in the settings
In the copy made for Steam, while it knows whose account is in, Ajustes SHALL have a box «Esta libreta es de mi cuenta de Steam» / "This libreta belongs to my Steam account": on for an account that the profile knows as its owner's, off for one it was told is not, and off while the title's question has no answer. Turning it on or off SHALL count as that answer from then on ("Another account of the store"), and going back to the title SHALL join, or ask what there is to ask. Turning it off SHALL take nothing apart that was joined, neither here nor on Steam. In every other copy, with Steam closed, and with exactly 1 player offline, the box is not there and the rest of the window stands as it did.

#### Scenario: Solo, answered too fast
- **GIVEN** one player who picked "Dejarlas aparte" without reading, with 6 runs here and 14 on Steam
- **WHEN** they tick the box in Ajustes, go back to the title and pick "Juntarlas"
- **THEN** there are 20 runs

#### Scenario: Solo, no store
- **GIVEN** one offline player in a copy with no store
- **WHEN** they open Ajustes
- **THEN** there is no such box, and every row is where it was
