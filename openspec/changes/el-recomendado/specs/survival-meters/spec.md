# Spec Delta

## ADDED Requirements

### Requirement: El Recomendado is a bit worse at everything
El Recomendado SHALL have no skill and no recipe of his own, SHALL work the bench, build sites and mends at 0.85 times the base speed, and while he stands on an island SHALL lose each minute 0.3 thirst, 0.3 hunger, 0.4 energy and 0.3 Ánimo more than a player with no manía. Every number is in his background file. Every recipe a run needs stays open to him, so one offline player can win as him.

#### Scenario: Solo, he works slower and tires sooner
- **GIVEN** exactly one offline player playing El Recomendado
- **WHEN** he works a recipe of 85 s, and stands 60 s on an island
- **THEN** the recipe takes him 100 s, and his energy is 0.4 lower than it would be with no manía
