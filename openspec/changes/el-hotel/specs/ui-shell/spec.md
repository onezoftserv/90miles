# Spec Delta

## ADDED Requirements

### Requirement: Telling the half-built hotel
On a storm key that drew the hotel, this peer's own player SHALL say "¡Un hotel a medio hacer! Si aguantó tanto ciclón, aguanta otro con nosotros adentro." ("A half-built hotel! If it's stood this many hurricanes, it'll stand one more with us inside.") once, as any chain variant's landing line is told, and the map page names the island "El hotel a medio hacer" ("The half-built hotel") with the variant's description. A standard storm key says no variant line. With exactly 1 player, offline, the lone player says it.

#### Scenario: Solo lands at the hotel
- **GIVEN** a 1-player run, offline, landing on island 5 `storm_family`, variant `hotel`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says the hotel's line once, and the map page names the island "El hotel a medio hacer"

### Requirement: The pool's prompt
At the hotel's pool the interact prompt SHALL read "Sacar agua de la piscina" ("Draw water from the pool") with the hold's ring; a press with no room in the bag takes nothing. With exactly 1 player, offline, the lone player reads the same.

#### Scenario: Solo reads the pool
- **GIVEN** a 1-player run, offline, standing at the hotel's pool
- **WHEN** the prompt is drawn
- **THEN** it reads "Sacar agua de la piscina" in Spanish and "Draw water from the pool" in English
