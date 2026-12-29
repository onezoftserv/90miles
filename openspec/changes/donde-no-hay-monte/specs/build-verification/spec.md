## ADDED Requirements

### Requirement: The run bot hides where there are no bushes
When it can walk to neither scrub nor mangrove, the run bot SHALL hide from the patrol's light in the nearest shade or on ground out of its reach, and from a squad or a soldier in such shade or on ground out of the soldiers' sight. It SHALL move on when they come near again. With scrub or mangrove to walk to, it SHALL hide there as before. The same SHALL hold with exactly 1 player, offline.

#### Scenario: The light on a bare beach
- **GIVEN** one bot alone, offline, on an island without scrub or mangrove, in a patrol boat's light
- **WHEN** it hides
- **THEN** it walks to ground the light does not reach

#### Scenario: Shade nearby
- **GIVEN** the same bot with a roof two steps away
- **WHEN** it hides
- **THEN** it goes under the roof

#### Scenario: A squad lands beside four
- **GIVEN** four bots on such an island and a squad rowing in to where they stand
- **WHEN** they hide
- **THEN** each of them runs to ground out of the soldiers' sight

#### Scenario: Scrub nearby
- **GIVEN** one bot alone, offline, with scrub two steps away
- **WHEN** the light comes near
- **THEN** it hides in the scrub
