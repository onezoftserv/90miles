## MODIFIED Requirements

### Requirement: Telling the half-built hotel
On a storm key that drew the hotel, this peer's own player SHALL say once, as any chain variant's landing line is told, "¡Un hotel a medio hacer, allá pa'l sur! Si aguantó tanto ciclón, aguanta otro conmigo adentro." (English: "A half-built hotel, off to the south! If it's stood this many hurricanes, it'll stand one more with me inside."), with the way it lies on that island. The map page names the island "El hotel a medio hacer". A standard storm key says no variant line.

#### Scenario: Solo lands at the hotel
- **GIVEN** a 1-player run, offline, landing on island 5 `storm_family`, variant `hotel`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says the hotel's line once, with the way it lies from the landing, and the map page names the island "El hotel a medio hacer"
