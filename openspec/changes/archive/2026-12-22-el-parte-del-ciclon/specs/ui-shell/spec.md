## ADDED Requirements

### Requirement: Nothing is said in the dark
The hurricane's lines and an island's landing line SHALL wait until this peer's picture is clear: not under the crossing's black, a sleeper's closed eyes or a screen over the run. What the storm did meanwhile is told as it then stands. A landing line also waits while the player's own bubble is up, so the hurricane's warning is read whole first. It may name the way from the landing to the island's signature place (north, south, east or west). The same with exactly 1 player, offline.

#### Scenario: Solo reads the warning, then the hotel
- **GIVEN** one offline player landing at the half-built hotel
- **WHEN** the crossing's black clears
- **THEN** the hurricane's warning is over them for its whole reading time, and the hotel's line comes after it

#### Scenario: The storm comes in under a screen
- **GIVEN** one offline player with a screen over the run when the hurricane comes in
- **WHEN** the screen goes
- **THEN** they say that it is here, once

## MODIFIED Requirements

### Requirement: Telling the half-built hotel
On a storm key that drew the hotel, this peer's own player SHALL say once, as any chain variant's landing line is told, "¡Un hotel a medio hacer, allá pa'l sur! Si aguantó tanto ciclón, aguanta otro con nosotros adentro." (English: "A half-built hotel, off to the south! If it's stood this many hurricanes, it'll stand one more with us inside."), with the way it lies on that island. The map page names the island "El hotel a medio hacer". A standard storm key says no variant line.

#### Scenario: Solo lands at the hotel
- **GIVEN** a 1-player run, offline, landing on island 5 `storm_family`, variant `hotel`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says the hotel's line once, with the way it lies from the landing, and the map page names the island "El hotel a medio hacer"
