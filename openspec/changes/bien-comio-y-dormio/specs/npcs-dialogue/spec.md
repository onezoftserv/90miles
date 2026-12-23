## MODIFIED Requirements

### Requirement: Dayana heals the resting party
A player resting (siesta or night sleep) within 6 tiles of a living Dayana SHALL gain health at her HEAL_PER_NIGHT (30) divided by the full night's length per second of rest, so a full night beside her gives 30, on top of what the rest itself gives back and at no cost in food (survival-meters "Food turns into health"). A player resting out of her reach SHALL gain nothing from her. Every peer SHALL read her reach from the synced body.

#### Scenario: A night beside her
- **GIVEN** one offline player asleep by a fire with Dayana a tile away
- **WHEN** ten seconds of the night pass
- **THEN** they have gained a fifteenth of 30 health from her, besides the rest's own
