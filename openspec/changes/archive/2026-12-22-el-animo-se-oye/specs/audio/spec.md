## ADDED Requirements

### Requirement: Scattering wildlife is heard
When an ambient animal bolts from a threat, each peer SHALL play its kind's scatter sound placed at the animal, by the same hearing distance and side as the placed world cues, and nothing beyond that distance. A flock bolting together SHALL sound once. It SHALL change nothing on the simulation. One offline player hears it the same way.

#### Scenario: Solo, a flock goes up on the left
- **GIVEN** one offline player with a flock 5 tiles to their left
- **WHEN** a threat reaches it and every gull bolts within half a second
- **THEN** `wings_up` plays once, from the left

#### Scenario: Across the island
- **GIVEN** a sand crab 30 tiles from the player
- **WHEN** it bolts
- **THEN** nothing is heard

### Requirement: Ánimo is heard
For the body whose meters the HUD shows, Ánimo falling at once by the hit margin, or falling into a lower Ánimo tier, SHALL play `morale_down` once; Ánimo jumping up SHALL play `morale_up`, unless another meter jumped in the same frame, which plays `use_done` alone. The first tier seen of a body SHALL only set where it starts.

#### Scenario: Solo, a slow fall into the low tier
- **GIVEN** one offline player at 50.5 Ánimo
- **WHEN** it drifts down to 49 in small steps
- **THEN** `morale_down` plays once, as the tier changes

#### Scenario: Solo, a joke lifts them
- **WHEN** Ánimo rises by 10 at once and nothing else moves
- **THEN** `morale_up` plays, and `use_done` does not
