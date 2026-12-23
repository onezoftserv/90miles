## MODIFIED Requirements

### Requirement: A carrier keeps off the beach
A route's carrier that swims, sails or floats (the fishing boat, the dolphins, the stranded launch, the skiff, the rowboat, the family's boat) SHALL be drawn out from the shore cell it is called from, by the shortest step up to its own reach that leaves what floats of it wholly on water, or the one that leaves least of it ashore when none does: a boat's hull round its water line, a swimmer's whole picture. The ground SHALL be read at its driest, with every cell the tide uncovers at times as sand, whatever the tide is when the carrier comes into view, so that it lies in the same place on every screen and is not left on the sand when the sea goes down. A carrier that lies on the shore (a turtle being tended, the car on its drums) SHALL not move. The cell it is called from, and every rule read from it, SHALL stay the same. Drawing only.

#### Scenario: Solo, the boat off a straight beach
- **GIVEN** one offline player on a beach whose last cell of water is where the fishing boat is called from
- **WHEN** the boat shows
- **THEN** all of its hull is drawn on the water, and it is called from the same place

#### Scenario: Solo, the boat comes in over a king tide
- **GIVEN** one offline player, the sea over the beach, and the fishing boat called at noon
- **WHEN** the sea goes down
- **THEN** all of the boat's hull is still on the water
