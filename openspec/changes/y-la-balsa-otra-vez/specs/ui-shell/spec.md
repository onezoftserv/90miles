## MODIFIED Requirements

### Requirement: The goal row while somebody has the raft
While somebody has the island's raft, the goal row SHALL say so and in how many of the game's hours it will be free ("Retenida: 1/3 cuños, cierra en 5 h", "En venta: se cansa en 5 h", "Balsa prestada: la traen en 4 h", "Una boba en la balsa: se muda en 5 h"), rounded up and never under 1, or, for the raft up in the bushes, how many steps are left ("Balsa en seco: faltan 6 pasos"). With the two who fish, the bird and the bushes it says so from the first words of the card on, and until then what it would say with nobody there. It is the one exception to the launch line of "Objective at launch and at sea" and to "Objective waits for the dark". A raft under the 50 its launch is warned at is still told to be mended first, but for one lent out to fish, which nobody can mend, and at sea the row is the crossing's. The libreta's answer about the ways off reads the same row, with the other ways it already lists under it. With exactly 1 player, offline, the same.

#### Scenario: Solo, chained
- **GIVEN** one offline player whose raft is at 75 of 100 and was chained 100 s ago, with one stamp
- **WHEN** the HUD is drawn, by day or by night
- **THEN** the row reads "Retenida: 1/3 cuños, cierra en 5 h", inside (152,32) to (380,42)

#### Scenario: Solo, chained and worn
- **GIVEN** the same player with the raft at 40
- **WHEN** the HUD is drawn
- **THEN** the row reads "Remienda la balsa: 40/100"

#### Scenario: Solo, lent and worn
- **GIVEN** one offline player whose raft was landed at 30 and is out fishing, 40 s after the landing
- **WHEN** the HUD is drawn
- **THEN** the row reads "Balsa prestada: la traen en 4 h", and "Remienda la balsa: 30/100" once it is back

#### Scenario: Solo, nobody has seen her yet
- **GIVEN** one offline player with the bird on a raft at 80, who has not come within 6 tiles of it
- **WHEN** the HUD is drawn, and again as they have said who is on it
- **THEN** the row reads as for any raft at 80, and then "Una boba en la balsa: se muda en 5 h"
