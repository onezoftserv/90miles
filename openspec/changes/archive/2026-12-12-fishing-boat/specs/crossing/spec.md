# Spec Delta

## ADDED Requirements

### Requirement: Fishing boat profile
The fishing boat's crossing SHALL be a shared vessel of integrity 200 that is not beached on arrival, lasting 60 to 75 s, with the shark chance ×0.5, squall damage ×0.5 and no event that dumps its riders. The strip SHALL name it "Barco" ("Boat") and the tie-down and climb prompts "al barco" ("to the boat", "aboard the boat").

#### Scenario: The boat's own words
- **GIVEN** a crossing on the fishing boat
- **WHEN** a rider stands at its lashing
- **THEN** the prompt reads "[E] Amarrarse al barco"
